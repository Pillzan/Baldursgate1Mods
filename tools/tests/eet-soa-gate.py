# Checks of the SoD to SoA move on EET (lib/eet.tpa, Task 8), run by
# eet-checks.sh on the decompiled files in DIR:
#
#   python3 -I eet-soa-gate.py DIR
#
# Prints "check: <reason>" lines and exits 1 on failure.
#  - AR0903.BCS: the spawn blocks, all guarded by ED#E2Spawned 0 and setting
#    it to 1: in the party (console only; she stays in the party: SoA
#    override script, sword swap, ED#EETMoved 2, ED#E2Met 1, ED#E2Reunion 1,
#    nothing that makes her leave), case 1 (BeenInParty, not in the party,
#    alive: MoveGlobal only, ED#EETMoved 1),
#    case 2 (never in the party: CreateCreature("ED#E2"), then made global
#    with MakeGlobalOverride() for ToB), case 3 (dead:
#    nothing else); then the fix-up block once she is in AR0903 (ED#EETMoved
#    1 -> 3: LeaveParty, DEFAULT cleared, override ED#E2), and her own
#    fix-up in ED#E2.BCS (ED#EETMoved 3 -> 2 as the last action: scripts,
#    dialogue, EA, ED#DAWN swapped, ED#E2Reunion 1). Case 1 also starts the
#    real-time timer ED#EETLostTimer (at least 10 s); one fallback block
#    (ED#EETMoved 1, timer expired, she is alive, not in the party and not in
#    AR0903) takes the stranger path instead: ED#EETMoved 4, ED#E2Reunion 1,
#    CreateCreature("ED#E2") made global.
#  - ED#E2.BCS: the XP floor (300000) with XPLT(Myself), once (LOCALS).
#  - BDCUT61.BCS (the arrest): ED#EETParting 3 while she is in the party,
#    before any block makes the party leave.
#  - K#TELBGT.BCS (SoD to SoA): her leave-party blocks come before the first
#    DestroySelf block and can never stall the script (Continue(), or a
#    bounded counter); ED#EETParting 1/2 when 0 and she is not in the party
#    (block A's ED#EETParting 3 is not yet visible in the same pass).
#  - ED#E2.DLG: the first meeting's "we travelled together" reply (it sets
#    ED#E2Reunion 1) needs ED#ElaraSpawned 0: a game that met her in BG1 and
#    never took her along does not offer it.
#  - ED#E2.DLG: three reunion states gated on ED#EETParting (below 2, 2, 3),
#    ED#E2Met 0 and ED#E2Reunion 1, evaluated before the first meeting, that
#    never lead to it ("have we met").
#  - ED#E2J.DLG: the caravan opener that wins for ED#E2Caravan 1 asks no
#    question and never reaches the Hask question state; it sets ED#E2Hask
#    1/2/3 from ED#E1Hask 1/2/3 and leaves ED#E1Hask 0 to the 4 path.
import os, re, sys

d = sys.argv[1]
bad = []
def fail(m): bad.append(m)
def read(name):
    p = os.path.join(d, name)
    if not os.path.exists(p):
        fail(f"{name} was not decompiled"); return None
    return open(p, encoding="latin-1").read()

def blocks(txt):
    out = []
    for m in re.finditer(r"^IF\n(.*?)^THEN\n(.*?)^END", txt, re.M | re.S):
        clean = lambda s: [re.sub(r"\s*//.*$", "", l).strip() for l in s.splitlines()]
        trig = [l for l in clean(m.group(1)) if l]
        acts = [l for l in clean(m.group(2)) if l and not l.startswith("RESPONSE")]
        out.append((trig, acts))
    return out

def low(xs): return [x.lower() for x in xs]
# WeiDU decompiles a timer length by GTIMES.IDS: 15 is THREE_MINUTES (the
# lost-Elara timers, read as real seconds).
def has(xs, s): return any(x.lower().startswith(s.lower()) for x in xs)

