# Checks of the wave 3 plot talks (romance talks 20-24, bg2/dlg/romance2.d and
# the PLOT TALKS blocks of ED#E2.baf), run by bg2-checks.sh and eet-checks.sh
# on the decompiled files in DIR (ED#E2.baf and ED#E2J.d; for the vigil also
# ED#E2P.d, BALDUR.baf and ED#E225.baf):
#
#   python3 -I wave3-gate.py DIR [CHAPTER_OFFSET]
#
# CHAPTER_OFFSET is 0 on BG2:EE and 12 on EET (%ed_ch_n% = n + offset).
# Prints "check: <reason>" lines and exits 1 on failure.
#  - plot_gates: the raise blocks of talks 20-24 and the skip block of talk 21.
#  - plot_done_on_reply: every reply of each opening state makes its thread
#    "heard" and restarts ED#E2TalkTimer.
#  - plot_exclusive: arc-gate.sh's arc_exclusive_fallbacks on the dialogue.
#  - plot_mature_free: no plot block or state reads or writes ED#Mature. The
#    vigil blocks read only ED#MaturePending 0 (they wait for "ED#MaturePending
#    0 and (IS#MaturePending 0 or Isolde not in party)").
#  - block order: aftermath > vigil > caravan > romance > friendship, and every
#    other raise block waits while a vigil talk or a plot talk is ready.
#  - plot_needs_party, rivalry_wait, vigil_before_plot: the plot blocks need
#    her InParty, wait for the rivalry gates, and talk 19 goes before them.
#  - vigil_guards, vigil_old_save, vigil_lost_branch, vigil_leave,
#    vigil_return, vigil_full_party, vigil_chapter4_exit, no_romance_vigil:
#    the knighting vigil (talk 19, 19f, the farewell, the return; values from
#    lib/config.tpa; the world script blocks, the ED#E2P recruit path and the
#    ToB cleanup in ED#E225.baf), and ed_vigil_19, ed_vigil_busy,
#    ed_vigil_return: the dialogue states (Prelate lines gated on
#    Dead("hprelate"), Bodhi on Dead("c6bodhi")).
#  - tob_knight_variants, knight_squire_audit: after the vigil (ED#E2Knight 1,
#    ED#E2Quest 2) no ToB or SoA line calls her a squire, the ToB verdict
#    letter gives her a lance of knights, old saves keep every line and the
#    variants are exclusive (needs ED#E25J.d, the banter files and ED#E2B.d too).
import os, re, subprocess, sys

d = sys.argv[1]
off = int(sys.argv[2]) if len(sys.argv) > 2 else 0
bad = []
def fail(m): bad.append(m)
def read(name):
    p = os.path.join(d, name)
    if not os.path.exists(p):
        fail(f"{name} was not decompiled"); return ""
    return open(p, encoding="latin-1").read()

def ch(n): return n + off
def G(name, v): return f'Global("{name}","GLOBAL",{v})'
def NG(name, v): return '!' + G(name, v)
CH = lambda n: f'Global("Chapter","GLOBAL",{ch(n)})'
CHGT = lambda n: f'GlobalGT("Chapter","GLOBAL",{ch(n)})'

baf = read("ED#E2.baf")
blocks = []
for m in re.finditer(r'(?ms)^IF\s*$(.*?)^END\s*$', baf):
    t = re.sub(r'[ \t]*//[^\n]*', '', m.group(1))
    blocks.append([l.strip() for l in t.splitlines() if l.strip()])

def find(what, need, act, groups=()):
    """The one block that has every line of ACT (its actions) and NEED; each
    of GROUPS is the exact content of one OR(n) of the block."""
    hits = [b for b in blocks if all(a in b for a in act)]
    if len(hits) != 1:
        fail(f"{what}: found {len(hits)} blocks with {act}, want 1"); return
    for n in need:
        if n not in hits[0]:
            fail(f"{what}: the block lacks {n}")
    ors = []
    for i, l in enumerate(hits[0]):
        m = re.fullmatch(r"OR\((\d+)\)", l)
        if m: ors.append(set(hits[0][i + 1:i + 1 + int(m.group(1))]))
    for g in groups:
        if set(g) not in ors:
            fail(f"{what}: no OR({len(g)}) of exactly {sorted(g)}")

PLOT_READY = [G("ED#E2RomSoul", 1), G("ED#E2RomSoul", 3), G("ED#E2RomFear", 1), G("ED#E2RomFear", 3), G("ED#E2RomEve", 1)]
COMMON = [G("ED#E2Rom", 36), G("ED#E2RomActive", 1), 'RealGlobalTimerExpired("ED#E2TalkTimer","GLOBAL")', "InParty(Myself)"]
# plot_gates
find("talk 20 raise", COMMON + [CHGT(4), G("ED#E2RomSoul", 0)], ['IncrementGlobal("ED#E2RomSoul","GLOBAL",1)', G("ED#E2RomSoul", 0)])
# talk 22 also increments Soul, but from 2: tell them apart by the Soul 0/2 line
find("talk 22 raise", COMMON + [G("ED#E2RomSoul", 2)], ['IncrementGlobal("ED#E2RomSoul","GLOBAL",1)', G("ED#E2RomSoul", 2)])
find("talk 21 raise", COMMON + [CH(5), G("ED#E2RomFear", 0)], ['IncrementGlobal("ED#E2RomFear","GLOBAL",1)'])
find("talk 23 raise", COMMON + [CHGT(5), G("ED#E2RomFear", 2), G("ED#E2RomFear", 9)], ['SetGlobal("ED#E2RomFear","GLOBAL",3)', G("ED#E2RomFear", 2)],
     groups=[[G("ED#E2RomFear", 2), G("ED#E2RomFear", 9)]])
find("talk 24 raise", COMMON + [G("ED#E2RomSoul", 4), G("ED#E2RomFear", 4), G("ED#E2RomFear", 9), CH(6), CH(7), G("ED#E2RomEve", 0)], ['IncrementGlobal("ED#E2RomEve","GLOBAL",1)'],
     groups=[[G("ED#E2RomFear", 4), G("ED#E2RomFear", 9)], [CH(6), CH(7)]])
find("talk 21 drop", COMMON[3:] + [CHGT(5), G("ED#E2RomFear", 1), 'SetGlobal("ED#E2FearSkip","GLOBAL",1)'], ['SetGlobal("ED#E2RomFear","GLOBAL",9)', G("ED#E2RomFear", 1)])
if not any(G("ED#E2RomFear", 1) in b and any(a.startswith('RealSetGlobalTimer("ED#E2TalkTimer"') for a in b) for b in blocks):
    fail("talk 21 drop: the block does not restart ED#E2TalkTimer")
