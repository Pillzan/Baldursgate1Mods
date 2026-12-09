#!/usr/bin/env python3
"""Checks of Elara's eight new BG1 talks with the player (counter ED#ElaraTalkB).

Usage: python3 -I tools/tests/group-gate.py DIR [JOIN]

DIR holds the decompiled files of an installed game (WeiDU decompiles, see
bg1-checks.sh and eet-checks.sh): ED#ELARA.baf and her join file JOIN.d
(default ED#ELARJ; ED#E2J on EET after EET_end). Prints "check: <reason>" lines
and exits 1 on a failure.

  talkb_states      one start state per B talk (ED#ElaraTalkB 1, 3 ... 15) with
                    both BG1 gates; every opening reply adds 1 to ED#ElaraTalkB and
                    restarts ED#ElaraTalkTimer; nothing reachable from them
                    writes ED#ElaraTalk, ED#ElaraFlirt or ED#ElaraFlirtEnd
  talkb_gates       B4-B6 need CHAPTER above 2, B7-B8 above 4, in every block that
                    raises, skips or starts them; every such block carries both
                    BG1 gates
  talkb_interleave  every raise and skip block needs the old counter even and
                    one of: 16; CHAPTER below 3 with 6; CHAPTER below 5 with 12
                    (the values the old raise blocks cannot move on from), every
                    value of ED#ElaraTalkB has a block for each variant that can
                    happen, and all of them come after every old raise block
  talkb_skip        B2 needs IS#Joined 1 and B4 needs EM#TalkTimerStarted 1 to be raised; when the
                    partner is unmet the turn is skipped (counter +2, no dialogue)
  talkb_text        the talk text is in bg1_group.tra at @9000 + 20*(n-1), and
                    inside @9000-@9199

Her nine talks C (counter ED#ElaraTalkC, bg1/dlg/talks_c.d):

  talkc_states      one start state per C talk (ED#ElaraTalkC 1, 3 ... 17) with
                    both BG1 gates and three replies, each adding 1 to ED#ElaraTalkC
                    and restarting ED#ElaraTalkTimer; nothing reachable from them
                    writes ED#ElaraTalk, ED#ElaraTalkB, ED#ElaraFlirt or ED#ElaraFlirtEnd
  talkc_raise       every raise block carries both BG1 gates, the expired timer and
                    both older counters at the same stuck value: 16, or 6 with
                    CHAPTER below 3, or 12 with CHAPTER 3-4; C talks 3-4 need CHAPTER
                    above 2, 5-6 above 4, 7-8 above 5 (old and B counters 16), C9 CHAPTER 7 with
                    ED#ElaraTalk9 2; every start state has its chapter gate; every value of ED#ElaraTalkC has a block
                    for each variant that can happen; all come after every B
                    raise and skip block; one start block with the safe-talk waits
  talkc_flirt       every F raise block needs every odd ED#ElaraTalkC negated
  talkc_text        the text is in bg1_talks_c.tra at @9400 + 20*(n-1), inside
                    @9400-@9579, and overlaps no other tra file

Her four place dialogues (globals ED#WD<Name>, bg1/dlg/places.d):

  places_states     one start state per place (ED#WDCatacomb, Undercity, Ulgoth, Isle at
                    1) with both BG1 gates, three replies each setting the global to 2
                    and restarting ED#WDTimer, nothing reachable writes an old talk
                    or flirt global; Catacomb needs CHAPTER 6, Undercity CHAPTER 7
  places_blocks     one raise block (global 0 to 1, timer expired, the area, the chapter
                    gate) and one start block (global 1, the area, StartDialogueNoSet)
                    per place, each carrying every odd value of ED#ElaraTalk, ...B, ...C
                    and ED#ElaraFlirtTalk negated, the BG1 gates and the safe-talk
                    waits; areas BG2619, BG0123, BG1000, BG2000 (BG on EET)
  places_text       the text is in bg1_places.tra at @9600 + 20*(n-1), inside @9600-@9679

Her four flirt conversations (counter ED#ElaraFlirtTalk, bg1/dlg/flirt_group.d):

  flirt_gates       F1-F4 carry exactly the gates of the design, in the start
                    state and in the raise block, with both BG1 gates; one
                    FTimer start block, one F4 timer block, one start block
  flirt_no_old_write nothing reachable from an F state writes ED#ElaraFlirt,
                    ED#ElaraFlirtEnd or ED#ElaraTalk9
  flirt_raise_idle  every F raise block needs ED#ElaraTalk and ED#ElaraTalkB
                    even (no odd value of either) and the expired FTimer
  flirt_counter     only the "keep going" reply of F1-F3 adds 1 to ED#ElaraFlirt2
                    (once per conversation); F4 and every other state never
                    write it; every opening reply adds 1 to ED#ElaraFlirtTalk
  flirt_text        the text is in bg1_group.tra at @9200 + 40*(n-1), inside
                    @9200-@9399, nothing hardcoded; ed_flirt_delay = 3600
"""
import os
import re
import sys

repo = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
d = sys.argv[1] if len(sys.argv) > 1 else "."
join = sys.argv[2] if len(sys.argv) > 2 else "ED#ELARJ"
failed = 0


def fail(msg):
    global failed
    print("check: " + msg)
    failed = 1


def rd(p):
    try:
        return open(p, encoding="latin-1").read()
    except OSError:
        return None


baf = rd(os.path.join(d, "ED#ELARA.baf"))
dlg = rd(os.path.join(d, join + ".d"))
if baf is None:
    fail("ED#ELARA.baf was not decompiled")
if dlg is None:
    fail(join + ".d was not decompiled")
if baf is None or dlg is None:
    sys.exit(1)

BG1 = ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)')
CNT = r'(?<![!\w])Global\("ED#ElaraTalkB","GLOBAL",(\d+)\)'
OLD = r'(?<![!\w])Global\("ED#ElaraTalk","GLOBAL",(\d+)\)'
TIMER = 'RealSetGlobalTimer("ED#ElaraTalkTimer"'
WRITE_OLD = r'(?:SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("ED#Elara(?:Talk|Flirt|FlirtEnd)"'