def area_handover(fname, allb, fix, flag, area, script, timer):
    """The area block that hands her over (flag 1 -> 3) queues
    ChangeAIScript(<script>,OVERRIDE) first and starts the retry timer; one
    retry block (flag 3, she stands in the area, alive, the real-time timer
    expired) restarts the timer and re-issues the OVERRIDE and DEFAULT
    changes, OVERRIDE first. Returns the retry blocks."""
    ov = f'ActionOverride("ED#ELARA",ChangeAIScript("{script}",OVERRIDE))'.lower()
    df = 'ActionOverride("ED#ELARA",ChangeAIScript("",DEFAULT))'.lower()
    for trig, acts in fix:
        ao = [a for a in low(acts) if a.startswith("actionoverride(")]
        if not ao or ao[0] != ov: fail(f"{fname}: the hand-over block does not queue {ov} first")
        if not any(a.startswith(f'realsetglobaltimer("{timer}","global",'.lower()) for a in low(acts)):
            fail(f"{fname}: the hand-over block does not start the retry timer {timer}")
    want = [f'Global("{flag}","GLOBAL",3)', f'AreaCheckObject("{area}","ED#ELARA")', '!Dead("ED#ELARA")',
            f'RealGlobalTimerExpired("{timer}","GLOBAL")']
    retry = [b for b in allb if sorted(low(b[0])) == sorted(low(want))]
    if len(retry) != 1:
        fail(f"{fname}: want one throttled retry block ({flag} 3, AreaCheckObject, !Dead, {timer} expired), found {len(retry)}")
    for trig, acts in retry:
        la = low(acts)
        if not any(a.startswith(f'realsetglobaltimer("{timer}","global",'.lower()) for a in la):
            fail(f"{fname}: the retry block does not restart {timer}")
        ao = [a for a in la if a.startswith("actionoverride(")]
        if not ao or ao[0] != ov or df not in ao:
            fail(f"{fname}: the retry block must re-issue {ov} first and {df}")
        if any(f'setglobal("{flag}",'.lower() in a for a in la): fail(f"{fname}: the retry block changes {flag}")
    return retry

