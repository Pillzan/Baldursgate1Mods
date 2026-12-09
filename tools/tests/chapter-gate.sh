# Sourced by bg1-checks.sh and eet-checks.sh (not run on its own).
#
# BG1-only content must stop after chapter 7: on EET the party can return to BG1
# areas in SoD, SoA and ToB. Every talk raise block and talk start block of
# Elara's script, the spawn blocks of Elara and of Corvin Hask, and every BG1
# I_C_T transition must carry GlobalLT("CHAPTER","GLOBAL",8). The talk raise and
# start blocks must also carry Global("SOD_fromimport","GLOBAL",0): SoD begins
# in chapter 7, and BDSODTRN sets SOD_fromimport 1 (BG:EE with SoD and EET).
#
# Needs the caller's fail() and decompiled .baf and .d files.

# gate_blocks FILE.baf TEXT LABEL [GATE]: every IF..END block of FILE that
# contains TEXT (case-insensitive) must contain GATE (default: the chapter
# gate); at least one must match.
# Blocks that mention ED#SoDFlirt are left out: her SoD flirt talk (v0.7.0)
# starts from chapter 8 on purpose (sod-gate.sh sod_flirt checks it).
gate_blocks() {
  [ -f "$1" ] || { fail "$3: $1 was not decompiled"; return; }
  gate=${4:-'GlobalLT("CHAPTER","GLOBAL",8)'}
  r=$(/usr/bin/awk -v re="$2" -v gate="$gate" '
    function done_block() {
      if (inblk && index(tolower(blk), tolower(re)) > 0 && index(tolower(blk), "ed#sodflirt") == 0) { n++; if (index(tolower(blk), tolower(gate)) == 0) bad++ }
      inblk = 0; blk = ""
    }
    /^IF/ { done_block(); inblk = 1 }
    inblk { blk = blk $0 "\n" }
    /^END/ { done_block() }
    END { printf "%d %d\n", n, bad }' "$1")
  n=${r% *}; bad=${r#* }
  [ "$n" -gt 0 ] || fail "$3: no block contains $2 (nothing to check)"
  [ "$bad" = 0 ] || fail "$3: $bad of $n blocks lack $gate"
}

# gate_ict_transitions FILE...: the vanilla transition into ED#ELARJ holds the
# I_C_T trigger. Each of the twenty-three BG1 interjections (eight since v0.7.0
# in the main plot, seven since v0.10.0 in the side moments) must be found, with
# the gate.
gate_ict_transitions() {
  r=$(perl -0777 -ne '
    while (/IF ~([^~]*)~\s*THEN DO ~SetGlobal\("(ED#Elara\w+)","GLOBAL",1\)/gi) {
      my ($t, $g) = ($1, lc $2); $seen{$g} = 1;
      $bad{$g} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i;
    }
    END { print scalar(keys %seen), " ", join(",", sort keys %bad), "\n" }' "$@" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = 25 ] || fail "I_C_T: found $n of 25 BG1 interjection transitions"
  [ -z "$bad" ] || fail "I_C_T transitions without GlobalLT(\"CHAPTER\",\"GLOBAL\",8): $bad"
}

# gate_reactions OUTDIR J_D: the seven side-moment reactions (v0.10.0) and the two side-quest reactions (VAI, MIRIAN). Each
# vanilla dialogue holds its played-once global, and the decompiled ED#ELARJ
# holds her line (a phrase of the text) in the same install.
gate_reactions() {
  [ -f "$2" ] || { fail "gate_reactions: $2 was not decompiled"; return; }
  while IFS='|' read -r dlg glob phrase; do
    /usr/bin/grep -qF "SetGlobal(\"$glob\",\"GLOBAL\",1)" "$1/$dlg.d" 2>/dev/null || fail "$dlg.DLG has no Elara interjection ($glob)"
    /usr/bin/grep -qF "$phrase" "$2" || fail "ED#ELARJ has no line for $glob (\"$phrase\")"
  done <<'EOT'
ULCAST|ED#ElaraIUlcaster|I never sat in a classroom
PRISM|ED#ElaraIPrism|pity him or envy him
ENDER|ED#ElaraIEnder|waiting to be told what I might be
DELTAN2|ED#ElaraIEltan|held a captain's reins
WINSKI|ED#ElaraIWinski|I had no teacher at all
ANGELO|ED#ElaraIAngelo|captain's badge
CYTHAN|ED#ElaraICythandria|to be counted by people who rode past
VAI|ED#ElaraVai|do not count heads like coins
MIRIAN|ED#ElaraMirianne|a message arrives whole
EOT
}

# gate_all OUTDIR ELARA_SCRIPT_NAME SPAWN_BAF HASK_BAF NEB_TAZOK_D J_D: the whole set.
# OUTDIR holds ED#ELARA.baf and the decompiled interjected dialogues.
gate_all() {
  gate_blocks "$1/ED#ELARA.baf" 'IncrementGlobal("ED#ElaraTalk"' "ED#ELARA.BCS talk raise"
  gate_blocks "$1/ED#ELARA.baf" 'StartDialog' "ED#ELARA.BCS talk start"
  gate_blocks "$1/ED#ELARA.baf" 'IncrementGlobal("ED#ElaraTalk"' "ED#ELARA.BCS talk raise" 'Global("SOD_fromimport","GLOBAL",0)'
  gate_blocks "$1/ED#ELARA.baf" 'StartDialog' "ED#ELARA.BCS talk start" 'Global("SOD_fromimport","GLOBAL",0)'
  gate_blocks "$1/ED#ELARA.baf" 'ED#ElaraTalk9' "ED#ELARA.BCS talk 9 blocks"
  gate_blocks "$1/ED#ELARA.baf" 'ED#ElaraTalk9' "ED#ELARA.BCS talk 9 blocks" 'Global("SOD_fromimport","GLOBAL",0)'
  talk9_order "$1/ED#ELARA.baf"
  gate_blocks "$2" 'CreateCreature("ED#ELARA"' "Elara spawn block"
  gate_blocks "$3" 'CreateCreature("ED#HASK"' "Hask spawn block"
  gate_ict_transitions "$1"/TARNES.d "$1"/BASSIL.d "$1"/BRAGE.d "$1"/MULAHE.d "$1"/TRANZI.d "$1"/DAVAEO.d "$1"/BELT.d "$1"/KOVERA.d "$1"/RIELTA.d "$1"/SAREVO.d "$1"/SCAR.d "$1"/SLYTHE.d "$1"/TAMOKO.d "$1"/TETHTO.d "$1"/ULCAST.d "$1"/PRISM.d "$1"/ENDER.d "$1"/DELTAN2.d "$1"/WINSKI.d "$1"/ANGELO.d "$1"/CYTHAN.d "$1"/VAI.d "$1"/MIRIAN.d $4
  gate_reactions "$1" "$5"
}

# gate_banters FILE...: Elara's eight BG1 banters (globals ED#ElaraB*, in
# ED#ELARB and the BG1 companions' banter files) must stop in SoD, as her talks
# do: each opening state carries GlobalLT("CHAPTER","GLOBAL",8) and
# Global("SOD_fromimport","GLOBAL",0). ED#ELARB is her banter file in SoD too
# (BDBANTER.2DA), and Imoen is in the party in SoD's prologue.
gate_banters() {
  r=$(perl -0777 -ne '
    while (/^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN/mg) {
      my $t = $1;
      next unless $t =~ /Global\("(ED#ElaraB\w+)","GLOBAL",0\)/i;
      my $g = lc $1; $seen{$g} = 1;
      $bad{$g} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i && $t =~ /Global\("SOD_fromimport","GLOBAL",0\)/i;
    }
    END { print scalar(keys %seen), " ", join(",", sort keys %bad), "\n" }' "$@" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = 8 ] || fail "BG1 banters: found $n of 8 opening states"
  [ -z "$bad" ] || fail "BG1 banters without GlobalLT(\"CHAPTER\",\"GLOBAL\",8) and Global(\"SOD_fromimport\",\"GLOBAL\",0): $bad"
}

# gate_talk_states FILE: the dialogue states of her BG1 talks (ED#ElaraTalk
# odd, 1-15) and of the caravan quest close (ED#E1Close 0) carry both gates in
# their own triggers. The script blocks that start them are gated, but a player
# who clicks her uses her join file directly, and a talk left ready (odd) at
# the end of BG1 would otherwise play in SoD, and on EET (where EET_end merges
# ED#ELARJ into ED#E2J, the join file of SoD, SoA and ToB) later still.
# FILE is the join file that holds them: ED#ELARJ, or ED#E2J after EET_end.
gate_talk_states() {
  [ -f "$1" ] || { fail "BG1 talk states: $1 was not decompiled"; return; }
  r=$(perl -0777 -ne '
    while (/^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN/mg) {
      my $t = $1; my $k;
      if ($t =~ /(?<!!)Global\("ED#ElaraTalk","GLOBAL",(\d+)\)/i && $1 % 2) { $k = "talk$1" }
      elsif ($t =~ /(?<!!)Global\("ED#E1Close","GLOBAL",0\)/i && $t =~ /(?<!!)Global\("ED#E1Hask","GLOBAL",(\d)\)/i) { $k = "close$1" }
      else { next }
      $seen{$k} = 1;
      $bad{$k} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i && $t =~ /Global\("SOD_fromimport","GLOBAL",0\)/i;
    }
    END { print scalar(keys %seen), " ", join(",", sort keys %bad), "\n" }' "$1" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = 11 ] || fail "BG1 talk states: found $n of 11 (8 talks, 3 caravan closes) in $(basename "$1")"
  [ -z "$bad" ] || fail "BG1 talk states without GlobalLT(\"CHAPTER\",\"GLOBAL\",8) and Global(\"SOD_fromimport\",\"GLOBAL\",0): $bad"
}

# gate_flirt FILE: the BG1 flirt track (v0.7.0). Talks 3, 5, 6 and 8 each
# have one flirt reply that increments ED#ElaraFlirt, and each of the four is
# hidden once talk 9 has played (ED#ElaraTalk9 2), whether it reached the
# peak or ended as friendship, and once the track is settled (ED#ElaraFlirtEnd
# not 0).
# FILE is the join file: ED#ELARJ, or ED#E2J after EET_end.
gate_flirt() {
  [ -f "$1" ] || { fail "flirt: $1 was not decompiled"; return; }
  r=$(perl -0777 -ne '
    while (/IF ~([^~]*)~ THEN REPLY [^\n]*?DO ~([^~]*)~/g) {
      my ($t, $a) = ($1, $2);
      next unless $a =~ /IncrementGlobal\("ED#ElaraFlirt","GLOBAL",1\)/i;
      $n++; $bad++ unless $t =~ /(?<!!)Global\("ED#ElaraFlirtEnd","GLOBAL",0\)/i
                       && $t =~ /GlobalLT\("ED#ElaraTalk9","GLOBAL",2\)/i;
    }
    END { printf "%d %d\n", $n, $bad }' "$1" 2>&1)
  n=${r% *}; bad=${r#* }
  [ "$n" = 4 ] || fail "flirt: found $n of 4 flirt replies in $(basename "$1")"
  [ "$bad" = 0 ] || fail "flirt: $bad flirt replies lack Global(\"ED#ElaraFlirtEnd\",\"GLOBAL\",0) or GlobalLT(\"ED#ElaraTalk9\",\"GLOBAL\",2)"
}

# talk9_order FILE.baf: talk 9 (v0.7.0, Chapter 7) goes before a pending
# ordinary talk and before the caravan quest's lead and close. Its start block
# (ED#ElaraTalk9 1 + StartDialog) is the first StartDialog block of the
# script, and every quest start block (it mentions ED#E1Quest or ED#E1Close)
# waits while talk 9 is ready.
talk9_order() {
  [ -f "$1" ] || { fail "talk 9 order: $1 was not decompiled"; return; }
  python3 -I - "$1" <<'EOT' || fail "talk 9 order: start block is not the first StartDialog block, or a quest start block lacks !Global(\"ED#ElaraTalk9\",\"GLOBAL\",1)"
import re, sys
t = open(sys.argv[1], encoding="latin-1").read().lower()
blocks = re.findall(r"^if\n.*?^end", t, re.M | re.S)
starts = [b for b in blocks if "startdialog" in b]
ok = bool(starts) and 'global("ed#elaratalk9","global",1)' in starts[0] and '!global("ed#elaratalk9"' not in starts[0]
for b in starts:
    if ("ed#e1quest" in b or "ed#e1close" in b) and '!global("ed#elaratalk9","global",1)' not in b:
        ok = False
sys.exit(0 if ok else 1)
EOT
}

# gate_talk9 FILE: talk 9's state in the join file (ED#ELARJ, or ED#E2J after
# EET_end) carries both BG1 gates and is checked before every ordinary talk
# state (WEIGHT #-1: with talk 9 and talk 7 or 8 ready, talk 9 plays; the
# decompiler lists states in trigger order unless it prints a WEIGHT), its peak
# is reached only with ED#ElaraFlirt 2 or more, and the peak sets
# ED#ElaraFlirtEnd 1 (confirm) and 2 (friendship).
gate_talk9() {
  [ -f "$1" ] || { fail "talk 9: $1 was not decompiled"; return; }
  python3 -I - "$1" <<'EOT' || fail "talk 9: state, gates, order before the talks, peak condition or ED#ElaraFlirtEnd 1/2 wrong in $(basename "$1")"
import re, sys
t = re.sub(r"\s+", " ", open(sys.argv[1], encoding="latin-1").read())
st = re.findall(r"IF (?:WEIGHT #(-?\d+) (?:/\*.*?\*/ )?)?~([^~]*)~ THEN BEGIN", t)
i9 = [i for i, (w, s) in enumerate(st) if re.search(r'(?<!!)Global\("ED#ElaraTalk9","GLOBAL",1\)', s)]
it = [i for i, (w, s) in enumerate(st) if re.search(r'(?<!!)Global\("ED#ElaraTalk","GLOBAL",\d+\)', s)]
# Evaluation order: by WEIGHT when the decompiler prints them, else as listed.
key = lambda i: (int(st[i][0]) if st[i][0] else 0, i)
ok = len(i9) == 1 and bool(it) and all(key(i9[0]) < key(i) for i in it)
s9 = st[i9[0]][1] if i9 else ""
ok = ok and 'GlobalLT("CHAPTER","GLOBAL",8)' in s9 and 'Global("SOD_fromimport","GLOBAL",0)' in s9
ok = ok and re.search(r'IF ~ ?GlobalGT\("ED#ElaraFlirt","GLOBAL",1\) ?~ THEN', t) is not None
ok = ok and 'SetGlobal("ED#ElaraFlirtEnd","GLOBAL",1)' in t and 'SetGlobal("ED#ElaraFlirtEnd","GLOBAL",2)' in t
sys.exit(0 if ok else 1)
EOT
}

# gate_hask FILE.baf: Corvin Hask's own talk start (ED#HASK.BCS) needs the
# chapter gate too: InParty("ED#ELARA") is also true for the SoA Elara on EET.
gate_hask() {
  gate_blocks "$1" 'StartDialog' "ED#HASK.BCS talk start"
}

# gate_ravine JOIN.d ELARA.baf CAMP.baf HIDEOUT.baf: the first steps of the
# expanded caravan quest (Ravine Road, v0.8.0) and the old flow they must not
# break. JOIN.d is the join file (ED#ELARJ, or ED#E2J after EET_end); CAMP.baf
# and HIDEOUT.baf are the decompiled scripts of the bandit camp (AR1900) and
# Peldvale (AR2400).
#   - Talk 4 ends in the hook in all three of its endings (story, count, move):
#     a transition into a hook state that sets ED#E1Step 1 and opens the
#     journal, offered only in Chapter 3 (CHAPTER below 4, and below 8 with
#     SOD_fromimport 0 as every BG1 state) while ED#E1Quest and ED#E1Step are 0.
#   - The lead talk (the signet) is still given at the camp: its start block in
#     ED#ELARA.BCS and its two entry states never read ED#E1Step, so old saves
#     and skipped steps work as before; the lead has a reply for ED#E1Step 0,
#     1 and 2 or more.
#   - The camp flag block and the Peldvale spawn block never read ED#E1Step.
gate_ravine() {
  for f in "$1" "$2" "$3" "$4"; do
    [ -f "$f" ] || { fail "ravine: $f was not decompiled"; return; }
  done
  python3 -I - "$@" <<'EOT' || FAILED=1
import re, sys
join, elara, camp, hide = sys.argv[1:5]
flat = lambda p: re.sub(r"\s+", " ", re.sub(r"/\*.*?\*/", "", open(p, encoding="latin-1").read(), flags=re.S))
bad = []
def need(ok, msg):
    if not ok: bad.append(msg)

t = flat(join)
# --- the hook at the end of talk 4 -------------------------------------------
hooks = [(m.group(1), m.group(3)) for m in
         re.finditer(r'IF ~([^~]*)~ THEN (?:REPLY #\d+ )?DO ~([^~]*)~ ([^~]*?)(?:GOTO|EXIT)', t)
         if 'SetGlobal("ED#E1Step","GLOBAL",1)' in m.group(2)]
need(len(hooks) == 3, "talk 4 has %d transitions that set ED#E1Step 1 (want 3: story, count, move)" % len(hooks))
atoms = ['GlobalLT("CHAPTER","GLOBAL",4)', 'GlobalLT("CHAPTER","GLOBAL",8)',
         'Global("SOD_fromimport","GLOBAL",0)', 'Global("ED#E1Quest","GLOBAL",0)',
         'Global("ED#E1Step","GLOBAL",0)']
for trig, jr in hooks:
    miss = [a for a in atoms if a not in trig]
    need(not miss, "an ED#E1Step 1 transition lacks %s" % ", ".join(miss))
    need("UNSOLVED_JOURNAL" in jr, "an ED#E1Step 1 transition does not open the journal")
# --- the lead talk is not tied to ED#E1Step ----------------------------------
states = re.split(r'(?=IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/ )?)?~[^~]*~ THEN BEGIN )', t)
lead = [s for s in states if re.match(r'IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/ )?)?~[^~]*~ THEN BEGIN ', s)
        and re.match(r'[^~]*~[^~]*Global\("ED#E1Quest","GLOBAL",0\)[^~]*Global\("ED#E1Camp"', s)]
need(len(lead) == 2, "found %d lead entry states (signet, signet_share), want 2" % len(lead))
for s in lead:
    head = s.split("THEN BEGIN", 1)[0]
    need("ED#E1Step" not in head, "a lead entry state requires ED#E1Step")
    reps = re.findall(r'IF ~([^~]*ED#E1Step[^~]*)~ THEN REPLY', s)
    need(any('Global("ED#E1Step","GLOBAL",0)' in r for r in reps), "a lead entry state has no reply for ED#E1Step 0")
    need(any('Global("ED#E1Step","GLOBAL",1)' in r for r in reps), "a lead entry state has no reply for ED#E1Step 1")
    need(any('GlobalGT("ED#E1Step","GLOBAL",1)' in r for r in reps), "a lead entry state has no reply for ED#E1Step 2 or more")
# --- the scripts of the old flow ---------------------------------------------
def blocks(p):
    return re.findall(r"^IF\n.*?^END", open(p, encoding="latin-1").read(), re.M | re.S)
lb = [b for b in blocks(elara) if "StartDialog" in b and 'Global("ED#E1Quest","GLOBAL",0)' in b and "ED#E1Say" not in b]
need(len(lb) == 1, "ED#ELARA.BCS has %d lead start blocks (ED#E1Quest 0 and StartDialog), want 1" % len(lb))
for b in lb:
    need("ED#E1Step" not in b, "the lead start block requires ED#E1Step")
    need('GlobalGT("CHAPTER","GLOBAL",3)' in b and 'GlobalLT("CHAPTER","GLOBAL",7)' in b and 'GlobalGT("ED#ElaraTalk","GLOBAL",7)' in b,
         "the lead start block lost its gates (talk 4 done, CHAPTER 4-6)")
cb = [b for b in blocks(camp) if "ED#E1Camp" in b]
need(len(cb) >= 1, "the camp script has no ED#E1Camp block")
need(all("ED#E1Step" not in b for b in cb), "the camp flag block requires ED#E1Step")
hb = [b for b in blocks(hide) if 'CreateCreature("ED#HASK"' in b]
need(len(hb) >= 1, "the Peldvale script has no ED#HASK spawn block")
need(all("ED#E1Step" not in b for b in hb), "the Peldvale spawn block requires ED#E1Step")
for m in bad: print("check: ravine: " + m)
sys.exit(1 if bad else 0)
EOT
}

# gate_ravine_fights JOIN.d ELARA.baf CACHE.baf MEET.baf WORLD.baf OVERRIDE_DIR: steps 2
# and 3 of the expanded caravan quest (Ravine Road, v0.8.0).
#   - Each area script (the cache in Lion's Way, AR2700/BG2700; the meeting
#     place at High Hedge, AR3200/BG3200) has a spawn block that needs the
#     step (ED#E1Step 1 / 2), ED#E1Quest 0, CHAPTER below 4 (once the camp is
#     cleared the fights are no longer offered), Elara in the party and the BG1
#     gates, and a latch (ED#E1Spawned1 / 2) it sets itself, so the creatures
#     are created once; and a death block (NumDeadGT on the group's death
#     variable) that advances ED#E1Step and raises the scene (ED#E1Say1 / 2);
#     the cache's gives the order, ED#E1ORD.
#   - Elara has one line at each site: a start block in ED#ELARA.BCS (her party
#     dialogue, IsValidForPartyDialogue, no combat, no enemy in sight, only in
#     the area) and a state in her join file with the BG1 gates. The states
#     open the step's journal entry.
#   - Every journal entry the steps add is erased by the lead talk (the replies
#     of the variant for ED#E1Step 2 or more) and, when Chapter 7 is reached
#     with the lead never given, by a block of ED#ELARA.BCS.
#   - The six creatures are neutral (EA 128), share a death variable per group,
#     and run ED#E1FOE.BCS (neutral until seen, attacked or shouted at).
gate_ravine_fights() {
  for f in "$1" "$2" "$3" "$4" "$5"; do
    [ -f "$f" ] || { fail "ravine fights: $f was not decompiled"; return; }
  done
  python3 -I - "$@" <<'EOT' || FAILED=1
import os, re, struct, sys
join, elara, cache, meet, world, ov = sys.argv[1:7]
raw = lambda p: open(p, encoding="latin-1").read()
flat = lambda p: re.sub(r"\s+", " ", re.sub(r"/\*.*?\*/", "", raw(p), flags=re.S))
bad = []
def need(ok, msg):
    if not ok: bad.append(msg)
def blocks(p):
    return re.findall(r"^IF\n.*?^END", raw(p), re.M | re.S)
def trig(b):
    return b.split("\nTHEN", 1)[0]
GATES = ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)']

def fight(path, name, step, spawned, timer, say, creatures, deadvar, deadtest, nextstep, gives_order):
    sp = [b for b in blocks(path) if "CreateCreature(" in b]
    need(len(sp) == 1, "%s: %d spawn blocks, want 1" % (name, len(sp)))
    for b in sp:
        t = trig(b)
        for a in GATES + ['Global("ED#E1Step","GLOBAL",%d)' % step, 'Global("ED#E1Quest","GLOBAL",0)',
                          'GlobalLT("CHAPTER","GLOBAL",4)', 'InParty("ED#ELARA")',
                          'Global("%s","GLOBAL",0)' % spawned]:
            need(a in t, "%s: the spawn block lacks %s" % (name, a))
        need('SetGlobal("%s","GLOBAL",1)' % spawned in b, "%s: the spawn block does not set %s" % (name, spawned))
        need('SetGlobalTimer("%s","GLOBAL"' % timer in b, "%s: the spawn block does not start %s" % (name, timer))
        got = sorted(re.findall(r'CreateCreature\("([^"]+)"', b))
        need(got == sorted(creatures), "%s: creates %s, want %s" % (name, got, sorted(creatures)))
    de = [b for b in blocks(path) if 'SetGlobal("ED#E1Step","GLOBAL",%d)' % nextstep in b]
    need(len(de) == 1, "%s: %d blocks set ED#E1Step %d, want 1" % (name, len(de), nextstep))
    for b in de:
        t = trig(b)
        for a in GATES + ['Global("ED#E1Step","GLOBAL",%d)' % step, 'Global("ED#E1Quest","GLOBAL",0)',
                          'Global("%s","GLOBAL",1)' % spawned, 'GlobalTimerExpired("%s","GLOBAL")' % timer] + deadtest:
            need(a in t, "%s: the death block lacks %s" % (name, a))
        need('SetGlobal("%s","GLOBAL",1)' % say in b, "%s: the death block does not raise %s" % (name, say))
        need(('GiveItemCreate("ED#E1ORD"' in b) == gives_order, "%s: the order is %s" % (name, "missing" if gives_order else "given here"))
fight(cache, "cache", 1, "ED#E1Spawned1", "ED#E1Tm1", "ED#E1Say1",
      ["ED#E1SCM"] * 3 + ["ED#E1SCA"] * 2 + ["ED#E1LFT"], "ED#E1SCV",
      ['NumDeadGT("ED#E1SCV",5)', '!Exists("ED#E1SCV")', 'OR(2)'], 2, True)
fight(meet, "meeting place", 2, "ED#E1Spawned2", "ED#E1Tm2", "ED#E1Say2",
      ["ED#E1SUB"] + ["ED#E1TSM"] * 2 + ["ED#E1TSA"] * 2, "ED#E1SCT",
      ['Dead("ED#E1SUB")', '!Exists("ED#E1SUB")', 'NumDeadGT("ED#E1SCT",3)', '!Exists("ED#E1SCT")', 'OR(2)'], 3, False)

# --- Elara's start blocks and the chapter-7 clean-up ----------------------------
eb = blocks(elara)
steps = []
for say, area in (("ED#E1Say1", "2700"), ("ED#E1Say2", "3200")):
    sb = [b for b in eb if 'Global("%s","GLOBAL",1)' % say in b and "StartDialog" in b]
    need(len(sb) == 1, "ED#ELARA.BCS has %d start blocks for %s, want 1" % (len(sb), say))
    for b in sb:
        t = trig(b)
        for a in GATES + ['InParty(Myself)', 'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)',
                          'CombatCounter(0)', '!See([ENEMY])']:
            need(a in t, "the %s start block lacks %s" % (say, a))
        need(re.search(r'AreaCheck\("(AR|BG)%s"\)' % area, t) is not None, "the %s start block has no AreaCheck of %s" % (say, area))

# --- Elara's states in the join file ---------------------------------------------
t = flat(join)
states = re.split(r'(?=IF (?:WEIGHT #-?\d+ )?~[^~]*~ THEN BEGIN )', t)
journals = []
for say in ("ED#E1Say1", "ED#E1Say2"):
    ss = [s for s in states if re.match(r'IF (?:WEIGHT #-?\d+ )?~[^~]*Global\("%s","GLOBAL",1\)[^~]*~ THEN BEGIN ' % say, s)]
    need(len(ss) == 1, "the join file has %d states for %s, want 1" % (len(ss), say))
    for s in ss:
        head = s.split("THEN BEGIN", 1)[0]
        for a in GATES:
            need(a in head, "the %s state lacks %s" % (say, a))
    # The decompiler splits "SAY @a = @b = @c" into one state per line, so the
    # replies are found in the whole file: those that clear the global.
    reps = re.findall(r'THEN REPLY #\d+ DO ~([^~]*SetGlobal\("%s","GLOBAL",0\)[^~]*)~ UNSOLVED_JOURNAL #(\d+)' % say, t)
    reps = [(a, j) for a, j in reps if "ED#E1Quest" not in a]  # the lead talk clears the globals too
    need(len(reps) >= 2, "%s is cleared by %d replies that open a journal entry, want 2 or more" % (say, len(reps)))
    journals += [j for act, j in reps]
journals = sorted(set(journals))
need(len(journals) == 2, "the two scenes open %d different journal entries, want 2" % len(journals))
hook = set(re.findall(r'SetGlobal\("ED#E1Step","GLOBAL",1\) ?~ UNSOLVED_JOURNAL #(\d+)', t))
need(len(hook) == 1, "the hook has %d journal entries, want 1" % len(hook))
# The lead talk: every reply that gives it erases the hook entry (variants for
# ED#E1Step 1 and 2+) and the step entries (variant 2+).
lead = re.findall(r'THEN REPLY #\d+ DO ~([^~]*SetGlobal\("ED#E1Quest","GLOBAL",1\)[^~]*)~ UNSOLVED_JOURNAL', t)
need(len(lead) == 9, "the lead talk has %d replies that give it, want 9 (3 variants x 3)" % len(lead))
for j in journals:
    n = sum(1 for a in lead if "EraseJournalEntry(%s)" % j in a)
    need(n == 3, "the lead variant for ED#E1Step 2+ erases journal entry %s in %d replies, want 3" % (j, n))
for j in hook:
    n = sum(1 for a in lead if "EraseJournalEntry(%s)" % j in a)
    need(n == 6, "the lead talk erases the hook entry in %d replies, want 6" % n)
# Chapter 7 reached with the lead never given: the world script (it runs with
# or without Elara) erases the hook and the step entries, once, in SoD too.
cl = [b for b in blocks(world) if 'Global("ED#E1Erased","GLOBAL",0)' in b]
need(len(cl) == 1, "the world script has %d chapter-7 journal clean-up blocks, want 1" % len(cl))
need(not [b for b in eb if "EraseJournalEntry" in b], "ED#ELARA.BCS still erases journal entries (it runs only while she is loaded)")
for b in cl:
    for a in ['GlobalGT("CHAPTER","GLOBAL",6)', 'Global("ED#E1Quest","GLOBAL",0)', 'GlobalGT("ED#E1Step","GLOBAL",0)']:
        need(a in trig(b), "the clean-up block lacks %s" % a)
    need("InParty" not in b, "the clean-up block needs Elara")
    need('SetGlobal("ED#E1Erased","GLOBAL",1)' in b, "the clean-up block does not latch ED#E1Erased")
    for j in list(hook) + journals:
        need("EraseJournalEntry(%s)" % j in b, "the clean-up block does not erase journal entry %s" % j)

# Stale scenes: the scene starts only with the quest not given (ED#E1Quest 0), the
# lead talk, the chapter-7 clean-up and the next step clear the globals.
for say in ("ED#E1Say1", "ED#E1Say2"):
    for b in [b for b in eb if 'Global("%s","GLOBAL",1)' % say in b and "StartDialog" in b]:
        need('Global("ED#E1Quest","GLOBAL",0)' in trig(b), "the %s start block lacks ED#E1Quest 0" % say)
    for s_ in [s_ for s_ in states if re.match(r'IF (?:WEIGHT #-?\d+ )?~[^~]*Global\("%s","GLOBAL",1\)[^~]*~ THEN BEGIN ' % say, s_)]:
        head = s_.split("THEN BEGIN", 1)[0]
        need('Global("ED#E1Quest","GLOBAL",0)' in head, "the %s state lacks ED#E1Quest 0" % say)
        need(re.search(r'AreaCheck\("(AR|BG)%s"\)' % ("2700" if say == "ED#E1Say1" else "3200"), head) is not None, "the %s state has no AreaCheck of its area" % say)
    n = sum(1 for a in lead if 'SetGlobal("%s","GLOBAL",0)' % say in a)
    need(n == 9, "the lead talk clears %s in %d replies, want 9" % (say, n))
    need('SetGlobal("%s","GLOBAL",0)' % say in cl[0], "the chapter-7 clean-up block does not clear %s" % say)
mb = [b for b in blocks(meet) if 'SetGlobal("ED#E1Step","GLOBAL",3)' in b]
need(len(mb) == 1 and 'SetGlobal("ED#E1Say1","GLOBAL",0)' in mb[0], "the High Hedge win does not clear ED#E1Say1")
# One latched clean-up for chapter 8 and later: the lead's entry (never closed) and the Athkatla thread.
c8 = [b for b in blocks(world) if 'Global("ED#E1Cleaned","GLOBAL",0)' in b]
need(len(c8) == 1, "the world script has %d chapter-8 clean-up blocks, want 1" % len(c8))
for b in c8:
    t = re.sub(r"\s+", " ", trig(b))
    need('GlobalGT("CHAPTER","GLOBAL",7)' in t, "the chapter-8 clean-up lacks GlobalGT(CHAPTER,7)")
    need('Global("ED#E1Quest","GLOBAL",1)' in t and all('Global("ED#E1Athkatla","GLOBAL",%d)' % i in t for i in (1, 2, 3)), "the chapter-8 clean-up does not cover ED#E1Quest 1 and ED#E1Athkatla 1-3")
    need('Global("ED#E1Athkatla","GLOBAL",4)' not in t, "the chapter-8 clean-up erases the finished thread")
    need('SetGlobal("ED#E1Cleaned","GLOBAL",1)' in b, "the chapter-8 clean-up does not latch ED#E1Cleaned")
    need("InParty" not in b, "the chapter-8 clean-up needs Elara")
    need(len(set(re.findall(r'EraseJournalEntry\([#@]?(\d+)\)', b))) == 5, "the chapter-8 clean-up erases %d entries, want 5 (@520, @5470-@5472, @5475)" % len(set(re.findall(r'EraseJournalEntry\([#@]?(\d+)\)', b))))

# --- The creatures -----------------------------------------------------------------
def cre(name):
    for f in os.listdir(ov):
        if f.upper() == name + ".CRE": return open(os.path.join(ov, f), "rb").read()
def cstr(d, o, n): return d[o:o + n].split(b"\0", 1)[0].decode("latin-1")
want = {  # name: (level, HP, XP, death variable)
    "ED#E1SCM": (3, 22, 65, "ED#E1SCV"), "ED#E1SCA": (3, 22, 65, "ED#E1SCV"), "ED#E1LFT": (5, 40, 175, "ED#E1SCV"),
    "ED#E1SUB": (5, 45, 650, "ED#E1SUB"), "ED#E1TSM": (4, 30, 120, "ED#E1SCT"), "ED#E1TSA": (4, 30, 120, "ED#E1SCT"),
}
for n, (lvl, hp, xp, var) in want.items():
    d = cre(n)
    if d is None:
        need(False, "override/%s.CRE is missing" % n); continue
    got = (d[0x234], struct.unpack_from("<H", d, 0x26)[0], struct.unpack_from("<i", d, 0x14)[0], cstr(d, 0x280, 32))
    need(got == (lvl, hp, xp, var), "%s: level/HP/XP/death variable %s, want %s" % (n, got, (lvl, hp, xp, var)))
    need(d[0x270] == 128, "%s is not created NEUTRAL (EA %d)" % (n, d[0x270]))
    need(cstr(d, 0x248, 8) == "ED#E1FOE", "%s: override script is %r, want ED#E1FOE" % (n, cstr(d, 0x248, 8)))
    need(cstr(d, 0x268, 8) == "WDARSGT", "%s: default script is %r, want WDARSGT" % (n, cstr(d, 0x268, 8)))
need(any(f.upper() == "ED#E1ORD.ITM" for f in os.listdir(ov)), "override/ED#E1ORD.ITM is missing")
for m in bad: print("check: ravine fights: " + m)
sys.exit(1 if bad else 0)
EOT
}

# gate_peldvale JOIN.d ELARA.baf HIDE.baf HASKM.baf OVERRIDE_DIR: the bigger
# Peldvale fight (Ravine Road, v0.8.0).
#   - The Peldvale script creates two more archers (ED#HASKB) on the rim of the
#     high ground and, in one block that fires once (ED#E1Reinf), three more
#     men (ED#HASKR) at the north entry when the fight starts (the outcome is
#     set, or Hask or his men are hostile). Both groups share the death
#     variable ED#HASKR; ED#HASKM keeps counting the first four.
#   - Every close (the two start blocks of ED#ELARA.BCS and the three close
#     states) needs the first four dead and the new group dead or gone
#     (NumDeadGT or !Exists, so a missing man cannot block it), after the
#     reinforcements were created, and gives 2500 XP.
#   - The outcomes and the fallback of Hask's dialogue are unchanged: the
#     Dead("ED#HASK") blocks still set ED#E1Hask 1 and ED#E1HaskMute 1.
#   - The new men are copies of the old: level 4, 30 HP, 120 XP, ED#HASKM.BCS as
#     override script; the archers neutral, the reinforcements hostile.
gate_peldvale() {
  for f in "$1" "$2" "$3" "$4"; do
    [ -f "$f" ] || { fail "peldvale: $f was not decompiled"; return; }
  done
  python3 -I - "$@" <<'EOT' || FAILED=1
import os, re, struct, sys
join, elara, hide, haskm, ov = sys.argv[1:6]
raw = lambda p: open(p, encoding="latin-1").read()
flat = lambda p: re.sub(r"\s+", " ", re.sub(r"/\*.*?\*/", "", raw(p), flags=re.S))
bad = []
def need(ok, msg):
    if not ok: bad.append(msg)
def blocks(p):
    return re.findall(r"^IF\n.*?^END", raw(p), re.M | re.S)
def trig(b):
    return b.split("\nTHEN", 1)[0]
GATES = ['GlobalLT("CHAPTER","GLOBAL",8)']
RIM = {"[1592.1578]", "[1768.1650]", "[2184.1650]", "[2632.1386]"}
ENTRY = {"[1800.170]", "[1880.170]", "[1840.230]", "[1920.230]"}
DEAD = ['NumDeadGT("ED#HASKM",3)']
NEW = r'OR\(2\) NumDeadGT\("ED#HASKR",4\) !Exists\("ED#HASKR"\)'
RF = r'OR\(2\) Global\("ED#E1Reinf","GLOBAL",2\) Global\("ED#E1Reinf","GLOBAL",3\)'

# --- the Peldvale script --------------------------------------------------------
hb = blocks(hide)
sp = [b for b in hb if 'CreateCreature("ED#HASK"' in b]
need(len(sp) == 1, "the Peldvale script has %d Hask spawn blocks, want 1" % len(sp))
for b in sp:
    arch = re.findall(r'CreateCreature\("ED#HASKB",(\[\d+\.\d+\])', b)
    need(len(arch) == 2 and len(set(arch)) == 2 and set(arch) <= RIM, "the spawn block creates the rim archers at %s, want two different of %s" % (arch, sorted(RIM)))
    need(len(re.findall(r'CreateCreature\("ED#HASK[MA]"', b)) == 4, "the spawn block lost the four first men")
re_ = [b for b in hb if 'CreateCreature("ED#HASKR"' in b]
need(len(re_) == 1, "the Peldvale script has %d reinforcement blocks, want 1" % len(re_))
for b in re_:
    t = trig(b)
    for a in GATES + ['Global("ED#E1Spawned","GLOBAL",1)', 'Global("ED#E1Reinf","GLOBAL",0)']:
        need(a in t, "the reinforcement block lacks %s" % a)
    need('SetGlobal("ED#E1Reinf","GLOBAL",1)' in b, "the reinforcement block does not set ED#E1Reinf")
    need('GlobalGT("ED#E1Hask","GLOBAL",0)' in t, "the reinforcement block does not start on ED#E1Hask > 0")
    need('Allegiance("ED#HASKM",ENEMY)' in t, "the reinforcement block does not start when his men are hostile")
    need("ED#E1Step" not in b, "the reinforcement block requires ED#E1Step")
    need('NumDeadLT("ED#HASKM",4)' in t, "the reinforcement block does not wait for NumDeadLT(ED#HASKM,4) (old save with the men dead)")
    pts = re.findall(r'CreateCreature\("ED#HASKR",(\[\d+\.\d+\])', b)
    need(len(pts) == 3 and len(set(pts)) == 3 and set(pts) <= ENTRY, "the reinforcements are at %s, want three different of %s" % (pts, sorted(ENTRY)))
# ED#E1Reinf 3: only the Peldvale script (it runs in AR2400 alone) looks at the new group.
r3 = [b for b in hb if 'SetGlobal("ED#E1Reinf","GLOBAL",3)' in b]
need(len(r3) == 1, "the Peldvale script has %d blocks that set ED#E1Reinf 3, want 1" % len(r3))
for b in r3:
    t = re.sub(r"\s+", " ", trig(b))
    need('Global("ED#E1Reinf","GLOBAL",1)' in t and re.search(NEW, t) is not None, "the ED#E1Reinf 3 block lacks Global(ED#E1Reinf,1) and OR(2) NumDeadGT(ED#HASKR,4) !Exists(ED#HASKR)")
th = flat(hide)
need(len(re.findall(r'Dead\("ED#HASK"\) Global\("ED#E1Hask","GLOBAL",0\) THEN RESPONSE #100 SetGlobal\("ED#E1Hask","GLOBAL",1\) SetGlobal\("ED#E1HaskMute","GLOBAL",1\)', th)) == 1
     or len(re.findall(r'SetGlobal\("ED#E1HaskMute","GLOBAL",1\)', raw(hide))) == 1, "the Dead(ED#HASK) fallback (ED#E1Hask 1, ED#E1HaskMute 1) changed")
need(len(re.findall(r'SetGlobal\("ED#E1Hask","GLOBAL",1\)', raw(hide))) == 2, "the Peldvale script does not set ED#E1Hask 1 exactly twice (fallback and late kill)")
need(len(re.findall(r'SetGlobal\("ED#E1Hask","GLOBAL",[023]\)', raw(hide))) == 0, "the Peldvale script sets another ED#E1Hask outcome")

# --- the closes -------------------------------------------------------------------
cb = [b for b in blocks(elara) if "StartDialog" in b and "NumDeadGT(\"ED#HASKM\",3)" in b]
need(len(cb) == 2, "ED#ELARA.BCS has %d close start blocks, want 2" % len(cb))
for b in cb:
    t = re.sub(r"\s+", " ", trig(b))
    need(re.search(RF, t) is not None, "a close start block lacks OR(2) Global(ED#E1Reinf,2) Global(ED#E1Reinf,3)")
    need("ED#HASKR" not in t and 'GlobalGT("ED#E1Reinf"' not in t, "a close start block looks at ED#HASKR (true in every other area) or uses GlobalGT(ED#E1Reinf)")
    need('Global("ED#E1Close","GLOBAL",0)' in t, "a close start block lost ED#E1Close 0")
t = flat(join)
cs = [h for h in re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN ', t) if 'Global("ED#E1Close","GLOBAL",0)' in h]
need(len(cs) == 3, "the join file has %d close states, want 3" % len(cs))
for h in cs:
    need(re.search(RF, h) is not None, "a close state lacks OR(2) Global(ED#E1Reinf,2) Global(ED#E1Reinf,3)")
    need("ED#HASKR" not in h and 'GlobalGT("ED#E1Reinf"' not in h, "a close state looks at ED#HASKR (true in every other area) or uses GlobalGT(ED#E1Reinf)")
    need('NumDeadGT("ED#HASKM",3)' in h, "a close state lost NumDeadGT(ED#HASKM,3)")
xp = re.findall(r'AddexperienceParty\((\d+)\)', t)
# On EET the join file also holds the SoA and ToB talks (other amounts).
need(xp.count("2500") == 4 and "1500" not in xp, "the close gives XP %s, want four times 2500 and no 1500" % xp)

# --- the men ----------------------------------------------------------------------
def cre(name):
    for f in os.listdir(ov):
        if f.upper() == name + ".CRE": return open(os.path.join(ov, f), "rb").read()
def cstr(d, o, n): return d[o:o + n].split(b"\0", 1)[0].decode("latin-1")
for n, ea in (("ED#HASKM", 128), ("ED#HASKA", 128), ("ED#HASKB", 128), ("ED#HASKR", 255)):
    d = cre(n)
    if d is None:
        need(False, "override/%s.CRE is missing" % n); continue
    var = "ED#HASKM" if n in ("ED#HASKM", "ED#HASKA") else "ED#HASKR"
    got = (d[0x234], struct.unpack_from("<H", d, 0x26)[0], struct.unpack_from("<i", d, 0x14)[0], cstr(d, 0x280, 32), d[0x270], cstr(d, 0x248, 8))
    need(got == (4, 30, 120, var, ea, "ED#HASKM"), "%s: level/HP/XP/death variable/EA/script %s, want %s" % (n, got, (4, 30, 120, var, ea, "ED#HASKM")))
# --- the men come at the party ------------------------------------------------------
need(re.search(r'Allegiance\(Myself,ENEMY\)[^\n]*\n(?:  [^\n]*\n)*?THEN\n(?:  [^\n]*\n)*?    MoveToObject\(NearestEnemyOf\(Myself\)\)', raw(haskm)) is not None,
     "ED#HASKM.BCS has no hostile block that moves toward the nearest enemy")
for m in bad: print("check: peldvale: " + m)
sys.exit(1 if bad else 0)
EOT
}

# gate_athkatla JOIN.d ELARA.baf HIDE.baf CITY.baf WORLD.baf OUT_DIR OVERRIDE_DIR: step 6 of the
# expanded caravan quest, the man from Athkatla (Ravine Road, v0.8.0). OUT_DIR holds the decompiled
# ED#E1L1/L2/L3.d, ED#E1MLD.d, ED#E1WID.d and ED#E1WID/MLD/MER.baf.
#   ED#E1Athkatla  0 none, 1 started, 2 hideout known, 3 mercenaries dead, 4 widow done.
#   - Start: Elara's start block (ED#ELARA.BCS) and her state (join file) need only ED#E1Close 1,
#     CHAPTER above 4, Elara in the party and the BG1 gates; the state sets 1 and opens the journal.
#   - Leads: three dialogues, each with a spawn block in ED#ELARA.BCS (at 1, Elara in the party, area
#     check, a latch). Two set 2 (and open a journal entry), the third (the dead end) sets nothing.
#   - Hideout (the area script of BG0118): spawns only at 2 (latch, timer), six men; the death block
#     (leader and group dead or gone) sets 3 and raises ED#E1Say3 (Elara's note scene, ED#ELARA.BCS).
#   - Widow (the area script of BG0100): spawns only at 3 at [1896.1194]; her dialogue has two
#     answers: return the ring (ED#E1Ring 1, reputation +1, more gold, ED#WARD) and keep it (ED#E1Ring 0,
#     less gold, ED#WARD); both set 4 and close the journal. Widow dead: the world script erases the
#     entries and the quest ends at 3.
#   - ED#WARD.ITM: a Medium Shield +1 (AC 2) with +1 AC vs. missile, usable by anyone, the seven names
#     in its description.
#   - The old-save fallback and the close gates (ED#E1Reinf above 0) from the Peldvale task.
gate_athkatla() {
  for f in "$1" "$2" "$3" "$4" "$5" "$6/ED#E1L1.d" "$6/ED#E1L2.d" "$6/ED#E1L3.d" "$6/ED#E1MLD.d" "$6/ED#E1WID.d" "$6/ED#E1WID.baf" "$6/ED#E1MLD.baf" "$6/ED#E1MER.baf"; do
    [ -f "$f" ] || { fail "athkatla: $f was not decompiled"; return; }
  done
  python3 -I - "$@" <<'EOT' || FAILED=1
import os, re, struct, sys
join, elara, hide, city, world, out, ov = sys.argv[1:8]
raw = lambda p: open(p, encoding="latin-1").read()
nocom = lambda s: re.sub(r"/\*.*?\*/", "", s, flags=re.S)
flat = lambda p: re.sub(r"\s+", " ", nocom(raw(p)))
bad = []
def need(ok, msg):
    if not ok: bad.append(msg)
def blocks(p):
    return re.findall(r"^IF\n.*?^END", raw(p), re.M | re.S)
def trig(b):
    return b.split("\nTHEN", 1)[0]
GATES = ['GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)']
SAFE = ['IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)', 'CombatCounter(0)', '!See([ENEMY])']
def states(p):
    return re.split(r'(?=IF (?:WEIGHT #-?\d+ )?~[^~]*~ THEN BEGIN )', flat(p))

# --- Elara's script: start, leads, note scene, old-save fallback ----------------------
eb = blocks(elara)
sb = [b for b in eb if "StartDialog" in b and 'Global("ED#E1Athkatla","GLOBAL",0)' in b]
need(len(sb) == 1, "ED#ELARA.BCS has %d epilogue start blocks (ED#E1Athkatla 0 and StartDialog), want 1" % len(sb))
for b in sb:
    t = trig(b)
    for a in GATES + SAFE + ['InParty(Myself)', 'Global("ED#E1Close","GLOBAL",1)', 'GlobalGT("CHAPTER","GLOBAL",4)']:
        need(a in t, "the epilogue start block lacks %s" % a)
    for a in ("ED#E1Quest", "ED#E1Hask", "ED#E1Step", "ED#E1Ring", "ED#E1Reinf"):
        need(a not in t, "the epilogue start block requires %s" % a)
leads = {"ED#E1L1": "0702", "ED#E1L2": "1215", "ED#E1L3": "0133"}
latches = set()
for cre, area in leads.items():
    lb = [b for b in eb if 'CreateCreature("%s"' % cre in b]
    need(len(lb) == 1, "ED#ELARA.BCS has %d blocks that create %s, want 1" % (len(lb), cre))
    for b in lb:
        t = trig(b)
        for a in GATES + ['InParty(Myself)', 'Global("ED#E1Athkatla","GLOBAL",1)']:
            need(a in t, "the %s spawn block lacks %s" % (cre, a))
        need(re.search(r'AreaCheck\("(AR|BG)%s"\)' % area, t) is not None, "the %s spawn block has no AreaCheck of %s" % (cre, area))
        m = re.search(r'Global\("(ED#E1\w+)","GLOBAL",0\)', t)
        need(m is not None and ('SetGlobal("%s","GLOBAL",1)' % m.group(1)) in b, "the %s spawn block has no latch it sets itself" % cre)
        if m: latches.add(m.group(1))
need(len(latches) == 3, "the three lead spawn blocks use %d different latches, want 3" % len(latches))
nb = [b for b in eb if 'Global("ED#E1Say3","GLOBAL",1)' in b and "StartDialog" in b]
need(len(nb) == 1, "ED#ELARA.BCS has %d start blocks for ED#E1Say3, want 1" % len(nb))
for b in nb:
    t = trig(b)
    for a in GATES + SAFE + ['InParty(Myself)', 'Global("ED#E1Athkatla","GLOBAL",3)']:
        need(a in t, "the ED#E1Say3 start block lacks %s" % a)
    need(re.search(r'AreaCheck\("(AR|BG)0118"\)', t) is not None, "the ED#E1Say3 start block has no AreaCheck of 0118")
rb = [b for b in eb if 'SetGlobal("ED#E1Recall","GLOBAL",1)' in b]
need(len(rb) == 2, "ED#ELARA.BCS has %d blocks that raise ED#E1Recall, want 2 (both leads dead, timer)" % len(rb))
need(sum(1 for b in rb if 'Dead("ED#E1L1")' in b and 'Dead("ED#E1L2")' in b) == 1, "no ED#E1Recall block for both right leads dead")
need(sum(1 for b in rb if 'GlobalTimerExpired("ED#E1Tm7","GLOBAL")' in b) == 1, "no ED#E1Recall block for the ED#E1Tm7 timer")
for b in rb:
    for a in GATES + ['InParty(Myself)', 'Global("ED#E1Athkatla","GLOBAL",1)', 'Global("ED#E1Recall","GLOBAL",0)']:
        need(a in trig(b), "an ED#E1Recall block lacks %s" % a)
rs = [b for b in eb if "StartDialog" in b and 'Global("ED#E1Recall","GLOBAL",1)' in b]
need(len(rs) == 1, "ED#ELARA.BCS has %d start blocks for ED#E1Recall, want 1" % len(rs))
for b in rs:
    for a in GATES + SAFE + ['InParty(Myself)', 'Global("ED#E1Athkatla","GLOBAL",1)']:
        need(a in trig(b), "the ED#E1Recall start block lacks %s" % a)
fb = [b for b in eb if 'SetGlobal("ED#E1Reinf","GLOBAL",2)' in b]
need(len(fb) == 1, "ED#ELARA.BCS has %d old-save fallback blocks (ED#E1Reinf 2), want 1" % len(fb))
for b in fb:
    t = trig(b)
    for a in ['Global("ED#E1Reinf","GLOBAL",0)', 'NumDeadGT("ED#HASKM",3)', 'InParty(Myself)'] + GATES:
        need(a in t, "the old-save fallback lacks %s" % a)
cl = [b for b in eb if "StartDialog" in b and 'NumDeadGT("ED#HASKM",3)' in b]
need(len(cl) == 2, "ED#ELARA.BCS has %d close start blocks, want 2" % len(cl))
for b in cl:
    need(re.search(r'OR\(2\) Global\("ED#E1Reinf","GLOBAL",2\) Global\("ED#E1Reinf","GLOBAL",3\)', re.sub(r"\s+", " ", trig(b))) is not None, "a close start block does not use OR(2) Global(ED#E1Reinf,2) Global(ED#E1Reinf,3)")

# --- Elara's states in the join file -----------------------------------------------------
t = flat(join)
ss = [s for s in states(join) if re.match(r'IF (?:WEIGHT #-?\d+ )?~[^~]*Global\("ED#E1Athkatla","GLOBAL",0\)[^~]*~ THEN BEGIN ', s)]
need(len(ss) == 1, "the join file has %d epilogue start states, want 1" % len(ss))
for s in ss:
    head = s.split("THEN BEGIN", 1)[0]
    for a in GATES + ['Global("ED#E1Close","GLOBAL",1)', 'GlobalGT("CHAPTER","GLOBAL",4)']:
        need(a in head, "the epilogue start state lacks %s" % a)
reps = re.findall(r'THEN REPLY #\d+ DO ~([^~]*SetGlobal\("ED#E1Athkatla","GLOBAL",1\)[^~]*)~ UNSOLVED_JOURNAL #(\d+)', t)
need(len(reps) == 2 and len({j for a, j in reps}) == 1, "the start state has %d replies that set ED#E1Athkatla 1 and open one journal entry, want 2" % len(reps))
jstart = reps[0][1] if reps else None
need(len(re.findall(r'SetGlobal\("ED#E1Athkatla","GLOBAL",1\)[^~]*SetGlobalTimer\("ED#E1Tm7"', t)) == 2, "the start replies do not both start the ED#E1Tm7 timer")
need(len(re.findall(r'SetGlobal\("ED#E1Athkatla","GLOBAL",1\)', t)) == 2, "ED#E1Athkatla is set to 1 in %d places, want 2 (the two replies)" % len(re.findall(r'SetGlobal\("ED#E1Athkatla","GLOBAL",1\)', t)))
nr = re.findall(r'THEN REPLY #\d+ DO ~([^~]*SetGlobal\("ED#E1Say3","GLOBAL",0\)[^~]*)~ UNSOLVED_JOURNAL #(\d+)', t)
need(len(nr) == 2 and len({j for a, j in nr}) == 1, "the note scene has %d replies that clear ED#E1Say3 and open a journal entry, want 2" % len(nr))
need(any('Global("ED#E1Say3","GLOBAL",1)' in h for h in re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN ', t)), "no state of the join file starts on ED#E1Say3 1")
for h in re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*Global\("ED#E1Say3","GLOBAL",1\)[^~]*)~ THEN BEGIN ', t):
    for a in GATES: need(a in h, "the note scene state lacks %s" % a)
jnote = nr[0][1] if nr else None
rr = re.findall(r'THEN REPLY #\d+ DO ~([^~]*SetGlobal\("ED#E1Recall","GLOBAL",0\)[^~]*)~ UNSOLVED_JOURNAL #(\d+)', t)
need(len(rr) == 2 and all('SetGlobal("ED#E1Athkatla","GLOBAL",2)' in a and "EraseJournalEntry(%s)" % jstart in a for a, j in rr), "the recall state (ED#E1Recall) has %d replies that set ED#E1Athkatla 2 and replace the start entry, want 2" % len(rr))
need(len({j for a, j in rr}) == 1, "the recall replies open different journal entries")
for h in re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*Global\("ED#E1Say3","GLOBAL",1\)[^~]*)~ THEN BEGIN ', t):
    need('Global("ED#E1Athkatla","GLOBAL",3)' in h, "the note scene state lacks ED#E1Athkatla 3")
cs = [h for h in re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN ', t) if 'Global("ED#E1Close","GLOBAL",0)' in h]
need(len(cs) == 3 and all(re.search(r'OR\(2\) Global\("ED#E1Reinf","GLOBAL",2\) Global\("ED#E1Reinf","GLOBAL",3\)', h) for h in cs), "the three close states do not use OR(2) Global(ED#E1Reinf,2) Global(ED#E1Reinf,3)")

# --- The leads ------------------------------------------------------------------------------
jhide = set()
for n, right in (("ED#E1L1", True), ("ED#E1L2", True), ("ED#E1L3", False)):
    p = "%s/%s.d" % (out, n)
    tt = flat(p)
    sets = re.findall(r'SetGlobal\("ED#E1Athkatla","GLOBAL",(\d+)\)', tt)
    if right:
        need(sets == ["2"], "%s sets ED#E1Athkatla %s, want one 2" % (n, sets))
        r = re.findall(r'THEN REPLY #\d+ DO ~([^~]*SetGlobal\("ED#E1Athkatla","GLOBAL",2\)[^~]*)~ UNSOLVED_JOURNAL #(\d+)', tt)
        need(len(r) == 1, "%s has %d replies that set 2 and open a journal entry, want 1" % (n, len(r)))
        for a, j in r:
            jhide.add(j)
            if jstart: need("EraseJournalEntry(%s)" % jstart in a, "%s does not erase the start entry" % n)
    else:
        need(sets == [], "the dead end %s sets ED#E1Athkatla %s, want nothing" % (n, sets))
        need("JOURNAL" not in tt and "ReputationInc" not in tt and "GiveItem" not in tt and "SetGlobal" not in tt, "the dead end %s changes the game" % n)
    heads = re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN ', tt)
    need(any("ED#E1Athkatla" in h for h in heads), "no state of %s looks at ED#E1Athkatla" % n)
need(len(jhide) == 1, "the two right leads open %d different journal entries, want 1" % len(jhide))
jhide = next(iter(jhide), None)

# --- The hideout ------------------------------------------------------------------------------
hb = blocks(hide)
sp = [b for b in hb if "CreateCreature(" in b]
need(len(sp) == 1, "the hideout script has %d spawn blocks, want 1" % len(sp))
POINTS = {"[450.300]", "[350.270]", "[520.270]", "[340.345]", "[400.235]", "[520.320]"}
for b in sp:
    t = trig(b)
    for a in GATES + ['Global("ED#E1Athkatla","GLOBAL",2)', 'Global("ED#E1Spawned6","GLOBAL",0)']:
        need(a in t, "the hideout spawn block lacks %s" % a)
    need('SetGlobal("ED#E1Spawned6","GLOBAL",1)' in b, "the hideout spawn block does not set ED#E1Spawned6")
    need('SetGlobalTimer("ED#E1Tm6","GLOBAL"' in b, "the hideout spawn block does not start ED#E1Tm6")
    got = sorted(re.findall(r'CreateCreature\("([^"]+)"', b))
    need(got == sorted(["ED#E1MLD"] + ["ED#E1MER"] * 3 + ["ED#E1MEA"] * 2), "the hideout spawn block creates %s" % got)
    pts = re.findall(r'CreateCreature\("[^"]+",(\[\d+\.\d+\])', b)
    need(len(set(pts)) == 6 and set(pts) <= POINTS, "the hideout points are %s, want six different of %s" % (pts, sorted(POINTS)))
db = [b for b in hb if 'SetGlobal("ED#E1Athkatla","GLOBAL",3)' in b]
need(len(db) == 2 and len(re.findall(r'SetGlobal\("ED#E1Athkatla"', raw(hide))) == 2, "the hideout script has %d blocks that set ED#E1Athkatla (want two, to 3: Elara there, Elara dead or away)" % len(db))
dsay = [b for b in db if 'SetGlobal("ED#E1Say3","GLOBAL",1)' in b]
dnone = [b for b in db if b not in dsay]
need(len(dsay) == 1 and len(dnone) == 1, "the hideout script has %d blocks that raise ED#E1Say3 and %d that do not, want 1 and 1" % (len(dsay), len(dnone)))
jneutral = None
for b in dsay:
    need('InParty("ED#ELARA")' in trig(b) and '!Dead("ED#ELARA")' in trig(b), "the Elara-present win block lacks InParty and !Dead(ED#ELARA)")
for b in dnone:
    t = re.sub(r"\s+", " ", re.sub(r"//[^\n]*", "", trig(b)))
    need(re.search(r'OR\(2\) !InParty\("ED#ELARA"\) Dead\("ED#ELARA"\)', t) is not None, "the Elara-away win block lacks OR(2) !InParty(ED#ELARA) Dead(ED#ELARA)")
    m = re.search(r'AddJournalEntry\([#@]?(\d+),QUEST\)', b)
    need(m is not None, "the Elara-away win block does not add the neutral journal entry")
    jneutral = m.group(1) if m else None
for b in db:
    need("GivePartyGold(250)" in b, "a hideout win block does not give the gold")
for b in db:
    t = trig(b)
    for a in GATES + ['Global("ED#E1Athkatla","GLOBAL",2)', 'Global("ED#E1Spawned6","GLOBAL",1)', 'GlobalTimerExpired("ED#E1Tm6","GLOBAL")',
                      'Dead("ED#E1MLD")', '!Exists("ED#E1MLD")', 'NumDeadGT("ED#E1MRC",4)', '!Exists("ED#E1MRC")', 'OR(2)']:
        need(a in t, "the hideout death block lacks %s" % a)

# --- The widow ----------------------------------------------------------------------------------
cb = [b for b in blocks(city) if 'CreateCreature("ED#E1WID"' in b]
need(len(cb) == 1, "the city script has %d spawn blocks, want 1" % len(cb))
for b in cb:
    t = trig(b)
    for a in GATES + ['Global("ED#E1Athkatla","GLOBAL",3)', 'Global("ED#E1WidSpawned","GLOBAL",0)']:
        need(a in t, "the widow spawn block lacks %s" % a)
    need('SetGlobal("ED#E1WidSpawned","GLOBAL",1)' in b, "the widow spawn block does not set ED#E1WidSpawned")
    need(re.findall(r'CreateCreature\("([^"]+)",(\[\d+\.\d+\])', b) == [("ED#E1WID", "[1896.1194]")], "the widow is not created once at [1896.1194]")
need(not [b for b in blocks(city) if 'SetGlobal("ED#E1Athkatla"' in b], "the city script sets ED#E1Athkatla")
need(len([b for b in blocks(city) if "ED#E1" in b]) == 1, "the city script has other ED#E1 blocks than the widow's")
# The answers end a CHAIN whose last speaker is Elara, so the actions sit in her join file.
wt = flat("%s/ED#E1WID.d" % out) + " " + flat(join)
need(len(re.findall(r'SetGlobal\("ED#E1Athkatla","GLOBAL",4\)', wt)) == 4, "the widow's dialogue sets ED#E1Athkatla 4 in %d places, want 4 (return, keep; Elara there or dead)" % len(re.findall(r'SetGlobal\("ED#E1Athkatla","GLOBAL",4\)', wt)))
fin = re.findall(r'THEN DO ~([^~]*SetGlobal\("ED#E1Athkatla","GLOBAL",4\)[^~]*)~ SOLVED_JOURNAL #(\d+)', wt)
need(len(fin) == 4 and len({j for a, j in fin}) == 2, "the widow has %d endings with %d different SOLVED_JOURNAL entries, want 4 (Elara there or dead, return or keep) and 2" % (len(fin), len({j for a, j in fin})))
gold = {}
for a, j in fin:
    ring = re.search(r'SetGlobal\("ED#E1Ring","GLOBAL",(\d)\)', a)
    g = re.search(r'GivePartyGold\((\d+)\)', a)
    need(ring is not None and g is not None, "a widow answer lacks ED#E1Ring or GivePartyGold")
    need('GiveItemCreate("ED#WARD"' in a, "a widow answer does not give ED#WARD")
    need('SetGlobal("ED#E1Say3","GLOBAL",0)' in a, "a widow answer does not clear ED#E1Say3")
    for old in (jstart, jhide, jnote, jneutral):
        if old: need("EraseJournalEntry(%s)" % old in a, "a widow answer does not erase journal entry %s" % old)
    if ring and g:
        gold.setdefault(ring.group(1), set()).add(int(g.group(1)))
        need(("ReputationInc(1)" in a) == (ring.group(1) == "1"), "ReputationInc(1) only goes with ED#E1Ring 1 (answer %s)" % ring.group(1))
need(set(gold) == {"0", "1"} and all(len(v) == 1 for v in gold.values()) and min(gold.get("1", {0})) > min(gold.get("0", {1})) > 0, "the widow's gold: %s, want one amount per ring answer, ED#E1Ring 1 above ED#E1Ring 0, both above 0" % gold)
need(any('Dead("ED#ELARA")' in h and 'Global("ED#E1Athkatla","GLOBAL",3)' in h for h in re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN ', flat("%s/ED#E1WID.d" % out))), "the widow has no variant for a dead Elara")
need(any('!Dead("ED#ELARA")' in h and '!IsValidForPartyDialogue("ED#ELARA")' in h for h in re.findall(r'IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN ', flat("%s/ED#E1WID.d" % out))), "the widow's waiting state does not exclude a dead Elara")
wb = blocks("%s/ED#E1WID.baf" % out)
need(len(wb) == 1 and "StartDialog" in wb[0] and 'Global("ED#E1Athkatla","GLOBAL",3)' in trig(wb[0]) and "IsValidForPartyDialogue" in wb[0] and 'Dead("ED#ELARA")' in trig(wb[0]), "the widow's script has %d blocks; want one start block (ED#E1Athkatla 3)" % len(wb))
wr = [b for b in blocks(world) if 'Dead("ED#E1WID")' in b]
need(len(wr) == 1, "the world script has %d widow-dead blocks, want 1" % len(wr))
for b in wr:
    t = trig(b)
    need('Global("ED#E1Athkatla","GLOBAL",3)' in t and "InParty" not in b, "the widow-dead block lacks ED#E1Athkatla 3 or needs Elara")
    for j in (jstart, jhide, jnote, jneutral):
        if j: need("EraseJournalEntry(%s)" % j in b, "the widow-dead block does not erase journal entry %s" % j)
    need('SetGlobal("ED#E1Athkatla"' not in b, "the widow-dead block changes ED#E1Athkatla (the quest ends at 3)")

# --- The leader ---------------------------------------------------------------------------------
lt = flat("%s/ED#E1MLD.d" % out)
need(re.search(r'ED#E1Hask","GLOBAL",2\).*ED#E1Hask","GLOBAL",3\)', lt) is not None, "the captain has no opening for ED#E1Hask 2 or 3 (Hask already dead)")
need("Enemy()" in lt and "Shout(97)" in lt, "the mercenary leader's dialogue does not turn him hostile and call his men (Shout(97), Enemy())")
mb = raw("%s/ED#E1MER.baf" % out)
need("Heard([ANYONE],97)" in mb and "Allegiance(Myself,NEUTRAL)" in mb, "ED#E1MER.BCS is not neutral until shout 97")

# --- The creatures and the item ------------------------------------------------------------------
def fl(name):
    for f in os.listdir(ov):
        if f.upper() == name: return open(os.path.join(ov, f), "rb").read()
def cstr(d, o, n): return d[o:o + n].split(b"\0", 1)[0].decode("latin-1")
want = {"ED#E1MER": (7, 55, 420, "ED#E1MRC", "ED#E1MER"), "ED#E1MEA": (7, 55, 420, "ED#E1MRC", "ED#E1MER"), "ED#E1MLD": (8, 75, 975, "ED#E1MLD", "ED#E1MLD")}
for n, (lvl, hp, xp, var, scr) in want.items():
    d = fl(n + ".CRE")
    if d is None:
        need(False, "override/%s.CRE is missing" % n); continue
    got = (d[0x234], struct.unpack_from("<H", d, 0x26)[0], struct.unpack_from("<i", d, 0x14)[0], cstr(d, 0x280, 32), cstr(d, 0x248, 8))
    need(got == (lvl, hp, xp, var, scr), "%s: level/HP/XP/death variable/script %s, want %s" % (n, got, (lvl, hp, xp, var, scr)))
    need(d[0x270] == 128, "%s is not created NEUTRAL (EA %d)" % (n, d[0x270]))
    need(cstr(d, 0x268, 8) == "WDARSGT", "%s: default script is %r" % (n, cstr(d, 0x268, 8)))
for n, dlg in (("ED#E1L1", "ED#E1L1"), ("ED#E1L2", "ED#E1L2"), ("ED#E1L3", "ED#E1L3"), ("ED#E1WID", "ED#E1WID"), ("ED#E1MLD", "ED#E1MLD")):
    d = fl(n + ".CRE")
    if d is None:
        need(False, "override/%s.CRE is missing" % n); continue
    need(d[0x270] == 128 and cstr(d, 0x2cc, 8) == dlg, "%s: EA %d, dialogue %r, want 128 and %s" % (n, d[0x270], cstr(d, 0x2cc, 8), dlg))
w = fl("ED#WARD.ITM")
if w is None:
    need(False, "override/ED#WARD.ITM is missing")
else:
    fo = struct.unpack_from("<I", w, 0x6a)[0]; ei, en = struct.unpack_from("<HH", w, 0x6e)
    fx = [(struct.unpack_from("<H", w, fo + i * 48)[0], struct.unpack_from("<i", w, fo + i * 48 + 4)[0], struct.unpack_from("<i", w, fo + i * 48 + 8)[0], w[fo + i * 48 + 12]) for i in range(ei, ei + en)]
    need((0, 1, 2, 2) in fx, "ED#WARD.ITM has no +1 AC vs. missile effect (opcode 0, 1, 2, timing 2): %s" % fx)
    need((0, 2, 0, 2) in fx, "ED#WARD.ITM lost the Medium Shield +1's AC 2 effect: %s" % fx)
    need(struct.unpack_from("<I", w, 0x1e)[0] == 0 and w[0x29] == 0 and w[0x2b] == 0 and w[0x2d] == 0 and w[0x2f] == 0, "ED#WARD.ITM is not usable by anyone")
    need(struct.unpack_from("<H", w, 0x1c)[0] == 12, "ED#WARD.ITM is not a shield")
    tlk = open(os.path.join(os.path.dirname(ov.rstrip("/")), "lang", "en_US", "dialog.tlk"), "rb").read()
    cnt, soff = struct.unpack_from("<II", tlk, 10)
    def strref(i):
        fl_, res, vol, pit, off, ln = struct.unpack_from("<H8sIIII", tlk, 18 + i * 26)
        return tlk[soff + off:soff + off + ln].decode("latin-1")
    nm, desc = strref(struct.unpack_from("<I", w, 0x0c)[0]), strref(struct.unpack_from("<I", w, 0x54)[0])
    need(nm == "Talvesk's Ward", "ED#WARD.ITM is named %r, want Talvesk's Ward" % nm)
    for s in ("Oren Talvesk", "Daven Talvesk", "Pell Talvesk", "Maera Dunholt", "Garrow Fenn", "Tamsin Reed", "Brother Hollis of Torm"):
        need(s in desc, "the description of ED#WARD.ITM lacks the name %s" % s)
for m in bad: print("check: athkatla: " + m)
sys.exit(1 if bad else 0)
EOT
}