find("talk 21 skip", [CHGT(5), G("ED#E2RomFear", 0), 'SetGlobal("ED#E2FearSkip","GLOBAL",1)'], ['SetGlobal("ED#E2RomFear","GLOBAL",9)', G("ED#E2RomFear", 0)])
# Every raise block waits while another talk is ready; no old raise block
# raises while a plot talk is ready.
for i, b in enumerate(blocks):
    if 'RealGlobalTimerExpired("ED#E2TalkTimer","GLOBAL")' in b and any(a.startswith("IncrementGlobal(") or a == 'SetGlobal("ED#E2RomFear","GLOBAL",3)' for a in b):
        for r in PLOT_READY:
            if NG(*re.findall(r'"([^"]+)","GLOBAL",(\d+)', r)[0]) not in b:
                fail(f"a raise block (#{i}, {[a for a in b if a.startswith('Increment')]}) does not wait for {r}")
find("plot start", [G("ED#E2RomActive", 1)] + PLOT_READY + ["IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])"], ["StartDialogNoSet(Player1)", G("ED#E2RomEve", 1)], groups=[PLOT_READY])

# plot_done_on_reply
def has(text, t):
    # T as a condition of text; a plain Global(...) never matches !Global(...).
    return t in text if t.startswith('!') else re.search(r'(?<!!)' + re.escape(t), text) is not None
REPLY = r'(?s)IF ~[^~]*~ THEN REPLY #\d+ /\*.*?\*/(?: DO ~([^~]*)~)?\s*(?:GOTO|EXIT|EXTERN)'
J = read("ED#E2J.d")
# EET_end's merge adds "/* Triggers after states ... */" after WEIGHT; drop it so
# the state patterns (and arc-gate.sh's) see the same text as on BG2:EE.
J = re.sub(r'(WEIGHT #-?\d+) /\*.*?\*/\s*', r'\1 ', J, flags=re.S)
import tempfile
JCLEAN = tempfile.NamedTemporaryFile("w", suffix=".d", delete=False, encoding="latin-1")
JCLEAN.write(J); JCLEAN.close()
states = [(m.group(1), m.group(2)) for m in re.finditer(r'(?ms)^IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN\b(.*?)^END\b', J)]
TIMER = 'RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL"'
OPEN = [  # (name, trigger lines, heard value)
    ("talk 20", [G("ED#E2RomSoul", 1)], ("ED#E2RomSoul", 2)),
    ("talk 21", [G("ED#E2RomFear", 1)], ("ED#E2RomFear", 2)),
    ("talk 22", [G("ED#E2RomSoul", 3)], ("ED#E2RomSoul", 4)),
    ("talk 23 (callback)", [G("ED#E2RomFear", 3), G("ED#E2FearSkip", 0)], ("ED#E2RomFear", 4)),
    ("talk 23 (no callback)", [G("ED#E2RomFear", 3), G("ED#E2FearSkip", 1)], ("ED#E2RomFear", 4)),
    ("talk 24", [G("ED#E2RomEve", 1), NG("ED#E2Knight", 1)], ("ED#E2RomEve", 2)),
    ("talk 24 (knighted)", [G("ED#E2RomEve", 1), G("ED#E2Knight", 1)], ("ED#E2RomEve", 2)),
]
for name, trig, (g, v) in OPEN:
    hits = [s for s in states if all(has(s[0], t) for t in trig)]
    # the state whose trigger has exactly these conditions (not a variant's)
    hits = [s for s in hits if (s[0].count("ED#E2FearSkip") == sum(1 for t in trig if "FearSkip" in t)) and (s[0].count("ED#E2Knight") == sum(1 for t in trig if "Knight" in t))]
    if len(hits) != 1:
        fail(f"{name}: found {len(hits)} opening states, want 1"); continue
    body = hits[0][1]
    reps = re.findall(REPLY, body)
    if len(reps) < 2:
        fail(f"{name}: the opening state has {len(reps)} replies"); continue
    for i, act in enumerate(reps):
        if f'SetGlobal("{g}","GLOBAL",{v})' not in act:
            fail(f"{name}: reply {i + 1} does not set {g} to {v}")
        if TIMER not in act:
            fail(f"{name}: reply {i + 1} does not restart ED#E2TalkTimer")
        if 'ED#E2RomActive' in act and 'SetGlobal("ED#E2RomActive"' in act:
            fail(f"{name}: reply {i + 1} changes ED#E2RomActive (it must never end the romance)")
# Talk 20's stance replies, and no state of a plot talk ends the romance.
st20 = [s for s in states if G("ED#E2RomSoul", 1) in s[0]]
if len(st20) == 1:
    acts = re.findall(REPLY, st20[0][1])
    n1 = sum('SetGlobal("ED#E2SoulStance","GLOBAL",1)' in a for a in acts)
    n2 = sum('SetGlobal("ED#E2SoulStance","GLOBAL",2)' in a for a in acts)
    if n1 < 1 or n2 < 1:
        fail("talk 20: its replies must set ED#E2SoulStance 1 and 2")
PLOTG = ("ED#E2RomSoul", "ED#E2RomFear", "ED#E2RomEve", "ED#E2SoulStance", "ED#E2FearSkip")
# Talk 22 has one stance-dependent line.
if not any(G("ED#E2SoulStance", 2) in s[1] and NG("ED#E2SoulStance", 2) in s[1] for s in states):
    fail("talk 22: no state branches on ED#E2SoulStance 2 / not 2")
# Talk 24: knighted and not, exclusive.
if not any(G("ED#E2Knight", 1) in s[1] and NG("ED#E2Knight", 1) in s[1] for s in states):
    fail("talk 24: no state branches on ED#E2Knight 1 / not 1")

# plot_exclusive
here = os.path.dirname(os.path.abspath(__file__))
r = subprocess.run(["/bin/sh", "-c", '. "$1"; arc_exclusive_fallbacks "$2" "$3"', "sh", os.path.join(here, "arc-gate.sh"),
                    JCLEAN.name, "ED#E2SoulStance|ED#E2Knight|ED#E2FearSkip|ED#E2Quest|ED#E2RomActive"],
                   capture_output=True, text=True)
if r.returncode != 0:
    fail("plot_exclusive: " + (r.stdout + r.stderr).strip().replace("\n", " | "))

# plot_mature_free
# The vigil's blocks wait for ED#MaturePending 0 (the spec's departure gate);
# that one read is allowed there, nothing else.
for i, b in enumerate(blocks):
    m = [l for l in b if "ED#Mature" in l]
    if any("ED#E2Vigil" in l for l in b):
        m = [l for l in m if l != 'Global("ED#MaturePending","GLOBAL",0)']
    if any(g in l for l in b for g in PLOTG) and m:
        fail(f"plot_mature_free: block #{i} of ED#E2.baf reads or writes ED#Mature")
for trig, body in states:
    if any(g in trig + body for g in PLOTG) and "ED#Mature" in trig + body:
        fail("plot_mature_free: a plot state reads or writes ED#Mature")

os.unlink(JCLEAN.name)

