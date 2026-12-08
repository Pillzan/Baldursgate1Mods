# Checks of Throne of Bhaal on EET (lib/tob.tpa, lib/eet.tpa; Task 9), run by
# eet-checks.sh on the decompiled files in DIR:
#
#   python3 -I eet-tob-gate.py DIR
#
# Prints "check: <reason>" lines and exits 1 on failure.
#  - FATESP.DLG, state 6: exactly one reply that sets ED#E2Summoned 1 (alive,
#    not in the party, not in the pocket plane, ED#E2Summoned 0; GOTO the
#    "As you wish" state that AddXP2DA's and leaves), and exactly one reply for
#    Dead("ED#ELARA") that goes to the vanilla "dead" state, the one EET's own
#    Dead() replies go to. Nothing else in FATESP names her (EET's list has no
#    entry for her: no double entry).
#  - AR4000.BCS: EET's ToB start never names her.
#  - AR4500.BCS: the creature case (she exists: ED#E2Spawned 1 or
#    BeenInParty, alive, not in the party: MoveGlobal, ED#EETTobMoved 1), the
#    stranger case (ED#E2Spawned 0, !BeenInParty: CreateCreature("ED#E2T")),
#    both guarded by ED#E2Summoned 1 and ED#E2SpawnPlane 0 and setting it to 1;
#    the fix-up block once she stands in AR4500 (ED#EETTobMoved 1 -> 3:
#    DEFAULT cleared, ChangeAIScript("ED#E225",OVERRIDE)), and ED#E2Met 1 for
#    a BG1/SoD companion (BeenInParty) so ED#E25P greets her as known.
#    The creature case starts ED#EETTobLostTimer (at least 10 s); one fallback
#    block (ED#EETTobMoved 1, timer expired, she is alive, not in the party
#    and not in AR4500) creates ED#E2T instead, after ED#EETTobMoved 4.
#  - ED#E225.BCS (EET): every SoA talk state of ED#E2J that a ready (odd)
#    SoA counter would let play on a click in ToB (EET_end makes ED#E2J her
#    ToB join file) is closed by a block above the first StartDialog block
#    that changes that counter. SoA's names talk (ED#E2Caravan 7, restarting
#    ED#E2TalkTimer) is SoA-only (Chapter below 20), so ToB's own names talk
#    (ED#E2TobTimer) plays for ED#E2Caravan 7 in ToB; ToB's has no such gate.
#  - ED#E225.BCS: her own fix-up (ED#EETTobMoved 3 -> 2 as the last action:
#    scripts, SetDialogue("ED#E25P"), talked-to 0, EA, specifics, bd_joined,
#    ED#DAWN -> ED#DAWN2, ED#E2Spawned 1), above the greeting.
#  - ED#E225.BCS: the ToB XP floor (2500000, as EET's XP_ToB block: InParty,
#    XPLT(Myself), once per LOCALS), and a hold block for ED#EETTobMoved 1
#    above the summoned greeting, so she cannot greet with her SoA dialogue
#    before AR4500 has fixed her up.
#  - ED#E2.BCS: the ToB override switch at chapter 19 (EET's 25DIALOG.2DA has
#    no override column, so this block is the mechanism on EET).
#  - ED#ELARA.BCS (BG1): the first block destroys a never-recruited BG1 Elara
#    out of the party after chapter 7.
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
def same(xs, ys): return sorted(low(xs)) == sorted(low(ys))

def self_fixup(fname, bl, flag, dlg, extra):
    """As in eet-soa-gate.py: one block, trigger exactly flag 3, the resets on
    herself, the extra global, flag 2 as the very last action, no Continue()."""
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

E = "ED#ELARA"
SUM0, SUM1 = 'Global("ED#E2Summoned","GLOBAL",0)', 'Global("ED#E2Summoned","GLOBAL",1)'
SP0, SP1 = 'Global("ED#E2SpawnPlane","GLOBAL",0)', 'SetGlobal("ED#E2SpawnPlane","GLOBAL",1)'