# --- AR0903 ---------------------------------------------------------------
# Case 1 only moves her (she may still be in an unloaded SoD area, where
# object triggers and ActionOverride are not proven); the fix-ups wait for
# her in a second block, guarded by ED#EETMoved 1 and AreaCheckObject.
S0 = 'Global("ED#E2Spawned","GLOBAL",0)'
S1 = 'SetGlobal("ED#E2Spawned","GLOBAL",1)'
BIP, NBIP = 'BeenInParty("ED#ELARA")', '!BeenInParty("ED#ELARA")'
ND, DEAD = '!Dead("ED#ELARA")', 'Dead("ED#ELARA")'
IP, NIP = 'InParty("ED#ELARA")', '!InParty("ED#ELARA")'
M1, M2 = 'Global("ED#EETMoved","GLOBAL",1)', 'SetGlobal("ED#EETMoved","GLOBAL",2)'
t = read("AR0903.baf")
if t is not None:
    allb = blocks(t)
    bl = [b for b in allb if S0.lower() in low(b[0])]
    def find(trigs, among): return [b for b in among if sorted(low(b[0])) == sorted(low(trigs))]
    case0 = find([S0, IP], bl)
    case1 = find([S0, BIP, NIP, ND], bl)
    case2 = find([S0, NBIP, ND], bl)
    case3 = find([S0, DEAD], bl)
    if len(bl) != 4 or len(case0) != 1 or len(case1) != 1 or len(case2) != 1 or len(case3) != 1:
        fail(f"AR0903.BCS: want 4 ED#E2Spawned blocks (in the party, cases 1, 2, 3), found {len(bl)}: "
             f"in the party {len(case0)}, case 1 {len(case1)}, case 2 {len(case2)}, case 3 {len(case3)}")
    # In the party at SoA start (only by console: K#TELBGT makes her leave):
    # she stays in the party. No move, no copy, no out-of-party fix-up (that
    # one clears DEFAULT, sets NEUTRAL and her post dialogue, and makes her
    # leave); only her SoA override script, the sword, and the flags that
    # close every other spawn and fix-up block (ED#EETMoved 2) and skip the
    # reunion (ED#E2Met 1, ED#E2Reunion 1).
    for trig, acts in case0:
        for a in (M2, 'SetGlobal("ED#E2Met","GLOBAL",1)', 'SetGlobal("ED#E2Reunion","GLOBAL",1)',
                  'ActionOverride("ED#ELARA",ChangeAIScript("ED#E2",OVERRIDE))',
                  'ActionOverride("ED#ELARA",TakeItemReplace("ED#DAWN2","ED#DAWN",Myself))'):
            if not has(acts, a): fail(f"AR0903.BCS: the in-party block lacks {a}")
        for a in ("moveglobal(", "createcreature(", "leaveparty", "setdialogue", "changeenemyally", 'changeaiscript("",'):
            if any(a in x for x in low(acts)): fail(f"AR0903.BCS: the in-party block must not {a}")
    for trig, acts in bl:
        if S1.lower() not in low(acts):
            fail(f"AR0903.BCS: block {trig} does not set ED#E2Spawned 1")
    for trig, acts in case1:
        for a in ('MoveGlobal("AR0903","ED#ELARA",[', 'SetGlobal("ED#EETMoved","GLOBAL",1)'):
            if not has(acts, a): fail(f"AR0903.BCS: case 1 lacks {a}")
        extra = [a for a in acts if not a.lower().startswith(("setglobal(", "moveglobal(", "continue(", "realsetglobaltimer(\"ed#eetlosttimer\""))]
        if extra: fail(f"AR0903.BCS: case 1 does more than move her: {extra}")
        lt = [re.search(r",(\d+)\)$", re.sub(r",THREE_MINUTES\)$", ",15)", a)) for a in acts if a.lower().startswith('realsetglobaltimer("ed#eetlosttimer","global",')]
        if len(lt) != 1 or not lt[0] or int(lt[0].group(1)) < 10:
            fail("AR0903.BCS: case 1 does not start ED#EETLostTimer (at least 10 s)")
    fix = find([M1, 'AreaCheckObject("AR0903","ED#ELARA")'], allb)
    if len(fix) != 1:
        fail(f"AR0903.BCS: want one fix-up block (ED#EETMoved 1, AreaCheckObject(\"AR0903\",\"ED#ELARA\")), found {len(fix)}")
    # The area block only switches her scripts (ED#EETMoved 3, at once, so it
    # fires once); her own ED#E2.BCS then does the fix-up and sets 2 last, so
    # nothing can see ED#EETMoved 2 before her dialogue is ED#E2.
    for trig, acts in fix:
        for a in ('SetGlobal("ED#EETMoved","GLOBAL",3)', 'ActionOverride("ED#ELARA",LeaveParty())',
                  'ActionOverride("ED#ELARA",ChangeAIScript("",DEFAULT))',
                  'ActionOverride("ED#ELARA",ChangeAIScript("ED#E2",OVERRIDE))'):
            if not has(acts, a): fail(f"AR0903.BCS: the fix-up block lacks {a}")
        if has(acts, M2): fail("AR0903.BCS: the fix-up block sets ED#EETMoved 2 itself (her own script must, last)")
    retry = area_handover("AR0903.BCS", allb, fix, "ED#EETMoved", "AR0903", "ED#E2", "ED#EETFixTimer")
    # Lost: she was moved (case 1) but is gone (left in SoD by BDPARTY's
    # EscapeArea, or destroyed when K#TELBGT's safety net ran out). Presence
    # based, after the timer: never a second Elara beside a slow one.
    lost = find([M1, 'RealGlobalTimerExpired("ED#EETLostTimer","GLOBAL")', '!AreaCheckObject("AR0903","ED#ELARA")',
                 ND, '!InParty("ED#ELARA")'], allb)
    if len(lost) != 1:
        fail(f"AR0903.BCS: want one fallback block (ED#EETMoved 1, ED#EETLostTimer expired, !AreaCheckObject, !Dead, !InParty), found {len(lost)}")
    for trig, acts in lost:
        for a in ('SetGlobal("ED#EETMoved","GLOBAL",4)', 'SetGlobal("ED#E2Reunion","GLOBAL",1)',
                  'CreateCreature("ED#E2",[', 'ActionOverride("ED#ELARA",MakeGlobalOverride())'):
            if not has(acts, a): fail(f"AR0903.BCS: the fallback block lacks {a}")
        la = low(acts); cc = [i for i, a in enumerate(la) if a.startswith("createcreature(")]
        if 'setglobal("ed#eetmoved","global",4)' in la and cc and la.index('setglobal("ed#eetmoved","global",4)') > cc[0]:
            fail("AR0903.BCS: the fallback block creates her before it sets ED#EETMoved 4")
    if [b for b in allb if any("ED#EETMoved" in x for x in b[0]) and b not in fix and b not in retry and b not in lost]:
        fail("AR0903.BCS: another block reads ED#EETMoved")
    for trig, acts in case2:
        if not has(acts, 'CreateCreature("ED#E2",'): fail("AR0903.BCS: case 2 does not CreateCreature(\"ED#E2\")")
        # Made global at once, so ToB's AR4500 can MoveGlobal her (EET's Modder's Notes).
        if not has(acts, 'ActionOverride("ED#ELARA",MakeGlobalOverride())'):
            fail("AR0903.BCS: case 2 does not make her global (ActionOverride(\"ED#ELARA\",MakeGlobalOverride()))")
    for trig, acts in case3:
        if [a for a in low(acts) if a not in (S1.lower(), "continue()")]:
            fail(f"AR0903.BCS: case 3 (dead) does more than set ED#E2Spawned: {acts}")
    if [b for b in allb if any("xplt" in x for x in low(b[0]))]:
        fail("AR0903.BCS: an area-script XPLT is used (the XP floor belongs in ED#E2.BCS, XPLT(Myself))")