# =============================================================================
# The knighting vigil (talk 19, 19f, the friendship farewell, the return):
# ED#E2.baf, ED#E2J.d, ED#E2P.d, the SoA world script BALDUR.baf (vigil.baf
# on top) and ED#E225.baf (the ToB cleanup), all decompiled into DIR.
# =============================================================================
repo = os.path.dirname(os.path.dirname(here))
cfg = open(os.path.join(repo, "ED_Elara", "lib", "config.tpa"), encoding="latin-1").read()
def cfgv(name):
    m = re.search(r'^OUTER_(?:SET|SPRINT)\s+' + re.escape(name) + r'\s*(?:=\s*(\S+)|~([^~]*)~)', cfg, re.M)
    if not m:
        fail(f"config.tpa: no {name}"); return ""
    return (m.group(1) or m.group(2)).strip()
SAFE = cfgv("ed_vigil_safe_areas").split()
HALL = (cfgv("ed_vigil_hall_area"), cfgv("ed_vigil_hall_x"), cfgv("ed_vigil_hall_y"))
WAIT = (cfgv("ed_bg2_wait_area"), cfgv("ed_bg2_wait_x"), cfgv("ed_bg2_wait_y"))
if HALL[0].upper() != "AR0903":
    fail(f"config.tpa: ed_vigil_hall_area is {HALL[0]}, want AR0903 (the order's hall)")
for a in SAFE:
    if not re.fullmatch(r"AR\d{4}", a):
        fail(f"config.tpa: ed_vigil_safe_areas has a bad area code {a}")
# Never Brynnlaw (AR1600), Spellhold (AR1500-AR1599), the Underdark (AR2100-AR2299)
# or any interior/dungeon map (last two digits not 00, or AR0020 the City Gates).
for a in SAFE:
    n = int(a[2:])
    if a != "AR0020" and n % 100 != 0:
        fail(f"config.tpa: {a} in ed_vigil_safe_areas is not an exterior main map")
    if 1500 <= n < 1700 or 2100 <= n < 2300 or n == 2500 or n >= 2600:
        fail(f"config.tpa: {a} in ed_vigil_safe_areas is outside Chapters 2-3 and 6 wilderness/city")
DV = "ED#ELARA" if off else "ED#E2"

def blocks_of(text):
    out = []
    for m in re.finditer(r'(?ms)^IF\s*$(.*?)^END\s*$', text):
        t = re.sub(r'[ \t]*//[^\n]*', '', m.group(1))
        out.append([l.strip() for l in t.splitlines() if l.strip()])
    return out
def ors(b):
    res = []
    for i, l in enumerate(b):
        m = re.fullmatch(r"OR\((\d+)\)", l)
        if m: res.append(set(b[i + 1:i + 1 + int(m.group(1))]))
    return res

VIGIL_READY = [G("ED#E2Vigil", 1)]
CHAPTERS = {CH(2), CH(3), CH(6)}
SAFE_HER = {f'AreaCheck("{a}")' for a in SAFE}
SAFE_P1 = {f'AreaCheckObject("{a}",Player1)' for a in SAFE}
CARAVAN = {G("ED#E2Caravan", 0), G("ED#E2Caravan", 4), G("ED#E2Caravan", 8)}
CARAVAN4 = {NG("ED#E2Caravan", 4), G("ED#E2CarSpawned", 0)}  # 4 only before the warehouse is sprung
ISO = "IS#ISOL" if off else "IS#I2"   # Isolde's script name (her death variable)
# N-4: Isolde's pending flag holds a vigil talk only while she is in the party.
ISO_FREE = {G("IS#MaturePending", 0), f'!InParty("{ISO}")'}
GUARDS = [G("ED#MaturePending", 0), G("IS#RivFreeze", 0),
          NG("IS#RivTalk", 1), NG("IS#RivTalk", 2), "CombatCounter(0)", G("ED#E2KickedOut", 0)]
SEE = ["!See([ENEMY])", "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)"]
OTHER_READY = ([NG("ED#E2Friend", v) for v in range(1, 20, 2)] + [NG("ED#E2Rom", v) for v in range(1, 36, 2)]
               + [NG("ED#E2After", v) for v in (1, 3, 5)]
               + [NG(*re.findall(r'"([^"]+)","GLOBAL",(\d+)', r)[0]) for r in PLOT_READY])

def check_guards(what, b, safe, see=True, caravan=True):
    for n in GUARDS + (SEE if see else []):
        if n not in b:
            fail(f"vigil_guards: {what} lacks {n}")
    o = ors(b)
    if ISO_FREE not in o:
        fail(f"vigil_guards: {what} has no OR(2) of IS#MaturePending 0 / Isolde not in the party (N-4)")
    if b.count(G("IS#MaturePending", 0)) != 1 or any(l.startswith("GlobalGT(\"IS#MaturePending") for l in b):
        fail(f"vigil_guards: {what} reads IS#MaturePending outside that OR (N-4)")
    if CHAPTERS not in o:
        fail(f"vigil_guards: {what} has no OR(3) of exactly Chapter 2, 3 and 6")
    if safe not in o:
        fail(f"vigil_guards: {what} has no OR({len(safe)}) of exactly the ed_vigil_safe_areas")
    if caravan and (CARAVAN not in o or CARAVAN4 not in o):
        fail(f"vigil_guards: {what} does not take ED#E2Caravan 0, 8, or 4 with ED#E2CarSpawned 0")
    if not caravan and any("ED#E2Caravan" in l for l in b):
        fail(f"vigil_guards: {what} has a caravan gate (only the raise may have one)")

def one(bl, what, need):
    hits = [b for b in bl if all(n in b for n in need)]
    if len(hits) != 1:
        fail(f"{what}: found {len(hits)} blocks with {need}, want 1"); return None
    return hits[0]

RAISE = ['RealGlobalTimerExpired("ED#E2TalkTimer","GLOBAL")', "InParty(Myself)", G("ED#E2Vigil", 0), 'SetGlobal("ED#E2Vigil","GLOBAL",1)']
r19 = one(blocks, "talk 19 raise", RAISE + [G("ED#E2Quest", 2), G("ED#E2RomActive", 1)])
rfw = one(blocks, "farewell raise", RAISE + [G("ED#E2Quest", 2), NG("ED#E2RomActive", 1)])
r19f = one(blocks, "talk 19f raise", RAISE + [G("ED#E2Quest", 3)])
for what, b in (("talk 19 raise", r19), ("farewell raise", rfw), ("talk 19f raise", r19f)):
    if b is None: continue
    check_guards(what, b, SAFE_HER)
    for n in OTHER_READY:
        if n not in b:
            fail(f"{what}: does not wait for {n[1:]} (another talk ready)")
for what, b in (("talk 19 raise", r19), ("talk 19f raise", r19f)):
    if b is not None:
        if G("ED#E2Rom", 36) not in b or G("ED#E2RomActive", 1) not in b:
            fail(f"{what}: needs ED#E2Rom 36 and ED#E2RomActive 1 (talk 18 done, romance active)")