def need_chapter(talk):
    return 'GlobalGT("CHAPTER","GLOBAL",4)' if talk >= 7 else (
        'GlobalGT("CHAPTER","GLOBAL",2)' if talk >= 4 else None)


# --- dialogue states -------------------------------------------------------
states = {}
order = []
for m in re.finditer(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", dlg, re.M | re.S):
    states[int(m.group(2))] = (m.group(1), m.group(3))
    order.append(int(m.group(2)))

starts = {}
for n, (trig, body) in states.items():
    for v in re.findall(CNT, trig):
        if int(v) % 2:
            starts.setdefault(int(v), []).append(n)

for v in range(1, 16, 2):
    if len(starts.get(v, [])) != 1:
        fail("talkb_states: no talkb%d: %d states start on ED#ElaraTalkB %d in %s" % ((v + 1) // 2, len(starts.get(v, [])), v, join))

for v, ns in sorted(starts.items()):
    if len(ns) != 1:
        continue
    n = ns[0]
    trig, body = states[n]
    label = "talkb%d" % ((v + 1) // 2)
    for g in BG1:
        if g not in trig:
            fail("talkb_states: %s has no %s in its trigger" % (label, g))
    replies = re.findall(r"IF ([^\n]*?) THEN REPLY [^\n]*?DO ~([^~]*)~", body)
    replies_all = re.findall(r"THEN REPLY", body)
    if len(replies_all) != 3 or len(replies) != 3:
        fail("talkb_states: %s has %d replies with actions (want 3)" % (label, len(replies_all)))
    for _, act in replies:
        if 'IncrementGlobal("ED#ElaraTalkB","GLOBAL",1)' not in act or TIMER not in act:
            fail("talkb_states: %s has an opening reply that does not add 1 to ED#ElaraTalkB and restart ED#ElaraTalkTimer" % label)
    # Everything reachable from the opening state.
    seen, todo = set(), [n]
    while todo:
        k = todo.pop()
        if k in seen or k not in states:
            continue
        seen.add(k)
        todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
    for k in seen:
        if re.search(WRITE_OLD, states[k][1]):
            fail("talkb_states: %s (state %d) writes ED#ElaraTalk, ED#ElaraFlirt or ED#ElaraFlirtEnd" % (label, k))

# --- script blocks -----------------------------------------------------------
blocks = [(m.start(), m.group(0)) for m in re.finditer(r"^IF\n.*?^END", baf, re.M | re.S)]
old_raise = [i for i, (_, b) in enumerate(blocks) if 'IncrementGlobal("ED#ElaraTalk",' in b]
raises, skips, begins = [], [], []
for i, (_, b) in enumerate(blocks):
    if 'IncrementGlobal("ED#ElaraTalkB","GLOBAL",1)' in b:
        raises.append(i)
    elif 'IncrementGlobal("ED#ElaraTalkB","GLOBAL",2)' in b:
        skips.append(i)
    elif "StartDialog" in b and re.search(CNT, b):
        begins.append(i)

if not raises:
    fail("talkb_interleave: no raise block for ED#ElaraTalkB in ED#ELARA.baf")
if len(begins) != 1:
    fail("talkb_states: %d start blocks for ED#ElaraTalkB (want 1)" % len(begins))
else:
    vals = sorted(int(v) for v in re.findall(CNT, blocks[begins[0]][1]))
    if vals != list(range(1, 16, 2)):
        fail("talkb_states: the start block does not name ED#ElaraTalkB 1, 3 ... 15: %s" % vals)
    for g in BG1 + ("IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])"):
        if g not in blocks[begins[0]][1]:
            fail("talkb_states: the start block has no %s" % g)

variants = {16: None, 6: 'GlobalLT("CHAPTER","GLOBAL",3)', 12: 'GlobalLT("CHAPTER","GLOBAL",5)'}
covered = {}
for i in raises + skips + begins:
    b = blocks[i][1]
    for g in BG1:
        if g not in b:
            fail("talkb_gates: a block that touches ED#ElaraTalkB has no %s:\n%s" % (g, b.strip()))
    if i in begins:
        continue
    vs = [int(v) for v in re.findall(CNT, b)]
    if not vs or any(v % 2 for v in vs):
        fail("talkb_interleave: a raise or skip block does not test an even ED#ElaraTalkB:\n" + b.strip())
        continue
    if i in raises and 'RealGlobalTimerExpired("ED#ElaraTalkTimer","GLOBAL")' not in b:
        fail("talkb_interleave: a raise block does not wait for ED#ElaraTalkTimer:\n" + b.strip())
    if "InParty(Myself)" not in b:
        fail("talkb_interleave: a raise or skip block lacks InParty(Myself):\n" + b.strip())
    for v in vs:
        talk = v // 2 + 1
        g = need_chapter(talk)
        if g and g not in b:
            fail("talkb_gates: talk B%d (ED#ElaraTalkB %d) is raised or skipped without %s" % (talk, v, g))
    olds = [int(x) for x in re.findall(OLD, b)]
    if len(olds) != 1 or olds[0] not in variants:
        fail("talkb_interleave: a raise or skip block has not exactly one ED#ElaraTalk of 16, 6 or 12:\n" + b.strip())
        continue
    if variants[olds[0]] and variants[olds[0]] not in b:
        fail("talkb_interleave: ED#ElaraTalk %d without %s:\n%s" % (olds[0], variants[olds[0]], b.strip()))
    for v in vs:
        covered.setdefault((v, "skip" if i in skips else "raise"), set()).add(olds[0])
    if old_raise and i < max(old_raise):
        fail("talkb_interleave: a B block comes before an old raise block of ED#ELARA.baf")

# Which variants can happen for each value of ED#ElaraTalkB: variant 6 is
# CHAPTER below 3 and 12 is below 5, so a talk that needs CHAPTER above 2 never
# meets variant 6, and one that needs CHAPTER above 4 meets only variant 16.
for v in range(0, 16, 2):
    talk = v // 2 + 1
    want = {16} | ({6} if talk < 4 else set()) | ({12} if talk < 7 else set())
    kinds = ["raise"]
    if v in (2, 6):
        kinds.append("skip")
    for k in kinds:
        got = covered.get((v, k), set())
        if got != want:
            fail("talkb_interleave: B%d (ED#ElaraTalkB %d) has %s blocks for old counters %s, want %s" % (talk, v, k, sorted(got), sorted(want)))

# --- the partners ------------------------------------------------------------
for v, partner in ((2, "IS#Joined"), (6, "EM#TalkTimerStarted")):
    talk = v // 2 + 1
    for i in raises:
        b = blocks[i][1]
        if v in [int(x) for x in re.findall(CNT, b)]:
            if 'Global("%s","GLOBAL",1)' % partner not in b:
                fail("talkb_skip: B%d is raised without Global(\"%s\",\"GLOBAL\",1)" % (talk, partner))
            if len(re.findall(CNT, b)) != 1:
                fail("talkb_skip: the B%d raise block shares its block with another counter value" % talk)
    for i in skips:
        b = blocks[i][1]
        if v in [int(x) for x in re.findall(CNT, b)]:
            if 'Global("%s","GLOBAL",0)' % partner not in b:
                fail("talkb_skip: the B%d skip block has no Global(\"%s\",\"GLOBAL\",0)" % (talk, partner))
            if len(re.findall(CNT, b)) != 1:
                fail("talkb_skip: the B%d skip block names more than one counter value" % talk)
for i in skips:
    vs = [int(x) for x in re.findall(CNT, blocks[i][1])]
    if vs not in ([2], [6]):
        fail("talkb_skip: a skip block for ED#ElaraTalkB %s (only 2 and 6 may be skipped)" % vs)

# --- the text ----------------------------------------------------------------
tra = rd(os.path.join(repo, "ED_Elara", "tra", "english", "bg1_group.tra"))
src = rd(os.path.join(repo, "ED_Elara", "bg1", "dlg", "talks_group.d"))
if tra is None or src is None:
    fail("talkb_text: bg1_group.tra or talks_group.d is missing")
else:
    defined = [int(x) for x in re.findall(r"^@(\d+)\s*=", tra, re.M)]
    if len(defined) != len(set(defined)):
        fail("talkb_text: bg1_group.tra defines a number twice")
    text = [x for x in defined if 9000 <= x <= 9199]
    if any(x for x in defined if 9000 <= x <= 9499 and not (9000 <= x <= 9399)):
        fail("talkb_text: bg1_group.tra holds Elara numbers outside @9000-@9399 (talks @9000-@9199, flirt conversations @9200-@9399)")
    used = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", src))})
    for x in used:
        if x not in defined:
            fail("talkb_text: talks_group.d uses @%d, which bg1_group.tra does not define" % x)
        elif not 9000 <= x <= 9199:
            fail("talkb_text: talks_group.d uses @%d, outside @9000-@9199" % x)
    for x in text:
        if x not in used:
            fail("talkb_text: @%d is defined but never used" % x)
    for n in range(1, 9):
        base = 9000 + 20 * (n - 1)
        m = re.search(r"BEGIN talkb%d\n\s*SAY @(\d+)" % n, src)
        if not m or int(m.group(1)) != base:
            fail("talkb_text: talkb%d does not open with @%d" % (n, base))
    if re.search(r"SAY\s+~", src) or re.search(r"REPLY\s+~", src):
        fail("talkb_text: talks_group.d has hardcoded text")

# =============================================================================
# Flirt conversations F1-F4
# =============================================================================
FC = r'(?<![!\w])Global\("ED#ElaraFlirtTalk","GLOBAL",(\d+)\)'
FTIMER = 'RealSetGlobalTimer("ED#ElaraFTimer"'
WRITE_FLIRT = r'(?:SetGlobal|IncrementGlobal)\("ED#Elara(?:Flirt|FlirtEnd|Talk9)"'
SAFE = ("IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])")
EARLY = ('GlobalLT("ED#ElaraTalk9","GLOBAL",2)', 'Global("ED#ElaraFlirtEnd","GLOBAL",0)')
FGATES = {
    1: ('GlobalGT("ED#ElaraFlirt","GLOBAL",0)', 'GlobalGT("CHAPTER","GLOBAL",1)') + EARLY,
    2: ('GlobalGT("ED#ElaraFlirt","GLOBAL",1)', 'GlobalGT("CHAPTER","GLOBAL",2)') + EARLY,
    3: ('GlobalGT("ED#ElaraFlirt","GLOBAL",2)', 'GlobalGT("CHAPTER","GLOBAL",4)') + EARLY,
    4: ('Global("ED#ElaraTalk9","GLOBAL",2)', 'Global("ED#ElaraFlirtEnd","GLOBAL",1)', 'Global("CHAPTER","GLOBAL",7)'),
}

flirt2_ok = set()
fstarts = {}
for n, (trig, body) in states.items():
    for v in re.findall(FC, trig):
        if int(v) % 2:
            fstarts.setdefault(int(v), []).append(n)

for v in (1, 3, 5, 7):
    t = (v + 1) // 2
    if len(fstarts.get(v, [])) != 1:
        fail("flirt_gates: no F%d: %d states start on ED#ElaraFlirtTalk %d in %s" % (t, len(fstarts.get(v, [])), v, join))
        continue
    n = fstarts[v][0]
    trig, body = states[n]
    for g in BG1 + FGATES[t]:
        if g not in trig:
            fail("flirt_gates: F%d has no %s in its trigger" % (t, g))
    if t < 4 and 'Global("ED#ElaraFlirtEnd","GLOBAL",1)' in trig:
        fail("flirt_gates: F%d must not need ED#ElaraFlirtEnd 1" % t)
    # The opening line can run on into a second state (SAY @a = @b); the two
    # replies are in the first state, from the opener on, that has any.
    seen, todo, rstate = set(), [n], None
    while todo:
        k = todo.pop(0)
        if k in seen or k not in states:
            continue
        seen.add(k)
        if rstate is None and "THEN REPLY" in states[k][1]:
            rstate = k
        todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
    rbody = states[rstate][1] if rstate is not None else ""
    if t < 4 and rstate is not None:
        flirt2_ok.add(rstate)
    replies = re.findall(r"THEN REPLY [^\n]*?DO ~([^~]*)~", rbody)
    if len(re.findall(r"THEN REPLY", rbody)) != 2 or len(replies) != 2:
        fail("flirt_counter: F%d has %d replies with actions (want 2)" % (t, len(re.findall(r"THEN REPLY", rbody))))
    keep = 0
    for act in replies:
        if 'IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1)' not in act:
            fail("flirt_counter: F%d has an opening reply that does not add 1 to ED#ElaraFlirtTalk" % t)
        if t < 4 and FTIMER not in act:
            fail("flirt_counter: F%d has an opening reply that does not restart ED#ElaraFTimer" % t)
        if 'IncrementGlobal("ED#ElaraFlirt2","GLOBAL",1)' in act:
            keep += 1
        if re.search(r'ED#ElaraFlirt2', act) and 'IncrementGlobal("ED#ElaraFlirt2","GLOBAL",1)' not in act:
            fail("flirt_counter: F%d writes ED#ElaraFlirt2 other than by adding 1" % t)
    if t < 4 and keep != 1:
        fail("flirt_counter: F%d has %d replies that add 1 to ED#ElaraFlirt2 (want exactly 1, the keep-going reply)" % (t, keep))
    if t == 4 and keep:
        fail("flirt_counter: F4 must not write ED#ElaraFlirt2")
    for k in seen:
        if re.search(WRITE_FLIRT, states[k][1]):
            fail("flirt_no_old_write: F%d (state %d) writes ED#ElaraFlirt, ED#ElaraFlirtEnd or ED#ElaraTalk9" % (t, k))
        if k not in (n, rstate) and re.search(r'IncrementGlobal\("ED#ElaraFlirt2"|ED#ElaraFlirtTalk', states[k][1]):
            fail("flirt_counter: F%d answer state %d writes ED#ElaraFlirt2 or ED#ElaraFlirtTalk" % (t, k))

# ED#ElaraFlirt2 is written only in F1-F3, and read nowhere in BG1
for n, (trig, body) in states.items():
    if "ED#ElaraFlirt2" in body and n not in flirt2_ok:
        fail("flirt_counter: state %d writes ED#ElaraFlirt2 outside F1-F3" % n)
    if "ED#ElaraFlirt2" in trig:
        fail("flirt_counter: state %d reads ED#ElaraFlirt2 (a BG2 seed, read nowhere in BG1)" % n)
if re.search(r"(?<![\w])(?:Global|GlobalGT|GlobalLT)\w*\(\"ED#ElaraFlirt2\"", baf):
    fail("flirt_counter: ED#ELARA.baf reads ED#ElaraFlirt2")

fraise, ftimer, f4timer, fsettle, fbegin = {}, [], [], [], []
for i, (_, b) in enumerate(blocks):
    if 'IncrementGlobal("ED#ElaraFlirtTalk","GLOBAL",1)' in b:
        vs = [int(v) for v in re.findall(FC, b)]
        if len(vs) != 1 or vs[0] % 2:
            fail("flirt_gates: a flirt raise block does not test exactly one even ED#ElaraFlirtTalk:\n" + b.strip())
        else:
            fraise.setdefault(vs[0], []).append(i)
    elif FTIMER in b and 'ED#ElaraFTimerStarted' in b:
        ftimer.append(i)
    elif FTIMER in b and 'ED#ElaraF4Started' in b:
        f4timer.append(i)
    elif 'SetGlobal("ED#ElaraFlirtTalk"' in b:
        fsettle.append(i)
    elif "StartDialog" in b and re.search(FC, b):
        fbegin.append(i)

for v in (0, 2, 4, 6):
    t = v // 2 + 1
    if len(fraise.get(v, [])) != 1:
        fail("flirt_gates: %d raise blocks for F%d (ED#ElaraFlirtTalk %d), want 1" % (len(fraise.get(v, [])), t, v))
        continue
    b = blocks[fraise[v][0]][1]
    for g in BG1 + FGATES[t] + ("InParty(Myself)", 'RealGlobalTimerExpired("ED#ElaraFTimer","GLOBAL")'):
        if g not in b:
            fail("flirt_gates: the F%d raise block has no %s" % (t, g))
    if t < 4 and 'Global("ED#ElaraTalk9","GLOBAL",0)' not in b:
        fail("flirt_raise_idle: the F%d raise block does not need Global(\"ED#ElaraTalk9\",\"GLOBAL\",0) (talk 9 not ready)" % t)
    if t == 4 and 'Global("ED#ElaraF4Started","GLOBAL",1)' not in b:
        fail("flirt_gates: the F4 raise block does not wait for ED#ElaraF4Started 1")
    for k in range(1, 16, 2):
        for ctr in ("ED#ElaraTalk", "ED#ElaraTalkB"):
            if '!Global("%s","GLOBAL",%d)' % (ctr, k) not in b:
                fail("flirt_raise_idle: the F%d raise block does not need !Global(\"%s\",\"GLOBAL\",%d)" % (t, ctr, k))
    if re.search(WRITE_FLIRT, b):
        fail("flirt_no_old_write: the F%d raise block writes an old flirt global" % t)

if len(ftimer) != 1:
    fail("flirt_gates: %d blocks start ED#ElaraFTimer on her first pass (want 1)" % len(ftimer))
else:
    b = blocks[ftimer[0]][1]
    for g in BG1 + ("InParty(Myself)", 'Global("ED#ElaraFTimerStarted","GLOBAL",0)', 'GlobalGT("ED#ElaraFlirt","GLOBAL",0)',
                    'SetGlobal("ED#ElaraFTimerStarted","GLOBAL",1)'):
        if g not in b:
            fail("flirt_gates: the FTimer start block has no %s" % g)
if len(f4timer) != 1:
    fail("flirt_gates: %d blocks start the F4 delay (want 1)" % len(f4timer))
else:
    b = blocks[f4timer[0]][1]
    for g in BG1 + FGATES[4] + ("InParty(Myself)", 'Global("ED#ElaraF4Started","GLOBAL",0)', 'SetGlobal("ED#ElaraF4Started","GLOBAL",1)'):
        if g not in b:
            fail("flirt_gates: the F4 delay block has no %s" % g)
if len(fsettle) != 1:
    fail("flirt_gates: %d settle blocks (want 1: talk 9 done moves ED#ElaraFlirtTalk below 6 to 6)" % len(fsettle))
else:
    b = blocks[fsettle[0]][1]
    for g in BG1 + ("InParty(Myself)", 'Global("ED#ElaraTalk9","GLOBAL",2)', 'GlobalLT("ED#ElaraFlirtTalk","GLOBAL",6)',
                    'SetGlobal("ED#ElaraFlirtTalk","GLOBAL",6)'):
        if g not in b:
            fail("flirt_gates: the settle block has no %s" % g)
if len(fbegin) != 1:
    fail("flirt_gates: %d start blocks for ED#ElaraFlirtTalk (want 1)" % len(fbegin))
else:
    b = blocks[fbegin[0]][1]
    vals = sorted(int(v) for v in re.findall(FC, b))
    if vals != [1, 3, 5, 7]:
        fail("flirt_gates: the flirt start block does not name ED#ElaraFlirtTalk 1, 3, 5, 7: %s" % vals)
    for g in BG1 + SAFE + ('!Global("ED#ElaraTalk9","GLOBAL",1)', "InParty(Myself)"):
        if g not in b:
            fail("flirt_gates: the flirt start block has no %s" % g)
    later = [i for i in begins]
    if later and fbegin[0] < max(later):
        fail("flirt_gates: the flirt start block comes before the talk start blocks")
    if fraise and any(fbegin[0] < r for rs in fraise.values() for r in rs):
        fail("flirt_gates: the flirt start block comes before a flirt raise block")
if fsettle and fraise and any(fsettle[0] > r for rs in fraise.values() for r in rs):
    fail("flirt_gates: the settle block comes after a flirt raise block")
allb = [i for rs in fraise.values() for i in rs] + ftimer + f4timer + fsettle
if allb and old_raise and min(allb) < max(old_raise):
    fail("flirt_gates: a flirt block comes before an old raise block")
if allb and raises and min(allb) < max(raises + skips):
    fail("flirt_gates: a flirt block comes before a B raise or skip block")
if fbegin and begins and fbegin[0] < begins[0]:
    fail("flirt_gates: the flirt start block comes before the B start block")
if "ED#ElaraFlirtTalk" in baf and not re.search(r"RealSetGlobalTimer\(\"ED#ElaraFTimer\",\"GLOBAL\",(?:TWELVE_HOURS|3600)\)", baf):
    fail("flirt_gates: ED#ElaraFTimer is never started with ed_flirt_delay (3600 s)")

# --- the text ----------------------------------------------------------------
fsrc = rd(os.path.join(repo, "ED_Elara", "bg1", "dlg", "flirt_group.d"))
cfg = rd(os.path.join(repo, "ED_Elara", "lib", "config.tpa"))
if fsrc is None or tra is None:
    fail("flirt_text: flirt_group.d or bg1_group.tra is missing")
else:
    defined = [int(x) for x in re.findall(r"^@(\d+)\s*=", tra, re.M)]
    ftext = [x for x in defined if 9200 <= x <= 9399]
    used = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", fsrc))})
    for x in used:
        if x not in defined:
            fail("flirt_text: flirt_group.d uses @%d, which bg1_group.tra does not define" % x)
        elif not 9200 <= x <= 9399:
            fail("flirt_text: flirt_group.d uses @%d, outside @9200-@9399" % x)
    for x in ftext:
        if x not in used:
            fail("flirt_text: @%d is defined but never used" % x)
    for n in range(1, 5):
        base = 9200 + 40 * (n - 1)
        m = re.search(r"BEGIN flirt%d\n\s*SAY @(\d+)" % n, fsrc)
        if not m or int(m.group(1)) != base:
            fail("flirt_text: flirt%d does not open with @%d" % (n, base))
        mine = [x for x in used if base <= x < base + 40]
        if not mine:
            fail("flirt_text: F%d uses no text inside @%d-@%d" % (n, base, base + 39))
    if re.search(r"SAY\s+~", fsrc) or re.search(r"REPLY\s+~", fsrc):
        fail("flirt_text: flirt_group.d has hardcoded text")
    if re.search(r"\bsquire\b", tra[tra.find("@9200"):] if "@9200" in tra else "", re.I):
        fail("flirt_text: the flirt text mentions a squire (Elara was never a squire in BG1)")
if cfg is None or not re.search(r"^OUTER_SET\s+ed_flirt_delay\s*=\s*3600\b", cfg, re.M):
    fail("flirt_text: lib/config.tpa has no ed_flirt_delay = 3600")

# --- pacing: the new start blocks wait for the other companions' talk 9 and story scenes
# Spec order: talk 9 > story > flirt > talk. A talk 9 that stays 1 because its owner left
# the party must not block her (OR(2) !Talk9 1 / !InParty), and a ready story scene
# (IS#Story1-8, EM#Story1-8 at 1) goes before her B and flirt talks.
def pacing(label, pred):
    hits = [b for _, b in blocks if re.search(r"StartDialogu?e?NoSet\(Player1\)", b) and pred(b)]
    if len(hits) != 1:
        fail("pacing_waits: %d start blocks for %s (want 1)" % (len(hits), label))
        return
    b = hits[0]
    for g, who in (("IS#Talk9", "IS#ISOL"), ("EM#Talk9", "EM#EVELY")):
        if not re.search(r'OR\(2\)\s+!Global\("%s","GLOBAL",1\)\s+!InParty\("%s"\)' % (g, who), b):
            fail("pacing_waits: %s start block lacks OR(2) !Global(%s 1) !InParty(%s)" % (label, g, who))
        if re.search(r'^\s*!Global\("%s","GLOBAL",1\)' % g, b, re.M) and not re.search(r'OR\(2\)\s+!Global\("%s"' % g, b):
            fail("pacing_waits: %s start block has a bare !Global(%s 1)" % (label, g))
    for pre in ("IS", "EM"):
        for k in range(1, 9):
            if '!Global("%s#Story%d","GLOBAL",1)' % (pre, k) not in b:
                fail("pacing_waits: %s start block does not wait for %s#Story%d" % (label, pre, k))

pacing("B talks", lambda b: "ED#ElaraTalkB" in b and "ED#WD" not in b)
pacing("flirt talks", lambda b: "ED#ElaraFlirtTalk" in b and "ED#WD" not in b)

# =============================================================================
# Talks C1-C6
# =============================================================================
CSTART_GATES = {3: ('GlobalGT("CHAPTER","GLOBAL",2)',), 4: ('GlobalGT("CHAPTER","GLOBAL",2)',),
                5: ('GlobalGT("CHAPTER","GLOBAL",4)',), 6: ('GlobalGT("CHAPTER","GLOBAL",4)',),
                7: ('GlobalGT("CHAPTER","GLOBAL",5)',), 8: ('GlobalGT("CHAPTER","GLOBAL",5)',),
                9: ('Global("CHAPTER","GLOBAL",7)', 'Global("ED#ElaraTalk9","GLOBAL",2)')}
CC = r'(?<![!\w])Global\("ED#ElaraTalkC","GLOBAL",(\d+)\)'
WRITE_ALL_OLD = r'(?:SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("ED#Elara(?:Talk|TalkB|Flirt|FlirtEnd)"'

cstarts = {}
for n, (trig, body) in states.items():
    for v in re.findall(CC, trig):
        if int(v) % 2:
            cstarts.setdefault(int(v), []).append(n)
for v in range(1, 18, 2):
    t = (v + 1) // 2
    if len(cstarts.get(v, [])) != 1:
        fail("talkc_states: no talkc%d: %d states start on ED#ElaraTalkC %d in %s" % (t, len(cstarts.get(v, [])), v, join))
        continue
    n = cstarts[v][0]
    trig, body = states[n]
    for g in BG1:
        if g not in trig:
            fail("talkc_states: talkc%d has no %s in its trigger" % (t, g))
    for g in CSTART_GATES.get(t, ()):
        if g not in trig:
            fail("talkc_states: talkc%d has no %s in its trigger" % (t, g))
    replies = re.findall(r"THEN REPLY [^\n]*?DO ~([^~]*)~", body)
    if len(re.findall(r"THEN REPLY", body)) != 3 or len(replies) != 3:
        fail("talkc_states: talkc%d does not have 3 replies with actions" % t)
    for act in replies:
        if 'IncrementGlobal("ED#ElaraTalkC","GLOBAL",1)' not in act or TIMER not in act:
            fail("talkc_states: talkc%d has an opening reply that does not add 1 to ED#ElaraTalkC and restart ED#ElaraTalkTimer" % t)
    seen, todo = set(), [n]
    while todo:
        k = todo.pop()
        if k in seen or k not in states:
            continue
        seen.add(k)
        todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
    for k in seen:
        if re.search(WRITE_ALL_OLD, states[k][1]):
            fail("talkc_states: talkc%d (state %d) writes an old talk or flirt global" % (t, k))
        if k != n and re.search(r"THEN REPLY", states[k][1]):
            fail("talkc_states: talkc%d has a follow-up state with replies (state %d)" % (t, k))

craises, cbegins = [], []
for i, (_, b) in enumerate(blocks):
    if 'IncrementGlobal("ED#ElaraTalkC","GLOBAL",1)' in b:
        craises.append(i)
    elif "StartDialog" in b and re.search(CC, b):
        cbegins.append(i)
if not craises:
    fail("talkc_raise: no raise block for ED#ElaraTalkC in ED#ELARA.baf")
LT3 = 'GlobalLT("CHAPTER","GLOBAL",3)'
LT5 = 'GlobalLT("CHAPTER","GLOBAL",5)'
GT2 = 'GlobalGT("CHAPTER","GLOBAL",2)'
GT4 = 'GlobalGT("CHAPTER","GLOBAL",4)'
ccovered = {}
for i in craises:
    b = blocks[i][1]
    for g in BG1 + ("InParty(Myself)", 'RealGlobalTimerExpired("ED#ElaraTalkTimer","GLOBAL")'):
        if g not in b:
            fail("talkc_raise: a raise block has no %s:\n%s" % (g, b.strip()))
    olds = re.findall(OLD, b)
    bs = re.findall(CNT, b)
    if len(olds) != 1 or len(bs) != 1 or olds[0] != bs[0] or int(olds[0]) not in (6, 12, 16):
        fail("talkc_raise: a raise block does not need ED#ElaraTalk and ED#ElaraTalkB at the same stuck value (6, 12 or 16):\n%s" % b.strip())
        continue
    stuck = int(olds[0])
    if stuck == 6 and LT3 not in b:
        fail("talkc_raise: a raise block at 6/6 has no %s" % LT3)
    if stuck == 12 and not (GT2 in b and LT5 in b):
        fail("talkc_raise: a raise block at 12/12 has no CHAPTER 3-4 gate")
    cv = sorted(int(v) for v in re.findall(CC, b))
    if not cv or any(v % 2 or v > 16 for v in cv):
        fail("talkc_raise: a raise block names odd or out-of-range values of ED#ElaraTalkC %s" % cv)
        continue
    for v in cv:
        talk = v // 2 + 1
        if talk >= 5 and stuck != 16:
            fail("talkc_raise: C%d (ED#ElaraTalkC %d) is raised at %d/%d, before CHAPTER 5" % (talk, v, stuck, stuck))
        if talk in (5, 6) and GT4 not in b:
            fail("talkc_raise: C%d (ED#ElaraTalkC %d) is raised without %s" % (talk, v, GT4))
        if talk in (7, 8) and 'GlobalGT("CHAPTER","GLOBAL",5)' not in b:
            fail("talkc_raise: C%d (ED#ElaraTalkC %d) is raised without CHAPTER above 5" % (talk, v))
        if talk == 9 and not ('Global("CHAPTER","GLOBAL",7)' in b and 'Global("ED#ElaraTalk9","GLOBAL",2)' in b):
            fail("talkc_raise: C9 (ED#ElaraTalkC %d) is raised without CHAPTER 7 and ED#ElaraTalk9 2" % v)
        if 3 <= talk <= 4 and stuck == 6:
            fail("talkc_raise: C%d (ED#ElaraTalkC %d) is raised below CHAPTER 3" % (talk, v))
        if 3 <= talk <= 4 and stuck == 16 and GT2 not in b:
            fail("talkc_raise: C%d (ED#ElaraTalkC %d) is raised without %s" % (talk, v, GT2))
        ccovered.setdefault(v, set()).add(stuck)
    if raises and skips and i < max(raises + skips):
        fail("talkc_raise: a C raise block comes before a B raise or skip block")
    if old_raise and i < max(old_raise):
        fail("talkc_raise: a C raise block comes before an old raise block")
want = {0: {6, 12, 16}, 2: {6, 12, 16}, 4: {12, 16}, 6: {12, 16}, 8: {16}, 10: {16}, 12: {16}, 14: {16}, 16: {16}}
for v, w in want.items():
    if ccovered.get(v, set()) != w:
        fail("talkc_raise: ED#ElaraTalkC %d has raise blocks at old/B value(s) %s, want %s" % (v, sorted(ccovered.get(v, set())), sorted(w)))

if len(cbegins) != 1:
    fail("talkc_states: %d start blocks for ED#ElaraTalkC (want 1)" % len(cbegins))
else:
    b = blocks[cbegins[0]][1]
    vals = sorted(int(v) for v in re.findall(CC, b))
    if vals != list(range(1, 18, 2)):
        fail("talkc_states: the start block does not name ED#ElaraTalkC 1, 3 ... 17: %s" % vals)
    for g in BG1 + SAFE + ("InParty(Myself)",):
        if g not in b:
            fail("talkc_states: the C start block has no %s" % g)
    if begins and cbegins[0] < begins[0]:
        fail("talkc_states: the C start block comes before the B start block")
    if fbegin and cbegins[0] > fbegin[0]:
        fail("talkc_states: the C start block comes after the flirt start block")
pacing("C talks", lambda b: "ED#ElaraTalkC" in b and "ED#ElaraTalkB" not in b and "ED#WD" not in b)

for v in (0, 2, 4, 6):
    for i in fraise.get(v, []):
        for k in range(1, 18, 2):
            if '!Global("ED#ElaraTalkC","GLOBAL",%d)' % k not in blocks[i][1]:
                fail("talkc_flirt: the F%d raise block does not need !Global(\"ED#ElaraTalkC\",\"GLOBAL\",%d)" % (v // 2 + 1, k))

ctra = rd(os.path.join(repo, "ED_Elara", "tra", "english", "bg1_talks_c.tra"))
csrc = rd(os.path.join(repo, "ED_Elara", "bg1", "dlg", "talks_c.d"))
if ctra is None or csrc is None:
    fail("talkc_text: bg1_talks_c.tra or talks_c.d is missing")
else:
    cdef = [int(x) for x in re.findall(r"^@(\d+)\s*=", ctra, re.M)]
    if len(cdef) != len(set(cdef)):
        fail("talkc_text: bg1_talks_c.tra defines a number twice")
    if any(not 9400 <= x <= 9579 for x in cdef):
        fail("talkc_text: bg1_talks_c.tra holds numbers outside @9400-@9579")
    cused = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", csrc))})
    for x in cused:
        if x not in cdef:
            fail("talkc_text: talks_c.d uses @%d, which bg1_talks_c.tra does not define" % x)
    for x in cdef:
        if x not in cused:
            fail("talkc_text: @%d is defined but never used" % x)
    for n in range(1, 10):
        base = 9400 + 20 * (n - 1)
        m = re.search(r"BEGIN talkc%d\n\s*SAY @(\d+)" % n, csrc)
        if not m or int(m.group(1)) != base:
            fail("talkc_text: talkc%d does not open with @%d" % (n, base))
        if not any(base <= x < base + 20 for x in cused):
            fail("talkc_text: C%d uses no text inside @%d-@%d" % (n, base, base + 19))
    if re.search(r"SAY\s+~", csrc) or re.search(r"REPLY\s+~", csrc):
        fail("talkc_text: talks_c.d has hardcoded text")
    others = []
    tdir = os.path.join(repo, "ED_Elara", "tra", "english")
    for f in sorted(os.listdir(tdir)):
        if f in ("bg1_talks_c.tra",) or not f.endswith(".tra"):
            continue
        t = rd(os.path.join(tdir, f)) or ""
        others += [x for x in (int(y) for y in re.findall(r"^@(\d+)\s*=", t, re.M)) if x in cdef]
    if others:
        fail("talkc_text: numbers %s are also defined in another tra file" % sorted(set(others))[:5])

# =============================================================================
# Place dialogues
# =============================================================================
PLACES = (("Catacomb", "2619", 'Global("CHAPTER","GLOBAL",6)'), ("Undercity", "0123", 'Global("CHAPTER","GLOBAL",7)'),
          ("Ulgoth", "1000", None), ("Isle", "2000", None))
AREAPFX = re.search(r'AreaCheck\("(\w\w)\d{4}"\)', baf)
for i, (name, area, chap) in enumerate(PLACES):
    g = 'ED#WD' + name
    lab = "places_states"
    hits = [n for n, (trig, body) in states.items() if 'Global("%s","GLOBAL",1)' % g in trig]
    if len(hits) != 1:
        fail("%s: %d start states for %s in %s" % (lab, len(hits), g, join))
    else:
        trig, body = states[hits[0]]
        for x in BG1 + ((chap,) if chap else ()):
            if x not in trig:
                fail("%s: the %s state has no %s" % (lab, name, x))
        replies = re.findall(r"THEN REPLY [^\n]*?DO ~([^~]*)~", body)
        if len(re.findall(r"THEN REPLY", body)) != 3 or len(replies) != 3:
            fail("%s: the %s state does not have 3 replies with actions" % (lab, name))
        for act in replies:
            if 'SetGlobal("%s","GLOBAL",2)' % g not in act or 'RealSetGlobalTimer("ED#WDTimer"' not in act:
                fail("%s: a %s reply does not set %s to 2 and restart ED#WDTimer" % (lab, name, g))
        seen, todo = set(), [hits[0]]
        while todo:
            k = todo.pop()
            if k in seen or k not in states:
                continue
            seen.add(k)
            todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
        for k in seen:
            if re.search(WRITE_ALL_OLD + "|" + r'(?:SetGlobal|IncrementGlobal)\("ED#ElaraTalkC"', states[k][1]):
                fail("%s: %s (state %d) writes an old talk or flirt global" % (lab, name, k))
    # blocks
    raise_b = [b for _, b in blocks if 'SetGlobal("%s","GLOBAL",1)' % g in b]
    start_b = [b for _, b in blocks if re.search(r"StartDialogu?e?NoSet", b) and 'Global("%s","GLOBAL",1)' % g in b]
    if len(raise_b) != 1 or len(start_b) != 1:
        fail("places_blocks: %s has %d raise and %d start blocks (want 1 and 1)" % (name, len(raise_b), len(start_b)))
        continue
    for kind, b in (("raise", raise_b[0]), ("start", start_b[0])):
        for x in BG1 + ("InParty(Myself)", 'RealGlobalTimerExpired("ED#WDTimer","GLOBAL")', "IsValidForPartyDialogue(Myself)",
                        "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])", '!Global("ED#ElaraTalk9","GLOBAL",1)'):
            if x not in b:
                fail("places_blocks: the %s %s block has no %s" % (name, kind, x))
        if not re.search(r'AreaCheck\("(?:AR|BG)%s"\)' % area, b):
            fail("places_blocks: the %s %s block has no AreaCheck on %s" % (name, kind, area))
        for ctr, vals in (("ED#ElaraTalk", range(1, 16, 2)), ("ED#ElaraTalkB", range(1, 16, 2)), ("ED#ElaraTalkC", range(1, 18, 2)),
                          ("ED#ElaraFlirtTalk", range(1, 8, 2))):
            for k in vals:
                if '!Global("%s","GLOBAL",%d)' % (ctr, k) not in b:
                    fail("places_blocks: the %s %s block does not need !Global(\"%s\",\"GLOBAL\",%d)" % (name, kind, ctr, k))
        for pre in ("IS", "EM"):
            for k in range(1, 9):
                if '!Global("%s#Story%d","GLOBAL",1)' % (pre, k) not in b:
                    fail("places_blocks: the %s %s block does not wait for %s#Story%d" % (name, kind, pre, k))
    if chap and chap not in raise_b[0]:
        fail("places_blocks: the %s raise block has no %s" % (name, chap))
    if 'Global("%s","GLOBAL",0)' % g not in raise_b[0]:
        fail("places_blocks: the %s raise block does not need %s 0" % (name, g))
    for _, b in blocks:
        if re.search(r"IncrementGlobal\(\"ED#Elara(?:Talk|TalkB|TalkC|FlirtTalk)\"", b) and "ED#WD" in b:
            fail("places_blocks: a block both raises a talk and touches a place global")

ptra = rd(os.path.join(repo, "ED_Elara", "tra", "english", "bg1_places.tra"))
psrc = rd(os.path.join(repo, "ED_Elara", "bg1", "dlg", "places.d"))
if ptra is None or psrc is None:
    fail("places_text: bg1_places.tra or places.d is missing")
else:
    pdef = [int(x) for x in re.findall(r"^@(\d+)\s*=", ptra, re.M)]
    if len(pdef) != len(set(pdef)) or any(not 9600 <= x <= 9679 for x in pdef):
        fail("places_text: bg1_places.tra repeats a number or holds numbers outside @9600-@9679")
    pused = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", psrc))})
    for x in pused:
        if x not in pdef:
            fail("places_text: places.d uses @%d, which bg1_places.tra does not define" % x)
    for x in pdef:
        if x not in pused:
            fail("places_text: @%d is defined but never used" % x)
    for n, lab in enumerate(("catacomb", "undercity", "ulgoth", "isle")):
        m = re.search(r"BEGIN wd_%s\n\s*SAY @(\d+)" % lab, psrc)
        if not m or int(m.group(1)) != 9600 + 20 * n:
            fail("places_text: wd_%s does not open with @%d" % (lab, 9600 + 20 * n))
    if re.search(r"SAY\s+~", psrc) or re.search(r"REPLY\s+~", psrc):
        fail("places_text: places.d has hardcoded text")
    tdir = os.path.join(repo, "ED_Elara", "tra", "english")
    clash = []
    for f in sorted(os.listdir(tdir)):
        if f != "bg1_places.tra" and f.endswith(".tra"):
            t = rd(os.path.join(tdir, f)) or ""
            clash += [int(y) for y in re.findall(r"^@(\d+)\s*=", t, re.M) if int(y) in pdef]
    if clash:
        fail("places_text: numbers %s are also defined in another tra file" % sorted(set(clash))[:5])

if not failed:
    print("group-gate: all checks passed")
sys.exit(failed)
