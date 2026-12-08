# Checks of the wave 3 plot talks (romance talks 20-24, bg2/dlg/romance2.d and
# the PLOT TALKS blocks of ED#E2.baf), run by bg2-checks.sh and eet-checks.sh
# on the decompiled files in DIR (ED#E2.baf and ED#E2J.d):
#
#   python3 -I wave3-gate.py DIR [CHAPTER_OFFSET]
#
# CHAPTER_OFFSET is 0 on BG2:EE and 12 on EET (%ed_ch_n% = n + offset).
# Prints "check: <reason>" lines and exits 1 on failure.
#  - plot_gates: the raise blocks of talks 20-24 and the skip block of talk 21.
#  - plot_done_on_reply: every reply of each opening state makes its thread
#    "heard" and restarts ED#E2TalkTimer.
#  - plot_exclusive: arc-gate.sh's arc_exclusive_fallbacks on the dialogue.
#  - plot_mature_free: no plot block or state reads or writes ED#Mature.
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
for i, b in enumerate(blocks):
    if any(g in l for l in b for g in PLOTG) and any("ED#Mature" in l for l in b):
        fail(f"plot_mature_free: block #{i} of ED#E2.baf reads or writes ED#Mature")
for trig, body in states:
    if any(g in trig + body for g in PLOTG) and "ED#Mature" in trig + body:
        fail("plot_mature_free: a plot state reads or writes ED#Mature")

os.unlink(JCLEAN.name)
for b in bad:
    print("check:", b)
sys.exit(1 if bad else 0)