# --- Her own fix-up (bg2/baf/eet_fixup.baf), shared by SoA and ToB ----------
def self_fixup(fname, bl, flag, dlg, extra):
    """One block, trigger exactly flag 3: the resets on herself, the extra
    global, and flag 2 as the very last action, no Continue(); it comes
    before every StartDialog block."""
    hit = [i for i, b in enumerate(bl) if [x.lower() for x in b[0]] == [f'Global("{flag}","GLOBAL",3)'.lower()]]
    if len(hit) != 1:
        fail(f"{fname}: want one fix-up block ({flag} 3), found {len(hit)}"); return
    acts = bl[hit[0]][1]
    for a in ('ChangeAIScript("",CLASS)', 'ChangeAIScript("",RACE)', 'ChangeAIScript("",GENERAL)',
              'ChangeAIScript("",DEFAULT)', f'SetDialogue("{dlg}")', 'SetNumTimesTalkedTo(0)',
              'SetGlobal("bd_joined","LOCALS",0)', 'ChangeSpecifics(Myself,', 'ChangeEnemyAlly(Myself,NEUTRAL)',
              'TakeItemReplace("ED#DAWN2","ED#DAWN",Myself)', extra):
        if not has(acts, a): fail(f"{fname}: the fix-up block ({flag} 3) lacks {a}")
    if not acts or acts[-1].lower() != f'SetGlobal("{flag}","GLOBAL",2)'.lower():
        fail(f"{fname}: the fix-up block's last action is not SetGlobal(\"{flag}\",\"GLOBAL\",2)")
    if "continue()" in low(acts): fail(f"{fname}: the fix-up block continues")
    # Component 4's scene starts sit on top (EXTEND_TOP) but need a scene queued
    # after a rest in SoA, which comes after the fix-up.
    talk = [i for i, b in enumerate(bl) if any(a.lower().startswith("startdialog") for a in b[1])
            and not any("ed#maturepending" in x for x in low(b[0]))]
    if talk and talk[0] < hit[0]: fail(f"{fname}: a StartDialog block comes before the fix-up block")