# vigil_old_save: Quest 2 alone (no hearing timer, no aftermath value) in Chapter 2, 3 or 6.
for what, b in (("talk 19 raise", r19), ("farewell raise", rfw)):
    if b is None: continue
    timers = [l for l in b if "Timer" in l and l != 'RealGlobalTimerExpired("ED#E2TalkTimer","GLOBAL")']
    if timers or any(l.startswith(("Global(\"ED#E2After\"", "GlobalGT(\"ED#E2After\"")) for l in b):
        fail(f"vigil_old_save: {what} needs a hearing timer or aftermath value: {timers}")
    if any("Chapter" in l and l not in CHAPTERS for l in b):
        fail(f"vigil_old_save: {what} has a chapter condition besides Chapter 2, 3, 6")
# Block order: aftermath raise > the vigil raises > the caravan opener/lead raise.
def idx(pred):
    return [i for i, b in enumerate(blocks) if pred(b)]
aft = idx(lambda b: 'IncrementGlobal("ED#E2After","GLOBAL",1)' in b)
car = idx(lambda b: 'IncrementGlobal("ED#E2Caravan","GLOBAL",1)' in b and G("ED#E2Caravan", 0) in b)
vr = [blocks.index(b) for b in (r19, rfw, r19f) if b is not None]
if not aft or not car or not vr or not (max(aft) < min(vr) and max(vr) < min(car)):
    fail(f"block order: want aftermath {aft} < vigil raises {vr} < caravan opener {car}")
for i, b in enumerate(blocks):
    if 'IncrementGlobal("ED#E2Caravan","GLOBAL",1)' in b:
        for v in (1, 2, 3):
            if NG("ED#E2Vigil", v) not in b:
                fail(f"a caravan raise block (#{i}) does not wait for ED#E2Vigil {v}")
# Every other raise block waits while a vigil talk is ready.
for i, b in enumerate(blocks):
    if 'RealGlobalTimerExpired("ED#E2TalkTimer","GLOBAL")' in b and any(a.startswith("IncrementGlobal(") or a == 'SetGlobal("ED#E2RomFear","GLOBAL",3)' for a in b):
        if NG("ED#E2Vigil", 1) not in b:
            fail(f"a raise block (#{i}, {[a for a in b if a.startswith(('Increment', 'SetGlobal'))]}) does not wait for ED#E2Vigil 1")
st = one(blocks, "vigil talk start", [G("ED#E2Vigil", 1), "InParty(Myself)", "StartDialogNoSet(Player1)"])
# N-1: no caravan gate at the start (checked at the raise; the warehouse close
# can move the caravan on while the talk is ready, and a caravan gate here
# would then hold Vigil 1, and with it every other talk, for good).
if st: check_guards("vigil talk start", st, SAFE_HER, caravan=False)
# A ready talk is dropped once Athkatla closes, and 19f once the romance ended.
one(blocks, "vigil drop (Chapter 4-5, 7+)", [G("ED#E2Vigil", 1), NG("Chapter", ch(2)), NG("Chapter", ch(3)), NG("Chapter", ch(6)), 'SetGlobal("ED#E2Vigil","GLOBAL",0)'])
one(blocks, "vigil drop (19f without romance)", [G("ED#E2Vigil", 1), G("ED#E2Quest", 3), NG("ED#E2RomActive", 1), 'SetGlobal("ED#E2Vigil","GLOBAL",0)'])
# A departure talk cut short leaves her in the party with Vigil 2: she leaves anyway.
lv = one(blocks, "vigil leave (safety)", ["InParty(Myself)", G("ED#E2Vigil", 2), "LeaveParty()"])
MOVE_HALL = f'MoveGlobal("{HALL[0]}",Myself,[{HALL[1]}.{HALL[2]}])'
if lv and MOVE_HALL not in lv:
    fail(f"vigil_leave: the safety block does not {MOVE_HALL}")
# The return talk is started by her own script once the world script has moved her.
rs = one(blocks, "return start", [G("ED#E2Vigil", 3), "!InParty(Myself)", "StartDialogNoSet(Player1)"])
if rs:
    check_guards("return start", rs, SAFE_HER, see=False, caravan=False)
    for n in ["!See([ENEMY])", "IsValidForPartyDialogue(Player1)"]:
        if n not in rs: fail(f"vigil_guards: return start lacks {n}")

# --- the world script (vigil.baf on top of BALDUR.BCS) ---
W = blocks_of(read("BALDUR.baf"))
MOVE_P1 = f'MoveGlobalObject("{DV}",Player1)'
ret = one(W, "vigil_return", [G("ED#E2Vigil", 2), MOVE_P1, 'SetGlobal("ED#E2Vigil","GLOBAL",3)'])
cat = one(W, "vigil_return (catch-up)", [G("ED#E2Vigil", 3), MOVE_P1])
for what, b in (("vigil_return", ret), ("vigil_return (catch-up)", cat)):
    if b is None: continue
    check_guards(what, b, SAFE_P1, see=False, caravan=False)
    for n in ['GlobalTimerExpired("ED#E2VigilTimer","GLOBAL")', f'!Dead("{DV}")', f'!InParty("{DV}")', "IsValidForPartyDialogue(Player1)"]:
        if n not in b: fail(f"{what}: lacks {n}")
    # I-4: the talk starts in the same block as the move, so she never stands
    # beside the party as a creature outside it.
    mv = [i for i, l in enumerate(b) if l == MOVE_P1]
    st_ = [i for i, l in enumerate(b) if re.fullmatch(r'ActionOverride\("%s",StartDialog(?:ue)?NoSet\(Player1\)\)' % re.escape(DV), l)]
    if not mv or not st_ or st_[0] < mv[0]:
        fail(f"{what}: does not start the return talk (ActionOverride) right after the move")
# vigil_chapter4_exit: every world-script block that moves her has the chapter OR.
for i, b in enumerate(W):
    if any("ED#E2Vigil" in l for l in b) and any(l.startswith("MoveGlobal") for l in b) and CHAPTERS not in ors(b):
        fail(f"vigil_chapter4_exit: world script block #{i} moves her outside Chapter 2, 3, 6")
for i, b in enumerate(blocks):
    if any(l in (G("ED#E2Vigil", 2), G("ED#E2Vigil", 3)) for l in b) and "StartDialogNoSet(Player1)" in b and CHAPTERS not in ors(b):
        fail(f"vigil_chapter4_exit: ED#E2 block #{i} starts the return outside Chapter 2, 3, 6")
T = blocks_of(read("ED#E225.baf"))
tc = one(T, "vigil_chapter4_exit (ToB cleanup)", ['SetGlobal("ED#E2Vigil","GLOBAL",4)', 'SetGlobal("ED#E2Knight","GLOBAL",1)'])
if tc and {G("ED#E2Vigil", 2), G("ED#E2Vigil", 3)} not in ors(tc):
    fail("vigil_chapter4_exit: the ToB cleanup does not take ED#E2Vigil 2 and 3")
