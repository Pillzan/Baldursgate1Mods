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
# I_C_T trigger. Each of the sixteen BG1 interjections (eight since v0.7.0 in
# the main plot) must be found, with the gate.
gate_ict_transitions() {
  r=$(perl -0777 -ne '
    while (/IF ~([^~]*)~\s*THEN DO ~SetGlobal\("(ED#Elara\w+)","GLOBAL",1\)/gi) {
      my ($t, $g) = ($1, lc $2); $seen{$g} = 1;
      $bad{$g} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i;
    }
    END { print scalar(keys %seen), " ", join(",", sort keys %bad), "\n" }' "$@" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = 16 ] || fail "I_C_T: found $n of 16 BG1 interjection transitions"
  [ -z "$bad" ] || fail "I_C_T transitions without GlobalLT(\"CHAPTER\",\"GLOBAL\",8): $bad"
}

# gate_all OUTDIR ELARA_SCRIPT_NAME SPAWN_BAF HASK_BAF: the whole set.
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
  gate_ict_transitions "$1"/TARNES.d "$1"/BASSIL.d "$1"/BRAGE.d "$1"/MULAHE.d "$1"/TRANZI.d "$1"/DAVAEO.d "$1"/BELT.d "$1"/KOVERA.d "$1"/RIELTA.d "$1"/SAREVO.d "$1"/SCAR.d "$1"/SLYTHE.d "$1"/TAMOKO.d "$1"/TETHTO.d $4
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
lb = [b for b in blocks(elara) if "StartDialog" in b and 'Global("ED#E1Quest","GLOBAL",0)' in b]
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