# --- ED#E2.BCS: XP floor in her own script ---------------------------------
t = read("ED#E2.baf")
if t is not None:
    self_fixup("ED#E2.BCS", blocks(t), "ED#EETMoved", "ED#E2", 'SetGlobal("ED#E2Reunion","GLOBAL",1)')
    hit = [b for b in blocks(t) if sorted(low(b[0])) == sorted(low(['Global("ED#EETXPFloor","LOCALS",0)', 'XPLT(Myself,300000)']))
           and has(b[1], "ChangeStat(Myself,XP,300000,SET)") and has(b[1], 'SetGlobal("ED#EETXPFloor","LOCALS",1)')
           and "continue()" in low(b[1])]
    if len(hit) != 1:
        fail(f"ED#E2.BCS: want one XP floor block (ED#EETXPFloor LOCALS 0, XPLT(Myself,300000) -> ChangeStat SET, LOCALS 1, Continue()), found {len(hit)}")

# --- BDCUT61: ED#EETParting 3 at the arrest ---------------------------------
t = read("BDCUT61.baf")
if t is not None:
    bl = blocks(t)
    mine = [i for i, (tr, ac) in enumerate(bl) if 'InParty("ED#ELARA")'.lower() in low(tr)
            and 'SetGlobal("ED#EETParting","GLOBAL",3)'.lower() in low(ac)]
    leave = [i for i, (tr, ac) in enumerate(bl) if any("leaveparty()" in a for a in low(ac))]
    if len(mine) != 1:
        fail(f"BDCUT61.BCS: want one InParty(\"ED#ELARA\") block setting ED#EETParting 3, found {len(mine)}")
    elif leave and mine[0] > leave[0]:
        fail("BDCUT61.BCS: the ED#EETParting 3 block comes after a LeaveParty() block")
    elif not has(bl[mine[0]][1], "CutSceneId(Player1)"):
        fail("BDCUT61.BCS: the ED#EETParting 3 block has no CutSceneId(Player1)")