# --- FATESP, state 6 ---------------------------------------------------------
t = read("FATESP.d")
if t is not None:
    states = {}
    for m in re.finditer(r"^IF ~(.*?)~ THEN BEGIN (\d+)(.*?)^END", t, re.M | re.S):
        states[int(m.group(2))] = m.group(3)
    s6 = states.get(6)
    if s6 is None:
        fail("FATESP.DLG has no state 6")
    else:
        reps = []
        for m in re.finditer(r"^\s*IF ~(.*?)~ THEN REPLY #\d+.*?(?:DO ~(.*?)~\s*)?(?:GOTO (\d+)|EXIT)", s6, re.M | re.S):
            reps.append(([l.strip() for l in m.group(1).splitlines() if l.strip()],
                         [l.strip() for l in (m.group(2) or "").splitlines() if l.strip()],
                         int(m.group(3)) if m.group(3) else None))
        mine = [r for r in reps if any(E.lower() in x.lower() or "ed#e2summoned" in x.lower() for x in r[0] + r[1])]
        summon = [r for r in mine if 'SetGlobal("ED#E2Summoned","GLOBAL",1)'.lower() in low(r[1])]
        dead = [r for r in mine if 'Dead("ED#ELARA")'.lower() in low(r[0])]
        if len(summon) != 1:
            fail(f"FATESP.DLG state 6: want exactly one reply setting ED#E2Summoned 1, found {len(summon)}")
        for tr, ac, g in summon:
            want = ['!Dead("ED#ELARA")', '!InParty("ED#ELARA")', '!InMyArea("ED#ELARA")', SUM0]
            if not same(tr, want): fail(f"FATESP.DLG: the summon reply's trigger is {tr}, want {want}")
            if g != 8: fail(f"FATESP.DLG: the summon reply goes to {g}, want 8 (As you wish)")
        # Vanilla "dead" state: where EET's own Dead() replies go.
        vdead = {r[2] for r in reps if r not in mine and any(re.match(r'dead\("[^"]+"\)$', x.lower()) for x in r[0])}
        if len(dead) != 1:
            fail(f"FATESP.DLG state 6: want exactly one Dead(\"ED#ELARA\") reply, found {len(dead)}")
        for tr, ac, g in dead:
            if not same(tr, [SUM0, 'Dead("ED#ELARA")']): fail(f"FATESP.DLG: the dead reply's trigger is {tr}")
            if len(vdead) != 1 or g not in vdead: fail(f"FATESP.DLG: the dead reply goes to {g}, EET's dead replies go to {sorted(vdead)}")
        if len(mine) != len(summon) + len(dead):
            fail(f"FATESP.DLG state 6: {len(mine)} replies name her, want 2")
    others = "".join(v for k, v in states.items() if k != 6)
    if E.lower() in others.lower() or "ed#e2summoned" in others.lower():
        fail("FATESP.DLG: a state other than 6 names her")

# --- AR4000: EET's ToB start does not handle her ----------------------------
t = read("AR4000.baf")
if t is not None and "ed#" in t.lower():
    fail("AR4000.BCS names an ED# resource or global")