one(T, "ToB drop of a ready vigil talk", [G("ED#E2Vigil", 1), 'SetGlobal("ED#E2Vigil","GLOBAL",0)'])

# --- Task 3: the vigil and the plot talks together ---
# A plot raise block is one that raises a plot thread; the plot start starts
# talk 20-24; the drop and skip blocks only settle a thread.
def plot_act(b): return any(re.match(r'(IncrementGlobal|SetGlobal)\("ED#E2Rom(Soul|Fear|Eve)"', a) for a in b)
praise = [i for i, b in enumerate(blocks) if plot_act(b) and 'RealGlobalTimerExpired("ED#E2TalkTimer","GLOBAL")' in b]
pstart = [i for i, b in enumerate(blocks) if "StartDialogNoSet(Player1)" in b and G("ED#E2RomEve", 1) in b and G("ED#E2RomSoul", 1) in b]
psettle = [i for i, b in enumerate(blocks) if plot_act(b) and i not in praise]
if len(praise) != 5: fail(f"plot blocks: found {len(praise)} plot raise blocks, want 5")
if len(pstart) != 1: fail(f"plot blocks: found {len(pstart)} plot start blocks, want 1")
if len(psettle) != 2: fail(f"plot blocks: found {len(psettle)} plot skip/drop blocks, want 2")
# vigil_before_plot: in Chapters 2-3 and 6 talk 19 is raised, and started, before
# any plot talk; it needs no plot state (a ready plot talk only makes it wait),
# and no plot raise can pass while it is ready (every one waits for Vigil 1).
vstart = [i for i, b in enumerate(blocks) if b is st]
if not vr or not praise or not (max(vr) < min(praise + psettle)):
    fail(f"vigil_before_plot: the vigil raises {vr} must come before the plot blocks {sorted(praise + psettle)}")
if not vstart or not pstart or not (vstart[0] < pstart[0]):
    fail(f"vigil_before_plot: the vigil start {vstart} must come before the plot start {pstart}")
for what, b in (("talk 19 raise", r19), ("farewell raise", rfw), ("talk 19f raise", r19f)):
    if b is None: continue
    for l in b:
        if any(g in l for g in PLOTG) and not l.startswith("!Global("):
            fail(f"vigil_before_plot: {what} needs plot state {l}; a plot talk may only make it wait")
for i in praise:
    if NG("ED#E2Vigil", 1) not in blocks[i]:
        fail(f"vigil_before_plot: plot raise block #{i} does not wait for ED#E2Vigil 1")
# plot_needs_party: every plot block needs her InParty. The one state in which
# she is in the party and about to leave (Vigil 2) is settled by the leave
# block, which sits before all plot blocks and does not Continue().
for i in praise + pstart + psettle:
    if "InParty(Myself)" not in blocks[i]:
        fail(f"plot_needs_party: plot block #{i} lacks InParty(Myself)")
    if any(l.startswith("!InParty") for l in blocks[i]):
        fail(f"plot_needs_party: plot block #{i} has a negated InParty")
if lv is not None:
    li = blocks.index(lv)
    if "Continue()" in lv:
        fail("plot_needs_party: the vigil leave block continues, so a plot raise could still run at ED#E2Vigil 2")
    if praise and li > min(praise + pstart + psettle):
        fail(f"plot_needs_party: the vigil leave block #{li} comes after a plot block")
# rivalry_wait: the plot raises and start (and the vigil, in check_guards) wait
# while the rivalry freezes Elara's talks.
for i in praise + pstart:
    if G("IS#RivFreeze", 0) not in blocks[i]:
        fail(f"rivalry_wait: plot block #{i} {[a for a in blocks[i] if a.startswith(('Increment', 'SetGlobal', 'StartDialog'))]} lacks IS#RivFreeze 0")
# no_romance_vigil: without an active romance the won branch is the farewell
# and no plot talk is raised or started.
for i in praise + pstart:
    if G("ED#E2RomActive", 1) not in blocks[i]:
        fail(f"no_romance_vigil: plot block #{i} lacks ED#E2RomActive 1")
if rfw is not None and (NG("ED#E2RomActive", 1) not in rfw or G("ED#E2Rom", 36) in rfw):
    fail("no_romance_vigil: the farewell raise needs !ED#E2RomActive 1 and no talk-18 gate")
if r19 is not None and r19 is rfw:
    fail("no_romance_vigil: talk 19 and the farewell share a raise block")

# --- dialogues ---
def dstates(text):
    text = re.sub(r'(WEIGHT #-?\d+) /\*.*?\*/\s*', r'\1 ', text, flags=re.S)
    res = {}
    for m in re.finditer(r'(?ms)^IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN (\d+)\b(.*?)^END\b', text):
        trans = []
        for t in re.finditer(r'(?s)^\s*IF ~([^~]*)~ THEN (REPLY #\d+ /\*.*?\*/ )?(?:DO ~([^~]*)~ )?(GOTO (\d+)|EXIT|EXTERN ~[^~]*~ \d+)', m.group(3), re.M):
            trans.append({"trig": t.group(1), "reply": bool(t.group(2)), "do": t.group(3) or "", "goto": t.group(5), "text": t.group(0)})
        res[m.group(2)] = {"trig": m.group(1), "body": m.group(3), "trans": trans}
    return res
def reach(S, start):
    seen, todo = [], [start]
    while todo:
        s = todo.pop()
        if s in seen or s not in S: continue
        seen.append(s)
        todo += [t["goto"] for t in S[s]["trans"] if t["goto"]]
    return seen
def opening(S, what, need, notneed=()):
    hits = [k for k, s in S.items() if all(has(s["trig"], n) for n in need) and not any(has(s["trig"], n) for n in notneed)]
    if len(hits) != 1:
        fail(f"{what}: found {len(hits)} opening states, want 1"); return None
    return hits[0]

JS = dstates(J)
TWO = ('SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS)', 'SetGlobalTimer("ED#E2VigilTimer","GLOBAL",14400)')
PRE = 'Dead("hprelate")'
for what, need, notneed in (("ed_vigil_19", [G("ED#E2Vigil", 1), G("ED#E2Quest", 2), G("ED#E2RomActive", 1), "!" + PRE], []),
                            ("ed_vigil_19 (Prelate dead)", [G("ED#E2Vigil", 1), G("ED#E2Quest", 2), G("ED#E2RomActive", 1), PRE], []),
                            ("ed_vigil_farewell", [G("ED#E2Vigil", 1), G("ED#E2Quest", 2), NG("ED#E2RomActive", 1), "!" + PRE], []),
                            ("ed_vigil_farewell (Prelate dead)", [G("ED#E2Vigil", 1), G("ED#E2Quest", 2), NG("ED#E2RomActive", 1), PRE], [])):
    k = opening(JS, what, need, notneed)
    if k is None: continue
    reps = [t for t in JS[k]["trans"] if t["reply"]]
    if len(reps) < 2: fail(f"vigil_leave: {what} has {len(reps)} replies")
    for i, t in enumerate(reps):
        if 'SetGlobal("ED#E2Vigil","GLOBAL",2)' not in t["do"] or not any(x in t["do"] for x in TWO):
            fail(f"vigil_leave: {what} reply {i + 1} does not set ED#E2Vigil 2 and the two-day ED#E2VigilTimer")
    exits = [t for s in reach(JS, k) for t in JS[s]["trans"] if not t["goto"]]
    for t in exits:
        if "SetLeavePartyDialogueFile()" not in t["do"] and "SetLeavePartyDialogFile()" not in t["do"]:
            fail(f"vigil_leave: an exit of {what} does not SetLeavePartyDialogueFile()")
        for n in ('ChangeAIScript("",DEFAULT)', "LeaveParty()", MOVE_HALL):
            if n not in t["do"]:
                fail(f"vigil_leave: an exit of {what} does not {n}")
    if what.startswith("ed_vigil_19"):
        if not any(has(t["trig"], CH(6)) for s in reach(JS, k) for t in JS[s]["trans"]):
            fail("ed_vigil_19: no branch for Chapter 6 (the bad-timing line)")