# --- K#TELBGT: she never reaches the destroy blocks ------------------------
# EET's K#TELBGT counts K#FrameDelay 0 -> 1 -> 2 -> 3 over its first passes
# (DisableAI off; items; rest) and destroys Player2-6 on the pass at 3. Her
# blocks must never stall it: block A (K#FrameDelay below 3, once) asks her to
# leave and lets the pass go on; block B (K#FrameDelay 3, last resort) holds
# the pass back, but only for a bounded number of passes (ED#EETWait).
t = read("K#TELBGT.baf")
if t is not None:
    bl = blocks(t)
    IP = 'InParty("ED#ELARA")'.lower()
    destroy = [i for i, (tr, ac) in enumerate(bl) if any("destroyself()" in a for a in low(ac))]
    mine = [i for i, (tr, ac) in enumerate(bl) if IP in low(tr)]
    A = [i for i in mine if sorted(low(bl[i][0])) == sorted([IP, 'GlobalLT("K#FrameDelay","LOCALS",3)'.lower(), 'Global("ED#EETLeave","LOCALS",0)'.lower()])]
    B = [i for i in mine if IP in low(bl[i][0]) and 'Global("K#FrameDelay","LOCALS",3)'.lower() in low(bl[i][0])
         and any(x.startswith('globallt("ed#eetwait","locals",') for x in low(bl[i][0]))]
    if len(A) != 1:
        fail(f"K#TELBGT.BCS: want one block A (InParty, K#FrameDelay < 3, ED#EETLeave 0), found {len(A)}")
    else:
        ac = low(bl[A[0]][1])
        for a in ('ActionOverride("ED#ELARA",LeaveParty())', 'SetGlobal("ED#EETLeave","LOCALS",1)',
                  'SetGlobal("ED#EETParting","GLOBAL",3)', "Continue()"):
            if a.lower() not in ac: fail(f"K#TELBGT.BCS: block A lacks {a}")
    if len(B) != 1:
        fail(f"K#TELBGT.BCS: want one block B (InParty, K#FrameDelay 3, ED#EETWait below a limit), found {len(B)}")
    else:
        ac = low(bl[B[0]][1])
        for a in ('ActionOverride("ED#ELARA",LeaveParty())', 'IncrementGlobal("ED#EETWait","LOCALS",1)'):
            if a.lower() not in ac: fail(f"K#TELBGT.BCS: block B lacks {a}")
    for i in mine:
        if destroy and i > destroy[0]:
            fail("K#TELBGT.BCS: one of her blocks is after the first DestroySelf block")
        tr, ac = bl[i]
        if "continue()" not in low(ac) and not any(x.startswith('globallt("ed#eetwait"') for x in low(tr)):
            fail(f"K#TELBGT.BCS: block {tr} stops the pass without a bounded counter (softlock)")
        if any("destroyself" in a for a in low(ac)):
            fail(f"K#TELBGT.BCS: block {tr} destroys her")
    P0 = 'Global("ED#EETParting","GLOBAL",0)'.lower()
    for v, met in ((2, 'Global("ED#SoDMet","GLOBAL",1)'), (1, '!Global("ED#SoDMet","GLOBAL",1)')):
        hit = [b for b in bl if sorted(low(b[0])) == sorted([P0, met.lower(), '!InParty("ED#ELARA")'.lower()])
               and f'SetGlobal("ED#EETParting","GLOBAL",{v})'.lower() in low(b[1]) and "continue()" in low(b[1])]
        if len(hit) != 1:
            fail(f"K#TELBGT.BCS: want one block ED#EETParting 0 + {met} + !InParty -> {v} (with Continue()), found {len(hit)}")

# --- Dialogue helpers ------------------------------------------------------
def states(txt):
    st = {}
    for m in re.finditer(r"^IF (?:WEIGHT #(-?\d+) [^~]*)?~([^~]*)~ THEN BEGIN (\d+)(.*?)^END", txt, re.M | re.S):
        n = int(m.group(3))
        st[n] = {"w": int(m.group(1)) if m.group(1) else n, "t": m.group(2), "b": m.group(4), "n": n}
    return st
def reach(st, n):
    seen, todo = set(), [n]
    while todo:
        x = todo.pop()
        if x in seen or x not in st: continue
        seen.add(x); todo += [int(g) for g in re.findall(r"GOTO (\d+)", st[x]["b"])]
    return seen