# --- AR4500 --------------------------------------------------------------------
M1, M2 = 'Global("ED#EETTobMoved","GLOBAL",1)', 'SetGlobal("ED#EETTobMoved","GLOBAL",2)'
t = read("AR4500.baf")
if t is not None:
    allb = blocks(t)
    mine = [b for b in allb if any("ed#" in x.lower() for x in b[0] + b[1])]
    creature = [b for b in mine if same(b[0], [SUM1, SP0, "OR(2)", 'Global("ED#E2Spawned","GLOBAL",1)',
                                               'BeenInParty("ED#ELARA")', '!Dead("ED#ELARA")', '!InParty("ED#ELARA")'])]
    stranger = [b for b in mine if same(b[0], [SUM1, SP0, 'Global("ED#E2Spawned","GLOBAL",0)',
                                               '!BeenInParty("ED#ELARA")', '!Dead("ED#ELARA")'])]
    fix = [b for b in mine if same(b[0], [M1, 'AreaCheckObject("AR4500","ED#ELARA")'])]
    met = [b for b in mine if same(b[0], [M1, 'BeenInParty("ED#ELARA")', 'Global("ED#E2Met","GLOBAL",0)'])
           and has(b[1], 'SetGlobal("ED#E2Met","GLOBAL",1)') and "continue()" in low(b[1])]
    if len(met) != 1: fail(f"AR4500.BCS: want one block giving a BG1/SoD companion ED#E2Met 1, found {len(met)}")
    if len(creature) != 1: fail(f"AR4500.BCS: want one creature-case block, found {len(creature)}")
    if len(stranger) != 1: fail(f"AR4500.BCS: want one stranger-case block, found {len(stranger)}")
    if len(fix) != 1: fail(f"AR4500.BCS: want one fix-up block (ED#EETTobMoved 1, AreaCheckObject), found {len(fix)}")
    area_handover("AR4500.BCS", allb, fix, "ED#EETTobMoved", "AR4500", "ED#E225", "ED#EETTobFixTimer")
    lost = [b for b in mine if same(b[0], [M1, 'RealGlobalTimerExpired("ED#EETTobLostTimer","GLOBAL")',
                                           '!AreaCheckObject("AR4500","ED#ELARA")', '!Dead("ED#ELARA")', '!InParty("ED#ELARA")'])]
    if len(lost) != 1: fail(f"AR4500.BCS: want one fallback block (ED#EETTobMoved 1, ED#EETTobLostTimer expired, !AreaCheckObject, !Dead, !InParty), found {len(lost)}")
    for tr, ac in lost:
        la = low(ac); cc = [i for i, a in enumerate(la) if a.startswith('createcreature("ed#e2t",[1999.1218],')]
        st4 = 'setglobal("ed#eettobmoved","global",4)'
        if not cc: fail("AR4500.BCS: the fallback block does not CreateCreature(\"ED#E2T\",[1999.1218],...)")
        if st4 not in la: fail("AR4500.BCS: the fallback block does not set ED#EETTobMoved 4")
        elif cc and la.index(st4) > cc[0]: fail("AR4500.BCS: the fallback block creates ED#E2T before it sets ED#EETTobMoved 4")
    for tr, ac in creature:
        lt = [re.search(r",(\d+)\)$", re.sub(r",THREE_MINUTES\)$", ",15)", a)) for a in ac if a.lower().startswith('realsetglobaltimer("ed#eettoblosttimer","global",')]
        if len(lt) != 1 or not lt[0] or int(lt[0].group(1)) < 10:
            fail("AR4500.BCS: the creature case does not start ED#EETTobLostTimer (at least 10 s)")
    if len(mine) != 6: fail(f"AR4500.BCS: {len(mine)} blocks name ED# resources, want 6")
    for tr, ac in creature:
        for a in ('MoveGlobal("AR4500","ED#ELARA",[1999.1218])', SP1, 'SetGlobal("ED#EETTobMoved","GLOBAL",1)'):
            if not has(ac, a): fail(f"AR4500.BCS: the creature case lacks {a}")
        if has(ac, "CreateCreature("): fail("AR4500.BCS: the creature case creates a creature")
    for tr, ac in stranger:
        for a in ('CreateCreature("ED#E2T",[1999.1218],', SP1):
            if not has(ac, a): fail(f"AR4500.BCS: the stranger case lacks {a}")
    # The area block only switches her scripts (ED#EETTobMoved 3 at once);
    # ED#E225 does the fix-up on herself and sets 2 last.
    for tr, ac in fix:
        for a in ('SetGlobal("ED#EETTobMoved","GLOBAL",3)',
                  'ActionOverride("ED#ELARA",ChangeAIScript("",DEFAULT))',
                  'ActionOverride("ED#ELARA",ChangeAIScript("ED#E225",OVERRIDE))'):
            if not has(ac, a): fail(f"AR4500.BCS: the fix-up block lacks {a}")
        if has(ac, M2): fail("AR4500.BCS: the fix-up block sets ED#EETTobMoved 2 itself (her own script must, last)")
    if [b for b in allb if 'CreateCreature("ED#E2T"'.lower() in " ".join(low(b[1])) and b not in stranger and b not in lost]:
        fail("AR4500.BCS: ED#E2T is created outside the stranger case")

# --- ED#E225: XP floor and the hold block ------------------------------------
t = read("ED#E225.baf")
if t is not None:
    bl = blocks(t)
    xp = [b for b in bl if same(b[0], ['Global("ED#EETTobXP","LOCALS",0)', "InParty(Myself)", "XPLT(Myself,2500000)"])
          and has(b[1], "ChangeStat(Myself,XP,2500000,SET)") and has(b[1], 'SetGlobal("ED#EETTobXP","LOCALS",1)')
          and "continue()" in low(b[1])]
    if len(xp) != 1:
        fail(f"ED#E225.BCS: want one ToB XP floor block (ED#EETTobXP LOCALS 0, InParty, XPLT(Myself,2500000)), found {len(xp)}")
    self_fixup("ED#E225.BCS", bl, "ED#EETTobMoved", "ED#E25P", 'SetGlobal("ED#E2Spawned","GLOBAL",1)')
    fx = [i for i, b in enumerate(bl) if same(b[0], ['Global("ED#EETTobMoved","GLOBAL",3)'])]
    hold = [i for i, b in enumerate(bl) if same(b[0], [M1])]
    greet = [i for i, b in enumerate(bl) if SUM1.lower() in low(b[0]) and has(b[1], "StartDialog")]
    if len(hold) != 1:
        fail(f"ED#E225.BCS: want one hold block (ED#EETTobMoved 1), found {len(hold)}")
    elif not greet or hold[0] > greet[0]:
        fail("ED#E225.BCS: the hold block does not come before the summoned greeting")
    elif "continue()" in low(bl[hold[0]][1]):
        fail("ED#E225.BCS: the hold block continues to the blocks below")
    if fx and greet and fx[0] > greet[0]:
        fail("ED#E225.BCS: the fix-up block does not come before the summoned greeting")