# no_romance_vigil: the farewell touches no romance or plot state.
kfw = opening(JS, "ed_vigil_farewell (no romance)", [G("ED#E2Vigil", 1), G("ED#E2Quest", 2), NG("ED#E2RomActive", 1), "!" + PRE])
if kfw:
    for x in reach(JS, kfw):
        txt = JS[x]["body"]
        if any(g in txt for g in PLOTG) or 'ED#E2Rom"' in txt or "ED#E2RomActive" in txt.replace(NG("ED#E2RomActive", 1), ""):
            fail(f"no_romance_vigil: farewell state {x} reads or writes a romance or plot global")
k = opening(JS, "ed_vigil_19f", [G("ED#E2Vigil", 1), G("ED#E2Quest", 3)])
if k:
    reps = [t for t in JS[k]["trans"] if t["reply"]]
    if len(reps) < 2: fail(f"vigil_lost_branch: ed_vigil_19f has {len(reps)} replies")
    for i, t in enumerate(reps):
        if 'SetGlobal("ED#E2Vigil","GLOBAL",9)' not in t["do"] or TIMER not in t["do"]:
            fail(f"vigil_lost_branch: 19f reply {i + 1} does not set ED#E2Vigil 9 and restart ED#E2TalkTimer")
    for s in reach(JS, k):
        if "LeaveParty" in JS[s]["body"] or "MoveGlobal" in JS[s]["body"]:
            fail("vigil_lost_branch: 19f makes her leave")
if off:
    for k, s in JS.items():
        if "ED#E2Vigil" in s["trig"] and 'GlobalLT("Chapter","GLOBAL",20)' not in s["trig"]:
            fail("ED#E2J (EET): a vigil state lacks the SoA-only chapter gate")

PS = dstates(read("ED#E2P.d"))
EXP = 'GlobalTimerExpired("ED#E2VigilTimer","GLOBAL")'
busy = opening(PS, "ed_vigil_busy", [G("ED#E2Vigil", 2), "!" + EXP])
if busy and any("JoinParty" in t["do"] or t["goto"] for t in PS[busy]["trans"]):
    fail("ed_vigil_busy: the busy line offers more than an exit")
for k, s in PS.items():
    if k != busy and has(s["trig"], G("ED#E2KickedOut", 0)) and not (NG("ED#E2Vigil", 2) in s["trig"] and NG("ED#E2Vigil", 3) in s["trig"]):
        fail(f"ED#E2P: the dismissal state {k} can open during the vigil")
    if has(s["trig"], G("ED#E2KickedOut", 1)) and not (NG("ED#E2Vigil", 2) in s["trig"] and NG("ED#E2Vigil", 3) in s["trig"]):
        fail(f"ED#E2P: the rejoin state {k} can open during the vigil")
kiss = opening(PS, "ed_vigil_return (kiss)", [G("ED#E2Vigil", 3), G("ED#E2RomActive", 1)])
hello = opening(PS, "ed_vigil_return (hello)", [G("ED#E2Vigil", 3), NG("ED#E2RomActive", 1)])
# I-3/N-2: in the hall once the two days are over (Vigil 2, timer out) the
# return opens too, with its own opening (she rises, she does not run up).
kissh = opening(PS, "ed_vigil_return (kiss, hall)", [G("ED#E2Vigil", 2), EXP, G("ED#E2RomActive", 1)])
helloh = opening(PS, "ed_vigil_return (hello, hall)", [G("ED#E2Vigil", 2), EXP, NG("ED#E2RomActive", 1)])
for k in (kiss, kissh):
    if k and not re.search(r"(?i)kiss", PS[k]["body"].split("IF ~")[0]):
        fail(f"ed_vigil_return: the romance opening {k} is not a kiss")
for k in (kissh, helloh):
    if k and re.search(r"(?i)\brun\b|a run|dead run", PS[k]["body"].split("IF ~")[0]):
        fail(f"ed_vigil_return: the hall opening {k} has her running up")
for what, k in (("kiss", kiss), ("hello", hello), ("kiss, hall", kissh), ("hello, hall", helloh)):
    if not k: continue
    # N-2: the pickup can come days after the dubbing
    for x in reach(PS, k):
        if re.search(r"(?i)at dawn|all morning|this morning", PS[x]["body"].split("IF ~")[0]):
            fail(f"ed_vigil_return ({what}): state {x} dates the dubbing (at dawn / this morning)")
    if "Ser Elara" not in PS[k]["body"].split("IF ~")[0]:
        fail(f"ed_vigil_return ({what}): the opening does not name Ser Elara")
    ends = [t for s in reach(PS, k) for t in PS[s]["trans"] if not t["goto"]]
    joins = [t for t in ends if "JoinParty()" in t["do"]]
    waits = [t for t in ends if f'MoveGlobal("{WAIT[0]}",Myself,[{WAIT[1]}.{WAIT[2]}])' in t["do"]]
    if not joins or not waits:
        fail(f"vigil_full_party ({what}): wants a join end and a wait-spot end, got {len(joins)} and {len(waits)}")
    for t in ends:
        if 'SetGlobal("ED#E2Vigil","GLOBAL",4)' not in t["do"] or 'SetGlobal("ED#E2Knight","GLOBAL",1)' not in t["do"]:
            fail(f"vigil_full_party ({what}): an end does not set ED#E2Vigil 4 and ED#E2Knight 1")
    for t in joins:
        if not has(t["trig"], "NumInPartyLT(6)"):
            fail(f"vigil_full_party ({what}): JoinParty() without NumInPartyLT(6)")
    for t in waits:
        if 'SetGlobal("ED#E2KickedOut","GLOBAL",1)' not in t["do"]:
            fail(f"vigil_full_party ({what}): the wait end does not set ED#E2KickedOut 1 (the post dialogue's rejoin)")
    # a full party always has a way out: some reply on the path is open without a free slot
    if not any(t["reply"] and not has(t["trig"], "NumInPartyLT(6)") for s in reach(PS, k) for t in PS[s]["trans"]
               if t["goto"] and any(f'MoveGlobal("{WAIT[0]}"' in u["do"] for u in PS.get(t["goto"], {"trans": []})["trans"])):
        fail(f"vigil_full_party ({what}): no reply leads to the wait spot with a full party")
