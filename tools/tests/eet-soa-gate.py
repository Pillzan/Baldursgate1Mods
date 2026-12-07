# Checks of the SoD to SoA move on EET (lib/eet.tpa, Task 8), run by
# eet-checks.sh on the decompiled files in DIR:
#
#   python3 -I eet-soa-gate.py DIR
#
# Prints "check: <reason>" lines and exits 1 on failure.
#  - AR0903.BCS: the spawn blocks, all guarded by ED#E2Spawned 0 and setting
#    it to 1: case 1 (BeenInParty, alive: MoveGlobal and reset, XP floor
#    300000 in its own block, ED#DAWN swapped, ED#E2Reunion 1), case 2 (never
#    in the party: CreateCreature("ED#E2")), case 3 (dead: nothing else).
#  - BDCUT61.BCS (the arrest): ED#EETParting 3 while she is in the party,
#    before any block makes the party leave.
#  - K#TELBGT.BCS (SoD to SoA): a block that makes her leave the party without
#    Continue(), before the first DestroySelf block; ED#EETParting 1/2 when 0.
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
def has(xs, s): return any(x.lower().startswith(s.lower()) for x in xs)

# --- AR0903 ---------------------------------------------------------------
S0 = 'Global("ED#E2Spawned","GLOBAL",0)'
S1 = 'SetGlobal("ED#E2Spawned","GLOBAL",1)'
BIP, NBIP = 'BeenInParty("ED#ELARA")', '!BeenInParty("ED#ELARA")'
ND, DEAD = '!Dead("ED#ELARA")', 'Dead("ED#ELARA")'
XPLT, NXPLT = 'XPLT("ED#ELARA",300000)', '!XPLT("ED#ELARA",300000)'
t = read("AR0903.baf")
if t is not None:
    bl = [b for b in blocks(t) if S0.lower() in low(b[0])]
    def find(trigs): return [b for b in bl if sorted(low(b[0])) == sorted(low(trigs))]
    case1 = find([S0, BIP, ND, XPLT]) + find([S0, BIP, ND, NXPLT])
    case2 = find([S0, NBIP, ND])
    case3 = find([S0, DEAD])
    if len(bl) != 4 or len(case1) != 2 or len(case2) != 1 or len(case3) != 1:
        fail(f"AR0903.BCS: want 4 ED#E2Spawned blocks (case 1 with and without XPLT, "
             f"case 2, case 3), found {len(bl)}: case 1 {len(case1)}, case 2 {len(case2)}, case 3 {len(case3)}")
    for trig, acts in bl:
        if S1.lower() not in low(acts):
            fail(f"AR0903.BCS: block {trig} does not set ED#E2Spawned 1")
    for trig, acts in case1:
        for a in ('MoveGlobal("AR0903","ED#ELARA",[', 'ActionOverride("ED#ELARA",ChangeAIScript("ED#E2",OVERRIDE))',
                  'ActionOverride("ED#ELARA",SetDialog', 'ActionOverride("ED#ELARA",LeaveParty())',
                  'ActionOverride("ED#ELARA",ChangeAIScript("",DEFAULT))',
                  'TakeItemReplace("ED#DAWN2","ED#DAWN","ED#ELARA")', 'SetGlobal("ED#E2Reunion","GLOBAL",1)'):
            if not has(acts, a): fail(f"AR0903.BCS: case 1 block {trig} lacks {a}")
        xp = has(acts, 'ChangeStat("ED#ELARA",XP,300000,SET)')
        if xp != (XPLT.lower() in low(trig)):
            fail(f"AR0903.BCS: case 1 block {trig}: XP floor only where XPLT 300000 (has ChangeStat: {xp})")
    for trig, acts in case2:
        if not has(acts, 'CreateCreature("ED#E2",'): fail("AR0903.BCS: case 2 does not CreateCreature(\"ED#E2\")")
    for trig, acts in case3:
        if [a for a in low(acts) if a not in (S1.lower(), "continue()")]:
            fail(f"AR0903.BCS: case 3 (dead) does more than set ED#E2Spawned: {acts}")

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
t = read("K#TELBGT.baf")
if t is not None:
    bl = blocks(t)
    destroy = [i for i, (tr, ac) in enumerate(bl) if any("destroyself()" in a for a in low(ac))]
    safe = [i for i, (tr, ac) in enumerate(bl) if 'InParty("ED#ELARA")'.lower() in low(tr)
            and 'ActionOverride("ED#ELARA",LeaveParty())'.lower() in low(ac)]
    if len(safe) != 1:
        fail(f"K#TELBGT.BCS: want one InParty(\"ED#ELARA\") block that makes her leave the party, found {len(safe)}")
    else:
        tr, ac = bl[safe[0]]
        if not destroy or safe[0] > destroy[0]:
            fail("K#TELBGT.BCS: her leave-party block is not before the first DestroySelf block")
        if "continue()" in low(ac) or any("destroyself" in a for a in low(ac)):
            fail("K#TELBGT.BCS: her leave-party block must stop the pass (no Continue(), no DestroySelf())")
        if 'SetGlobal("ED#EETParting","GLOBAL",3)'.lower() not in low(ac):
            fail("K#TELBGT.BCS: her leave-party block does not set ED#EETParting 3")
    P0 = 'Global("ED#EETParting","GLOBAL",0)'.lower()
    for v, met in ((2, 'Global("ED#SoDMet","GLOBAL",1)'), (1, '!Global("ED#SoDMet","GLOBAL",1)')):
        hit = [b for b in bl if sorted(low(b[0])) == sorted([P0, met.lower()])
               and f'SetGlobal("ED#EETParting","GLOBAL",{v})'.lower() in low(b[1]) and "continue()" in low(b[1])]
        if len(hit) != 1:
            fail(f"K#TELBGT.BCS: want one block ED#EETParting 0 + {met} -> {v} (with Continue()), found {len(hit)}")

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