# --- SoA talks do not play in ToB (EET_end: ED#E2J is her ToB join file) ------
SOA_COUNTERS = ("ED#E2Friend", "ED#E2Rom", "ED#E2After", "ED#E2RomBye", "ED#E2AccuDead", "ED#E2PrelateDead",
                "ED#E2RomSoul", "ED#E2RomFear", "ED#E2RomEve")
t, t225 = read("ED#E2J.d"), read("ED#E225.baf")
if t is not None and t225 is not None:
    sts = re.findall(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN \d+(.*?)^END", t, re.M | re.S)
    terms = set()
    for trig, body in sts:
        for m in re.finditer(r'(?<!!)Global\("([^"]+)","GLOBAL",(\d+)\)', trig):
            if m.group(1).lower() in [c.lower() for c in SOA_COUNTERS]:
                terms.add((m.group(1), m.group(0)))
    if len(terms) < 30:
        fail(f"ED#E2J.DLG: only {len(terms)} SoA talk triggers found (want the friendship, romance, after-hearing and note states)")
    bl = blocks(t225)
    # Component 4's ToB scene start sits on top (EXTEND_TOP) but needs
    # ED#E2Stay, which only a ToB talk sets, so the SoA states are closed first.
    first_talk = min([i for i, b in enumerate(bl) if any(a.lower().startswith("startdialog") for a in b[1])
                      and not any("ed#maturepending" in x for x in low(b[0]))] or [len(bl)])
    for name, term in sorted(terms):
        ok = [b for b in bl[:first_talk] if term.lower() in low(b[0])
              and any(a.lower().startswith((f'incrementglobal("{name.lower()}"', f'setglobal("{name.lower()}"')) for a in b[1])]
        if not ok: fail(f"ED#E225.BCS: no block above the talk start closes the SoA state {term}")
    def lt20(trig): return 'globallt("chapter","global",20)' in trig.lower()
    # The names talk's replies set the timer a state or two further on: find
    # which talk a top state is by the timer its GOTO chain restarts.
    def reach_text(n, allst):
        seen, todo, out = set(), [n], ""
        while todo:
            x = todo.pop()
            if x in seen or x not in allst: continue
            seen.add(x); out += allst[x][1]; todo += [int(g) for g in re.findall(r"GOTO (\d+)", allst[x][1])]
        return out
    allst = {int(m.group(2)): (m.group(1), m.group(3)) for m in re.finditer(
        r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)(.*?)^END", t, re.M | re.S)}
    tops = [n for n, (trig, body) in allst.items() if 'Global("ED#E2Caravan","GLOBAL",7)' in trig]
    soa = [n for n in tops if "ED#E2TalkTimer" in reach_text(n, allst)]
    tob = [n for n in tops if "ED#E2TobTimer" in reach_text(n, allst)]
    if len(soa) != 1: fail(f"ED#E2J.DLG: want one SoA names talk (ED#E2Caravan 7, ED#E2TalkTimer), found {len(soa)}")
    for n in soa:
        if not lt20(allst[n][0]): fail(f"ED#E2J.DLG: SoA's names talk (state {n}) is not SoA-only (GlobalLT(\"Chapter\",\"GLOBAL\",20))")
    for n in tob:
        if lt20(allst[n][0]): fail(f"ED#E2J.DLG: ToB's names talk (state {n}) is gated to SoA")

# --- ED#E2: the ToB switch at chapter 19 -------------------------------------
t = read("ED#E2.baf")
if t is not None:
    sw = [b for b in blocks(t) if same(b[0], ['GlobalGT("Chapter","GLOBAL",19)'])
          and has(b[1], 'ChangeAIScript("ED#E225",OVERRIDE)')]
    if len(sw) != 1: fail(f"ED#E2.BCS: want one ToB switch block (Chapter > 19), found {len(sw)}")

# --- ED#ELARA (BG1): a never-recruited BG1 Elara leaves after chapter 7 -------
t = read("ED#ELARA.baf")
if t is not None:
    bl = blocks(t)
    if not bl or not same(bl[0][0], ["!InPartyAllowDead(Myself)", 'Global("ED#ElaraTalkTimerStarted","GLOBAL",0)', 'GlobalGT("CHAPTER","GLOBAL",7)']) \
       or low(bl[0][1]) != ["destroyself()"]:
        fail("ED#ELARA.BCS: the first block is not !InPartyAllowDead/ED#ElaraTalkTimerStarted 0/CHAPTER > 7 -> DestroySelf()")

for m in bad: print(f"check: {m}")
sys.exit(1 if bad else 0)