# I-2: every vigil line that names the Prelate is gated on Dead("hprelate")
# either way, and an alive-Prelate line has a dead-Prelate twin. Talk 19's
# vampire line needs Bodhi alive (Dead("c6bodhi")).
def vigil_set(S, roots):
    out = set()
    for r in roots: out |= set(reach(S, r))
    return out
for S, roots in ((JS, [k for k, x in JS.items() if "ED#E2Vigil" in x["trig"]]), (PS, [k for k, x in PS.items() if "ED#E2Vigil" in x["trig"]])):
    vs = vigil_set(S, roots)
    def say(k): return S[k]["body"].split("IF ~")[0]
    for k in vs:
        if "Prelate" in say(k):
            if k in roots:
                tr = S[k]["trig"]
                if not ("!" + PRE in tr or has(tr, PRE)):
                    fail(f"vigil Prelate: opening state {k} names him without a Dead(\"hprelate\") gate")
                elif "!" + PRE in tr:
                    twin = tr.replace("!" + PRE, PRE)
                    if not any(x["trig"].split() == twin.split() for x in S.values()):
                        fail(f"vigil Prelate: opening state {k} has no dead-Prelate twin")
            for j in vs:
                for t in S[j]["trans"]:
                    if t["goto"] == k:
                        if not ("!" + PRE in t["trig"] or has(t["trig"], PRE)):
                            fail(f"vigil Prelate: state {j} goes to {k} (names him) without a Dead(\"hprelate\") gate")
                        elif "!" + PRE in t["trig"] and not any(has(u["trig"], PRE) for u in S[j]["trans"]):
                            fail(f"vigil Prelate: state {j} has no dead-Prelate branch beside the one to {k}")
        if re.search(r"(?i)vampire", say(k)):
            for j in vs:
                for t in S[j]["trans"]:
                    if t["goto"] == k and '!Dead("c6bodhi")' not in t["trig"]:
                        fail(f"vigil Bodhi: state {j} goes to the vampire line {k} without !Dead(\"c6bodhi\")")
rj = [k for k, s in PS.items() if has(s["trig"], G("ED#E2KickedOut", 1)) and any("JoinParty()" in t["do"] for t in s["trans"])]
if len(rj) != 1:
    fail(f"vigil_full_party: ED#E2P has {len(rj)} rejoin states for ED#E2KickedOut 1, want 1")


# =============================================================================
# Task 4: after the vigil she is Ser Elara. A line that calls her a squire, or
# that treats the knighthood as still to come, must not be reachable for
# ED#E2Knight 1 with ED#E2Quest 2; the old saves (ED#E2Knight 0) keep every
# line. The dialogue graph is walked over the decompiled files in DIR: GOTO
# and EXTERN edges, a transition or an opening state is taken when its
# trigger cannot be false for the given values of the four globals below
# (every other condition counts as possibly true).
#   tob_knight_variants: ToB (ED#E25J, or ED#E2J on EET after EET_end).
#   knight_squire_audit: the SoA lines of the audit (task-4-report.md).
# =============================================================================
VARS = ("ED#E2Quest", "ED#E2Knight", "ED#E2Redeemed", "ED#E2Absentia")
def realistic():
    for q in range(4):
        for k in (0, 1):
            for r in (0, 1):
                for a in (0, 1):
                    if k and q != 2: continue
                    if r and q != 3: continue
                    if a and q >= 2: continue   # Knight 1 never coexists with Absentia (the vigil needs Quest 2 before ToB)
                    yield {"ED#E2Quest": q, "ED#E2Knight": k, "ED#E2Redeemed": r, "ED#E2Absentia": a}
def atom_ev(atom, A):
    m = re.fullmatch(r'(!?)(Global|GlobalGT|GlobalLT)\("([^"]+)","GLOBAL",(-?\d+)\)', atom)
    if not m or m.group(3) not in A: return True
    neg, fn, name, v = m.group(1), m.group(2), m.group(3), int(m.group(4))
    cur = A[name]
    r = cur == v if fn == "Global" else cur > v if fn == "GlobalGT" else cur < v
    return (not r) if neg else r
def ev(trig, A):
    lines = [l.strip() for l in trig.splitlines() if l.strip()]
    i = 0
    while i < len(lines):
        m = re.fullmatch(r"OR\((\d+)\)", lines[i])
        if m:
            n = int(m.group(1))
            if not any(atom_ev(x, A) for x in lines[i + 1:i + 1 + n]): return False
            i += 1 + n
        else:
            if not atom_ev(lines[i], A): return False
            i += 1
    return True
def rest_atoms(trig):
    """The atoms of TRIG that are not about the four globals, as a sorted tuple."""
    out = []
    for l in trig.splitlines():
        l = l.strip()
        if l and not re.fullmatch(r"OR\(\d+\)", l) and not any(f'"{v}"' in l for v in VARS):
            out.append(l)
    return tuple(sorted(out))
def mentions_knight(trig): return "ED#E2Knight" in trig
def rd(name):
    p = os.path.join(d, name)
    return open(p, encoding="latin-1").read() if os.path.exists(p) else None
def dgraph(names):
    G = {}
    for nm in names:
        t = rd(nm + ".d")
        if t is None: continue
        t = re.sub(r'(WEIGHT #-?\d+) /\*.*?\*/\s*', r'\1 ', t, flags=re.S)
        for m in re.finditer(r'(?ms)^IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN (\d+)\b(.*?)^END\b', t):
            body = m.group(3)
            say = " ".join(x for x in re.findall(r'(?s)(?:SAY|=) #\d+ /\* ~(.*?)~ \*/', body.split("  IF ~")[0]))
            trans = []
            for tm in re.finditer(r'(?s)^\s*IF ~([^~]*)~ THEN (REPLY #\d+ /\*.*?\*/ )?(?:DO ~[^~]*~ )?(GOTO (\d+)|EXIT|EXTERN ~([^~]*)~ (\d+))', body, re.M):
                if tm.group(4): dest = (nm, int(tm.group(4)))
                elif tm.group(5): dest = (tm.group(5), int(tm.group(6)))
                else: dest = None
                trans.append({"trig": tm.group(1), "reply": bool(tm.group(2)), "dest": dest, "rtext": (re.search(r"~(.*?)~", tm.group(2), re.S).group(1) if tm.group(2) else "")})
            G[(nm, int(m.group(2)))] = {"trig": m.group(1), "say": say, "trans": trans}
    return G