# --- ED#E2: reunion variants ----------------------------------------------
t = read("ED#E2.d")
if t is not None:
    st = states(t)
    first = [s for s in st.values() if s["t"].strip() == 'Global("ED#E2Met","GLOBAL",0)']
    if len(first) != 1:
        fail("ED#E2.DLG: no single first-meeting state (ED#E2Met 0)")
    else:
        first = first[0]
        for g in ('GlobalLT("ED#EETParting","GLOBAL",2)', 'Global("ED#EETParting","GLOBAL",2)', 'Global("ED#EETParting","GLOBAL",3)'):
            hit = [s for s in st.values() if g in s["t"] and 'Global("ED#E2Met","GLOBAL",0)' in s["t"]
                   and 'Global("ED#E2Reunion","GLOBAL",1)' in s["t"]]
            if len(hit) != 1:
                fail(f"ED#E2.DLG: want one reunion state with {g}, ED#E2Met 0, ED#E2Reunion 1; found {len(hit)}"); continue
            s = hit[0]
            if s["w"] >= first["w"]:
                fail(f"ED#E2.DLG: reunion state {s['n']} ({g}) is evaluated after the first meeting")
            if first["n"] in reach(st, s["n"]):
                fail(f"ED#E2.DLG: reunion state {s['n']} ({g}) leads to the first meeting (have we met)")
            if not any("JoinParty()" in st[x]["b"] for x in reach(st, s["n"])):
                fail(f"ED#E2.DLG: reunion state {s['n']} ({g}) never offers JoinParty()")
        reps = re.findall(r"IF ~([^~]*)~ THEN REPLY #\d+ (?:/\*.*?\*/ )?DO ~([^~]*)~", first["b"])
        rr = [tr for tr, do in reps if 'SetGlobal("ED#E2Reunion","GLOBAL",1)' in do]
        if len(rr) != 1:
            fail(f"ED#E2.DLG: want one first-meeting reply setting ED#E2Reunion 1, found {len(rr)}")
        elif 'Global("ED#ElaraSpawned","GLOBAL",0)' not in rr[0]:
            fail(f"ED#E2.DLG: the first meeting's \"we travelled together\" reply is not gated on ED#ElaraSpawned 0 (trigger '{rr[0].strip()}')")
        n = len([s for s in st.values() if "ED#EETParting" in s["t"]])
        if n != 3:
            fail(f"ED#E2.DLG: {n} states are gated on ED#EETParting (want 3)")

# --- ED#E2J: caravan opener -----------------------------------------------
t = read("ED#E2J.d")
if t is not None:
    st = states(t)
    ask = [s["n"] for s in st.values() if "Tell me how it ended with him" in s["b"]]
    op = sorted([s for s in st.values() if 'Global("ED#E2Caravan","GLOBAL",1)' in s["t"]], key=lambda s: s["w"])
    if not ask:
        fail("ED#E2J.DLG: the Hask question state (SoA's own opener) was not found")
    if not op:
        fail("ED#E2J.DLG: no caravan opener (ED#E2Caravan 1)")
    else:
        o = op[0]
        r = reach(st, o["n"])
        if "REPLY #" in o["b"]:
            fail(f"ED#E2J.DLG: the EET caravan opener {o['n']} asks a question")
        if set(ask) & r:
            fail(f"ED#E2J.DLG: the EET caravan opener {o['n']} reaches the Hask question (state {sorted(set(ask) & r)})")
        tr = []
        for x in r:
            tr += re.findall(r"IF ~([^~]*)~ THEN (?:DO ~([^~]*)~)?", st[x]["b"])
        for v in (1, 2, 3):
            ok = [1 for trig, do in tr if f'Global("ED#E1Hask","GLOBAL",{v})' in trig
                  and f'SetGlobal("ED#E2Hask","GLOBAL",{v})' in do]
            if not ok: fail(f"ED#E2J.DLG: the EET caravan opener does not set ED#E2Hask {v} from ED#E1Hask {v}")
        for trig, do in tr:
            m = re.search(r'SetGlobal\("ED#E2Hask","GLOBAL",(\d)\)', do)
            if m and m.group(1) in "123" and f'Global("ED#E1Hask","GLOBAL",{m.group(1)})' not in trig:
                fail(f"ED#E2J.DLG: the EET caravan opener sets ED#E2Hask {m.group(1)} without ED#E1Hask {m.group(1)}: {trig.strip()}")
        if not any('GlobalLT("ED#E1Hask","GLOBAL",1)' in trig for trig, do in tr):
            fail("ED#E2J.DLG: the EET caravan opener has no path for ED#E1Hask 0 (act 1 not done)")

for m in bad: print(f"check: {m}")
sys.exit(1 if bad else 0)