# Entry points that are not a state with a trigger: the Prelate's knighting of
# Anomen (state 4 of HPRELATE, where interjection I_C_T ED#E2I7 hangs).
EXTRA_ROOTS = {("HPRELATE", 4)}
def reach_all(G, A):
    seen = set()
    todo = [k for k, s in G.items() if (s["trig"].strip() and ev(s["trig"], A)) or k in EXTRA_ROOTS]
    while todo:
        k = todo.pop()
        if k in seen or k not in G: continue
        seen.add(k)
        for t in G[k]["trans"]:
            if t["dest"] and ev(t["trig"], A): todo.append(t["dest"])
    return seen
def tra_text(n):
    for f in os.listdir(os.path.join(repo, "ED_Elara", "tra", "english")):
        if not f.endswith(".tra"): continue
        m = re.search(r'(?m)^@' + str(n) + r'\s*=\s*~(.*?)~', open(os.path.join(repo, "ED_Elara", "tra", "english", f), encoding="latin-1").read(), re.S)
        if m: return m.group(1)
    return None
def flagged(G, nums, A, what, want_reach):
    seen = reach_all(G, A)
    for n in nums:
        tx = tra_text(n)
        if tx is None: fail(f"{what}: @{n} is not in any tra"); continue
        key = tx.strip()
        hit = [k for k, s in G.items() if key in s["say"]]
        # a player reply: the line is on a transition, shown when its state is reached
        for k, s in G.items():
            for t in s["trans"]:
                if t["reply"] and key in t["rtext"]:
                    hit.append(k)
                    if k in seen and ev(t["trig"], A): seen.add(("reply", n))
        if not hit: fail(f"{what}: no state says @{n}"); continue
        r = [k for k in hit if k in seen] if not any(isinstance(h, str) for h in hit) else []
        if ("reply", n) in seen: r = [("reply", n)]
        elif any(key in t["rtext"] for s in G.values() for t in s["trans"] if t["reply"]): r = []
        if want_reach and not r: fail(f"{what}: old saves lose @{n}")
        if not want_reach and r: fail(f"{what}: @{n} is reachable ({r[0]})")
def exclusive_groups(G, what):
    for k, s in G.items():
        # CHAIN lines (the companion banter files) are ordered by WeiDU, not
        # by sibling triggers; they are covered by the walk and the openers.
        if k[0] not in ("ED#E2J", "ED#E25J"): continue
        groups = {}
        for t in s["trans"]:
            # an unconditional line is a CHAIN's default, not a sibling choice
            if not t["trig"].strip(): continue
            groups.setdefault((rest_atoms(t["trig"]), t["dest"] if t["reply"] else None, t["reply"]), []).append(t)
        for key, ts in groups.items():
            if len(ts) < 2 or not any(mentions_knight(t["trig"]) for t in ts): continue
            for A in realistic():
                if sum(ev(t["trig"], A) for t in ts) > 1:
                    fail(f"{what}: state {k} has transitions that are not exclusive at {A}"); break
    opens = {}
    for k, s in G.items():
        if s["trig"].strip():
            opens.setdefault((k[0], rest_atoms(s["trig"])), []).append(k)
    for key, ks in opens.items():
        if len(ks) < 2 or not any(mentions_knight(G[k]["trig"]) for k in ks): continue
        for A in realistic():
            if sum(ev(G[k]["trig"], A) for k in ks) > 1:
                fail(f"{what}: opening states {ks} are not exclusive at {A}"); break

KFILES = ["ED#E2J", "ED#E25J", "ED#E2B", "BKELDOR", "BANOMEN", "BMINSC", "BVICONI", "HPRELATE"]
KG = dgraph(KFILES)
A_KNIGHT = {"ED#E2Quest": 2, "ED#E2Knight": 1, "ED#E2Redeemed": 0, "ED#E2Absentia": 0}
A_OLD = {"ED#E2Quest": 2, "ED#E2Knight": 0, "ED#E2Redeemed": 0, "ED#E2Absentia": 0}
A_FALL = {"ED#E2Quest": 3, "ED#E2Knight": 0, "ED#E2Redeemed": 0, "ED#E2Absentia": 0}
A_BACK = {"ED#E2Quest": 3, "ED#E2Knight": 0, "ED#E2Redeemed": 1, "ED#E2Absentia": 0}

# tob_knight_variants. On EET after EET_end the ToB states are in ED#E2J.
TOB = {k: v for k, v in KG.items() if k[0] in ("ED#E25J", "ED#E2J") and ("ED#E2Verdict" in v["trig"] or "ED#E2Tob" in v["trig"] or v["trig"].strip() == "")}
if not any("ED#E2Verdict" in s["trig"] for s in KG.values()):
    fail("tob_knight_variants: no ToB talk file (ED#E25J.d) among the decompiled files")
else:
    # Texts that name her a squire, or the knighthood still to come, in ToB.
    flagged(KG, (4103, 4104, 4113, 4162, 4210), A_KNIGHT, "tob_knight_variants", False)
    flagged(KG, (4103, 4104, 4113, 4162, 4210), A_OLD, "tob_knight_variants (old saves, ED#E2Knight 0)", True)
    # The lance: one reachable state for the won hearing after the vigil.
    seen = reach_all(KG, A_KNIGHT)
    if not any(re.search(r"(?i)\blance of knights\b", KG[k]["say"]) for k in seen):
        fail("tob_knight_variants: the verdict letter for ED#E2Knight 1 gives no command (a lance of knights)")
    if any(re.search(r"(?i)\blance of knights\b", KG[k]["say"]) for k in reach_all(KG, A_OLD)):
        fail("tob_knight_variants: the lance is offered to old saves (ED#E2Knight 0)")
    # The fallen branch and the redeemed one keep their letter.
    flagged(KG, (4107, 4108, 4111), A_FALL, "tob_knight_variants (fallen)", True)
    # No state of the ToB file reachable after the vigil names her a squire.
    for k in reach_all(KG, A_KNIGHT):
        if k[0] == "ED#E25J" and re.search(r"(?i)\bsquires?\b", KG[k]["say"]):
            fail(f"tob_knight_variants: state {k} says squire after the vigil")
exclusive_groups(KG, "tob_knight_variants")

# knight_squire_audit (SoA): the lines that call her a squire and can play
# after the vigil. Everything else with the word is either before the vigil
# (see task-4-report.md) or names someone else (Squire Melvin, Boo).
SOA_FLAGGED = (1532, 1538, 3061, 6419, 2500, 2504, 2525, 2540, 2543, 2581, 2640, 2641, 2644, 2646, 2665)
if off == 0 or rd("ED#E2B.d") is not None:
    flagged(KG, SOA_FLAGGED, A_KNIGHT, "knight_squire_audit", False)
    flagged(KG, SOA_FLAGGED, A_OLD, "knight_squire_audit (old saves, ED#E2Knight 0)", True)
exclusive_groups(KG, "knight_squire_audit")

for b in bad:
    print("check:", b)
sys.exit(1 if bad else 0)
