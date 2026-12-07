#!/bin/sh
# Structural checks of the installed BG2:EE component, run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/bg2-files.txt tools/tests/bg2-checks.sh
#
# Decompiles the mod's scripts and dialogues from GAME_DIR/override into a
# temporary folder (the game folder is only read) and asserts that the pieces
# the in-game checklist relies on are there. Exit 0 = pass; otherwise prints
# "check: <reason>" lines and exits 1. With ED_CHECK_KEEP=DIR the decompiled
# files and the install's WeiDU debug log are copied to DIR for review.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"

# WeiDU reads lang/ relative to the working folder, so decompile in a temporary
# folder that links to the game's key, data and lang (never written to).
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
mkdir "$WORK/out"
for f in ED#E2.BCS ED#MSGR.BCS ED#ACCU.BCS ED#E2J.DLG ED#ACCU.DLG; do
  cp "$GAME_DIR/override/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  out/ED#E2.BCS out/ED#MSGR.BCS out/ED#ACCU.BCS out/ED#E2J.DLG out/ED#ACCU.DLG --out out >/dev/null 2>&1)
E2="$WORK/out/ED#E2.baf"; MSGR="$WORK/out/ED#MSGR.baf"; J="$WORK/out/ED#E2J.d"
ACCU="$WORK/out/ED#ACCU.d"
for f in "$E2" "$MSGR" "$J" "$ACCU"; do
  [ -s "$f" ] || { echo "check: could not decompile $(basename "$f")"; exit 1; }
done

# Banters and interjections (Task 7): Elara's banter file, the companions'
# banter files and the interjection targets as installed (out/), and the
# vanilla targets straight from the game's BIFFs (van/), to compare state counts.
BANTER_FILES="BKELDOR BJAHEIR BMINSC BIMOEN2 BAERIE BANOMEN BVICONI BEDWIN"
IJ_FILES="BODHI GAELAN ARAN PPIRENI2 HENDAK MARIA HPRELATE PPSAEM2"
mkdir "$WORK/van"
for f in ED#E2B $BANTER_FILES $IJ_FILES; do
  cp "$GAME_DIR/override/$f.DLG" "$WORK/out/" || { echo "check: override/$f.DLG missing"; exit 1; }
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  out/ED#E2B.DLG $(for f in $BANTER_FILES $IJ_FILES; do printf 'out/%s.DLG ' "$f"; done) \
  --out out >/dev/null 2>&1 </dev/null)
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --biff-get \
  "^\\($(echo $BANTER_FILES $IJ_FILES | sed 's/ /\\|/g')\\)\\.DLG\$" --out van >/dev/null 2>&1 </dev/null)
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  $(for f in $BANTER_FILES $IJ_FILES; do printf 'van/%s.DLG ' "$f"; done) --out van >/dev/null 2>&1 </dev/null)
for f in ED#E2B $BANTER_FILES $IJ_FILES; do
  [ -s "$WORK/out/$f.d" ] || { echo "check: could not decompile installed $f.DLG"; exit 1; }
done
for f in $BANTER_FILES $IJ_FILES; do
  [ -s "$WORK/van/$f.d" ] || { echo "check: could not decompile vanilla $f.DLG"; exit 1; }
done

if [ -n "${ED_CHECK_KEEP:-}" ]; then
  mkdir -p "$ED_CHECK_KEEP" && cp "$WORK"/out/*.baf "$WORK"/out/*.d "$ED_CHECK_KEEP"/ &&
    cp "$GAME_DIR/setup-ED_Elara.debug" "$ED_CHECK_KEEP"/ 2>/dev/null
fi

FAILED=0
has() { # FILE FIXED-STRING DESCRIPTION
  /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}
hasnot() { # FILE FIXED-STRING DESCRIPTION
  ! /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}
# One script block (IF ... END) of a decompiled .baf holds a line that is exactly
# LINE (blanks around it and WeiDU's trailing "// comment" ignored) and a line
# containing FIXED-STRING.
block_has() { # FILE LINE FIXED-STRING DESCRIPTION
  /usr/bin/awk -v a="$2" -v b="$3" '
    /^IF/ { ina = 0; inb = 0 }
    { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t); if (t == a) ina = 1; if (index($0, b)) inb = 1 }
    /^END/ { if (ina && inb) found = 1 }
    END { exit !found }' "$1" || { echo "check: $4"; FAILED=1; }
}

# One script block holds a line that is exactly LINE and a line containing
# each FIXED-STRING.
block_has_all() { # FILE DESCRIPTION LINE FIXED-STRING...
  ba_file=$1; ba_desc=$2; ba_line=$3; shift 3
  /usr/bin/awk -v a="$ba_line" -v req="$(printf '%s\t' "$@")" '
    BEGIN { nr = split(req, r, "\t"); if (r[nr] == "") nr-- }
    /^IF/ { ina = 0; for (i = 1; i <= nr; i++) got[i] = 0 }
    { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t); if (t == a) ina = 1
      for (i = 1; i <= nr; i++) if (index($0, r[i])) got[i] = 1 }
    /^END/ { ok = ina; for (i = 1; i <= nr; i++) if (!got[i]) ok = 0; if (ok) found = 1 }
    END { exit !found }' "$ba_file" || { echo "check: $ba_desc"; FAILED=1; }
}
# Every script block that contains each of A and B also contains REQUIRED, and
# at least one block contains A and B.
blocks_with_need() { # FILE DESCRIPTION A B REQUIRED
  /usr/bin/awk -v a="$3" -v b="$4" -v r="$5" '
    /^IF/ { ga = gb = gr = 0 }
    { if (index($0, a)) ga = 1; if (index($0, b)) gb = 1; if (index($0, r)) gr = 1 }
    /^END/ { if (ga && gb) { seen = 1; if (!gr) bad = 1 } }
    END { exit (bad || !seen) }' "$1" || { echo "check: $2"; FAILED=1; }
}

# Transitions of a decompiled .d (from "  IF ~" to the line ending in GOTO n,
# EXTERN ~X~ n or EXIT): in states whose SAY contains SAY-SUBSTRING ("" = all
# states), every transition containing MATCH also contains each REQUIRED
# string, and at least one transition contains MATCH.
trans_check() { # FILE DESCRIPTION SAY-SUBSTRING MATCH REQUIRED...
  tc_file=$1; tc_desc=$2; tc_say=$3; tc_match=$4; shift 4
  /usr/bin/awk -v say="$tc_say" -v m="$tc_match" -v req="$(printf '%s\t' "$@")" '
    BEGIN { nr = split(req, r, "\t"); if (r[nr] == "") nr-- }
    /^IF / || /^IF ~/ { instate = (say == ""); intr = 0 }
    /^  SAY / { instate = (say == "" || index($0, say) > 0) }
    /^  IF ~/ { intr = 1; t = "" }
    intr { t = t $0 "\n"
      if ($0 ~ /(GOTO [0-9]+|EXTERN ~[^~]*~ [0-9]+|EXIT)[ \t]*$/) {
        intr = 0
        if (instate && index(t, m)) {
          seen = 1
          for (i = 1; i <= nr; i++) if (!index(t, r[i])) bad = 1
        }
      }
    }
    END { exit (bad || !seen) }' "$tc_file" || { echo "check: $tc_desc"; FAILED=1; }
}

# --- The order's hearing (Task 5 review fixes) -------------------------------
# a. Ser Aldric is created again while he is missing and not dead; if he dies
#    before the hearing the quest ends as a win.
has "$E2" '!InMyArea("ED#ACCU")'          "ED#E2.BCS: the accuser is not re-created when missing"
has "$E2" '!Dead("ED#ACCU")'              "ED#E2.BCS: accuser creation does not check his death"
block_has "$E2" 'Dead("ED#ACCU")' 'SetGlobal("ED#E2AccuDead","GLOBAL",1)' \
  "ED#E2.BCS: no win block (un-negated Dead(\"ED#ACCU\")) when the accuser dies before the hearing"
has "$J"  'Global("ED#E2AccuDead","GLOBAL",1)' "ED#E2J: no line for the accuser's death"
#    The same if Prelate Wessalen dies before the hearing.
block_has "$E2" 'Dead("hprelate")' 'SetGlobal("ED#E2PrelateDead","GLOBAL",1)' \
  "ED#E2.BCS: no win block (un-negated Dead(\"hprelate\")) when the Prelate dies before the hearing"
has "$J"  'Global("ED#E2PrelateDead","GLOBAL",1)' "ED#E2J: no line for the Prelate's death"
#    The accuser is not created once the Prelate is dead (Task 6 review fix c).
block_has "$E2" '!Dead("hprelate")' 'CreateCreature("ED#ACCU"' \
  "ED#E2.BCS: the accuser is created even when the Prelate is dead"
#    No summons from a dead Prelate (final review fix 4): the page is only sent
#    while he lives, and if he dies before the summons the quest ends quietly.
block_has "$E2" '!Dead("hprelate")' 'CreateCreatureObjectOffScreen("ED#MSGR"' \
  "ED#E2.BCS: the page brings a summons even when the Prelate is dead"
block_has_all "$E2" "ED#E2.BCS: no quiet ending when the Prelate dies before the summons" \
  'Dead("hprelate")' 'Global("ED#E2Quest","GLOBAL",0)' 'SetGlobal("ED#E2Quest","GLOBAL",2)' \
  'SetGlobal("ED#E2After","GLOBAL",6)' 'SetGlobal("ED#E2PrelateDead","GLOBAL",3)'
has "$J"  'Global("ED#E2PrelateDead","GLOBAL",3)' "ED#E2J: no line for the Prelate's death before the summons"
#    Keldorn's +1 needs the same trigger as his lines (final review fix 5):
#    every opening transition checks InParty and IsValidForPartyDialogue.
trans_check "$ACCU" "ED#ACCU: the opening score does not use Keldorn's line trigger (InParty + IsValidForPartyDialogue)" \
  "" 'SetGlobal("ED#E2Score"' 'InParty("Keldorn")' 'IsValidForPartyDialogue("Keldorn")'
# b. One page at a time: a latch while one is out, and a page away from Elara leaves.
has "$E2"   'Global("ED#E2PageSent","GLOBAL",0)' "ED#E2.BCS: no page-sent latch"
has "$E2"   'SetGlobal("ED#E2PageSent","GLOBAL",0)' "ED#E2.BCS: the page-sent latch never resets"
has "$MSGR" '!InMyArea("ED#E2")'          "ED#MSGR.BCS: a page away from Elara does not leave"

# --- Romance (Task 6) -----------------------------------------------------------
# 18 talks: exactly one entry state of ED#E2J per odd ED#E2Rom 1..35.
ENTRIES=0
n=1
while [ $n -le 35 ]; do
  c=$(/usr/bin/grep -c "^IF ~ *Global(\"ED#E2Rom\",\"GLOBAL\",$n)" "$J")
  [ "$c" = 1 ] || { echo "check: ED#E2J has $c entry states for ED#E2Rom $n (want 1)"; FAILED=1; }
  ENTRIES=$((ENTRIES + c))
  n=$((n + 2))
done
[ "$ENTRIES" = 18 ] || { echo "check: ED#E2J has $ENTRIES romance entry states (want 18)"; FAILED=1; }
has "$J" 'SetGlobal("ED#E2RomActive","GLOBAL",1)' "ED#E2J: no romance-start reply"
ENDS=$(/usr/bin/grep -c 'SetGlobal("ED#E2RomActive","GLOBAL",2)' "$J")
[ "$ENDS" -ge 8 ] || { echo "check: ED#E2J has $ENDS kind romance endings (want 8: talks 1-6, talk 14 paladin and fallen)"; FAILED=1; }
# Talk 14 "Not tonight" (Task 6 review fix a): a friendship talk plays before
# the invitation returns (ED#E2RomWait), or one extra delay once none is left.
has "$J" 'SetGlobal("ED#E2RomWait","GLOBAL",1)' "ED#E2J: \"Not tonight\" does not hold back the invitation"
block_has "$E2" 'Global("ED#E2RomWait","GLOBAL",0)' 'IncrementGlobal("ED#E2Rom","GLOBAL",1)' \
  "ED#E2.BCS: the romance timer does not wait for ED#E2RomWait 0"
block_has "$E2" 'SetGlobal("ED#E2RomWait","GLOBAL",0)' 'IncrementGlobal("ED#E2Friend","GLOBAL",1)' \
  "ED#E2.BCS: raising the friendship counter does not release the invitation"
block_has "$E2" 'Global("ED#E2Friend","GLOBAL",20)' 'SetGlobal("ED#E2RomWait","GLOBAL",0)' \
  "ED#E2.BCS: the invitation never returns once the friendship talks are done"
# Talk 14 only after resting (final review fix 1): the first block of the
# script starts it on PartyRested() (so no other block can use up the event),
# no other start block covers ED#E2Rom 27, and the state needs the rest latch
# ED#E2RomNight that every way out of the talk clears.
# The ToB component (2) puts one block above it: a switch to ED#E225 guarded
# by Chapter > 7, which is never true in SoA, so it cannot use up the event.
# Skip that block when counting.
/usr/bin/awk '/^IF/ { n++; skip = 0 } /GlobalGT\("Chapter","GLOBAL",7\)/ { skip = 1 }
  /^END/ { if (skip) n-- } n == 1 && index($0, "PartyRested()") { f = 1 } END { exit !f }' "$E2" ||
  { echo "check: ED#E2.BCS: the first block does not start talk 14 on PartyRested()"; FAILED=1; }
block_has_all "$E2" "ED#E2.BCS: no PartyRested() block starts talk 14" \
  'PartyRested()' 'Global("ED#E2Rom","GLOBAL",27)' 'SetGlobal("ED#E2RomNight","GLOBAL",1)' 'StartDialogNoSet(Player1)'
blocks_with_need "$E2" "ED#E2.BCS: talk 14 can start without a rest" \
  'Global("ED#E2Rom","GLOBAL",27)' 'StartDialogNoSet(' 'PartyRested()'
/usr/bin/awk '/^IF ~ *Global\("ED#E2Rom","GLOBAL",27\)/ { s = 1 } s && index($0, "Global(\"ED#E2RomNight\",\"GLOBAL\",1)") { f = 1 }
  s && / THEN BEGIN / { s = 0 } END { exit !f }' "$J" ||
  { echo "check: ED#E2J: talk 14 does not need ED#E2RomNight 1"; FAILED=1; }
trans_check "$J" "ED#E2J: a talk-14 reply leaves ED#E2RomNight set" \
  "" 'SetGlobal("ED#E2Rom","GLOBAL",26)' 'SetGlobal("ED#E2RomNight","GLOBAL",0)'
trans_check "$J" "ED#E2J: \"stay as we are\" leaves ED#E2RomNight set" \
  "Stay with me" 'SetGlobal("ED#E2RomActive","GLOBAL",2)' 'SetGlobal("ED#E2RomNight","GLOBAL",0)'
trans_check "$J" "ED#E2J: the bedroll fade leaves ED#E2RomNight set" \
  "" 'FadeToColor(' 'SetGlobal("ED#E2RomNight","GLOBAL",0)'
has "$J" 'FadeToColor('                    "ED#E2J: no fade to black for the bedroll"
has "$J" 'FadeFromColor('                  "ED#E2J: no fade back from black"
has "$E2" 'IncrementGlobal("ED#E2Rom","GLOBAL",1)' "ED#E2.BCS: the romance counter is never raised"
# Since v0.3.1 other romances never block or end hers: no vanilla romance
# global is read, and an old withdrawal (ED#E2RomActive 3) is restored to 1.
hasnot "$E2" 'SetGlobal("ED#E2RomActive","GLOBAL",3)' "ED#E2.BCS: she still withdraws"
has "$E2" 'Global("ED#E2RomActive","GLOBAL",3)' "ED#E2.BCS: an old withdrawal is not restored"
for g in Aerie Anomen Jaheira Viconia Neera Dorn Rasaad Hexxat; do
  hasnot "$E2" "${g}RomanceActive" "ED#E2.BCS: still checks ${g}RomanceActive"
  hasnot "$J"  "${g}RomanceActive" "ED#E2J: the romance start still checks ${g}RomanceActive"
done

# --- Banters and interjections (Task 7) ------------------------------------------
states() { /usr/bin/grep -c ' THEN BEGIN ' "$1"; }
# Every patched vanilla DLG keeps its vanilla states and gains exactly ADDED.
#   banters: one state per companion line of its CHAINs (conditional lines too);
#   interjections: none (her lines go to ED#E2J); HPRELATE: the 15 states of quest.d.
for pair in BKELDOR:14 BJAHEIR:4 BMINSC:4 BIMOEN2:5 BAERIE:4 BANOMEN:4 BVICONI:5 BEDWIN:4 \
            BODHI:0 GAELAN:0 ARAN:0 PPIRENI2:0 HENDAK:0 MARIA:0 PPSAEM2:0 HPRELATE:15; do
  f=${pair%%:*}; added=${pair#*:}
  van=$(states "$WORK/van/$f.d"); now=$(states "$WORK/out/$f.d")
  [ "$now" = $((van + added)) ] ||
    { echo "check: $f.DLG has $now states, want $van vanilla + $added added"; FAILED=1; }
done
# ED#E2B: her 35 banter lines, 3 of them openers (Keldorn 2, Minsc, Aerie).
B="$WORK/out/ED#E2B.d"
[ "$(states "$B")" = 35 ] || { echo "check: ED#E2B has $(states "$B") states (want 35)"; FAILED=1; }
OPEN=$(/usr/bin/grep -c '^IF ~[^~]' "$B")
[ "$OPEN" = 3 ] || { echo "check: ED#E2B has $OPEN opening states (want 3)"; FAILED=1; }
# One global per banter, set in the file of the line that opens it.
for pair in BKELDOR:Keldorn1 ED#E2B:Keldorn2 BKELDOR:Keldorn3 BJAHEIR:Jaheira ED#E2B:Minsc \
            BIMOEN2:Imoen ED#E2B:Aerie BANOMEN:Anomen BVICONI:Viconia BEDWIN:Edwin; do
  f=${pair%%:*}; g=${pair#*:}
  has "$WORK/out/$f.d" "SetGlobal(\"ED#E2B$g\",\"GLOBAL\",1)" "$f: banter ED#E2B$g is not opened here"
done
# Interjections: each target gains a transition guarded by its ED#E2I<n> and
# by Elara being able to talk, into ED#E2J (all in the same transition).
n=1
for f in $IJ_FILES; do
  trans_check "$WORK/out/$f.d" "$f.DLG: no transition guarded by ED#E2I$n and IsValidForPartyDialogue into ED#E2J" \
    "" "Global(\"ED#E2I$n\",\"GLOBAL\",0)" 'IsValidForPartyDialogue("ED#E2")' 'EXTERN ~ED#E2J~'
  n=$((n + 1))
done
# Her follow-up lines inside an interjection are gated on her too (I_C_T 7:
# the paladin / fallen line after "Arise, Sir Anomen").
trans_check "$J" "ED#E2J: interjection 7's follow-up lines do not check IsValidForPartyDialogue" \
  "Arise, Sir Anomen" 'Global("ED#E2Quest","GLOBAL",3)' 'IsValidForPartyDialogue("ED#E2")' 'GOTO '

# --- Caravan quest, act 2 (v0.4.0) --------------------------------------------
# Track order: the caravan raise block sits below the aftermath raise block and
# above the first romance raise block (blocks run top to bottom, first wins).
/usr/bin/awk '/^IF/ { n++ }
  index($0, "IncrementGlobal(\"ED#E2After\",\"GLOBAL\",1)") && !a { a = n }
  index($0, "IncrementGlobal(\"ED#E2Caravan\",\"GLOBAL\",1)") && !c { c = n }
  index($0, "IncrementGlobal(\"ED#E2Rom\",\"GLOBAL\",1)") && !r { r = n }
  END { exit !(a && c && r && a < c && c < r) }' "$E2" ||
  { echo "check: ED#E2.BCS: no caravan raise block between the aftermath and the first romance raise block"; FAILED=1; }
# 0 -> 1 needs the hearing over and Athkatla open (Chapter 2, 3 or 6); 2 -> 3
# needs Athkatla open; 6 -> 7 has no gate.
block_has_all "$E2" "ED#E2.BCS: the caravan opener is not gated on the hearing and on Chapter 2/3/6" \
  'Global("ED#E2Caravan","GLOBAL",0)' 'IncrementGlobal("ED#E2Caravan","GLOBAL",1)' 'RealGlobalTimerExpired("ED#E2TalkTimer"' \
  'GlobalGT("ED#E2Quest","GLOBAL",1)' 'Global("ED#E2After","GLOBAL",6)' 'OR(3)' \
  'Global("Chapter","GLOBAL",2)' 'Global("Chapter","GLOBAL",3)' 'Global("Chapter","GLOBAL",6)'
block_has_all "$E2" "ED#E2.BCS: the caravan lead is not raised in Chapter 2/3/6" \
  'Global("ED#E2Caravan","GLOBAL",2)' 'IncrementGlobal("ED#E2Caravan","GLOBAL",1)' 'RealGlobalTimerExpired("ED#E2TalkTimer"' \
  'Global("Chapter","GLOBAL",2)' 'Global("Chapter","GLOBAL",3)' 'Global("Chapter","GLOBAL",6)'
block_has_all "$E2" "ED#E2.BCS: the last caravan talk (6 -> 7) is never raised" \
  'Global("ED#E2Caravan","GLOBAL",6)' 'IncrementGlobal("ED#E2Caravan","GLOBAL",1)' 'RealGlobalTimerExpired("ED#E2TalkTimer"'
# One talk ready at a time: every raise block of the other tracks waits while a
# caravan talk is ready, and every caravan raise block waits while a talk of
# another track is ready (talk 14, ED#E2Rom 27, included).
/usr/bin/awk '
  /^IF/ { raise = 0; c1 = c3 = c7 = 0 }
  index($0, "IncrementGlobal(\"ED#E2After\",\"GLOBAL\",1)") || index($0, "IncrementGlobal(\"ED#E2Rom\",\"GLOBAL\",1)") ||
    index($0, "IncrementGlobal(\"ED#E2Friend\",\"GLOBAL\",1)") { raise = 1 }
  { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
    if (t == "!Global(\"ED#E2Caravan\",\"GLOBAL\",1)") c1 = 1
    if (t == "!Global(\"ED#E2Caravan\",\"GLOBAL\",3)") c3 = 1
    if (t == "!Global(\"ED#E2Caravan\",\"GLOBAL\",7)") c7 = 1 }
  /^END/ { if (raise) { seen++; if (!(c1 && c3 && c7)) bad = 1 } }
  END { exit (bad || seen < 5) }' "$E2" ||
  { echo "check: ED#E2.BCS: an aftermath, romance or friendship raise block does not wait for a ready caravan talk (1/3/7)"; FAILED=1; }
CARAVAN_EXCL=""
for v in 1 3 5 7 9 11 13 15 17 19; do CARAVAN_EXCL="$CARAVAN_EXCL !Global(\"ED#E2Friend\",\"GLOBAL\",$v)"; done
for v in 1 3 5 7 9 11 13 15 17 19 21 23 25 27 29 31 33 35; do CARAVAN_EXCL="$CARAVAN_EXCL !Global(\"ED#E2Rom\",\"GLOBAL\",$v)"; done
for v in 1 3 5; do CARAVAN_EXCL="$CARAVAN_EXCL !Global(\"ED#E2After\",\"GLOBAL\",$v)"; done
for v in 0 2 6; do
  # shellcheck disable=SC2086
  block_has_all "$E2" "ED#E2.BCS: the caravan raise block for $v does not wait for every ready friendship, romance and aftermath talk" \
    "Global(\"ED#E2Caravan\",\"GLOBAL\",$v)" 'IncrementGlobal("ED#E2Caravan","GLOBAL",1)' $CARAVAN_EXCL
done
block_has_all "$E2" "ED#E2.BCS: no start block for a ready caravan talk (1/3/7)" \
  'Global("ED#E2Caravan","GLOBAL",1)' 'Global("ED#E2Caravan","GLOBAL",3)' 'Global("ED#E2Caravan","GLOBAL",7)' \
  'IsValidForPartyDialogue(Player1)' 'CombatCounter(0)' '!See([ENEMY])' 'StartDialogNoSet(Player1)'
# The talks: one entry state per ready value.
for v in 1 3 7; do
  c=$(/usr/bin/grep -c "^IF ~ *Global(\"ED#E2Caravan\",\"GLOBAL\",$v)" "$J")
  [ "$c" = 1 ] || { echo "check: ED#E2J has $c entry states for ED#E2Caravan $v (want 1)"; FAILED=1; }
done
# Opener: the Hask outcome (Reunion 1: 1, 2, 3, 5; Reunion 0: 4), and every
# reply closes the talk, restarts the timer and opens the journal entry.
for v in 1 2 3 4 5; do
  has "$J" "SetGlobal(\"ED#E2Hask\",\"GLOBAL\",$v)" "ED#E2J: no opener reply sets ED#E2Hask $v"
done
trans_check "$J" "ED#E2J: an opener reply does not restart the timer and open the journal" \
  "" 'SetGlobal("ED#E2Caravan","GLOBAL",2)' 'RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",' 'UNSOLVED_JOURNAL' 'SetGlobal("ED#E2Hask","GLOBAL",'
trans_check "$J" "ED#E2J: a reply asking about Hask does not need ED#E2Reunion 1" \
  "" 'SetGlobal("ED#E2Hask","GLOBAL",5)' 'Global("ED#E2Reunion","GLOBAL",1)'
trans_check "$J" "ED#E2J: a lead reply does not restart the timer and update the journal" \
  "" 'SetGlobal("ED#E2Caravan","GLOBAL",4)' 'RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",' 'UNSOLVED_JOURNAL'
trans_check "$J" "ED#E2J: a reply of the last caravan talk does not restart the timer" \
  "" 'SetGlobal("ED#E2Caravan","GLOBAL",8)' 'RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",'
# The retold ravine for players who have not heard friendship talk 5.
has "$J" 'GlobalLT("ED#E2Friend","GLOBAL",10)' "ED#E2J: the opener never retells the ravine (ED#E2Friend < 10)"

# Her CRE has no default script. DPLAYER2 there would start the leave-party
# dialogue (ED#E2P) as soon as she is created, before she ever joined.
python3 "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/ED#E2.CRE" default_script= >/dev/null ||
  { echo "check: ED#E2.CRE has a default script (want none)"; FAILED=1; }

# ---------------------------------------------------------------------------
# Throne of Bhaal (component 2)
# ---------------------------------------------------------------------------
TOB_FILES="ED#E225.BCS ED#ACCT.BCS ED#E2.BCS AR4500.BCS AR6200.BCS FATESP.DLG ED#E25J.DLG ED#E25P.DLG ED#E25B.DLG ED#ACCT.DLG"
mkdir "$WORK/tob"
for f in $TOB_FILES; do
  cp "$GAME_DIR/override/$f" "$WORK/tob/" || { echo "check: override/$f missing"; exit 1; }
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  $(for f in $TOB_FILES; do printf 'tob/%s ' "$f"; done) --out tob >/dev/null 2>&1 </dev/null)
T="$WORK/tob"
for f in ED#E225.baf ED#ACCT.baf ED#E2.baf AR4500.baf AR6200.baf FATESP.d ED#E25J.d ED#E25P.d ED#E25B.d ED#ACCT.d; do
  [ -s "$T/$f" ] || { echo "check: could not decompile ToB $f"; FAILED=1; }
done
# Registration: her rows carry the ToB columns.
/usr/bin/grep -qE '^ED#E2 +ED#E2P +ED#E2J +ED#E2D +ED#E25P +ED#E25J +ED#E2D +ED#E225 *$' "$GAME_DIR/override/PDIALOG.2DA" ||
  { echo "check: PDIALOG.2DA row for ED#E2 lacks the ToB columns"; FAILED=1; }
/usr/bin/grep -qE '^ED#E2 +ED#E2B +ED#E25B *$' "$GAME_DIR/override/INTERDIA.2DA" ||
  { echo "check: INTERDIA.2DA row for ED#E2 lacks ED#E25B"; FAILED=1; }
# Summoning: the Fate Spirit offers her, the pocket plane creates ED#E2T, and
# an Elara carried over from SoA switches to the ToB script.
has "$T/FATESP.d" 'SetGlobal("ED#E2Summoned","GLOBAL",1)' "FATESP: no reply that summons Elara"
block_has "$T/AR4500.baf" 'Global("ED#E2Summoned","GLOBAL",1)' 'CreateCreature("ED#E2T"' "AR4500: no block creating ED#E2T"
block_has "$T/ED#E2.baf" 'GlobalGT("Chapter","GLOBAL",7)' 'ChangeAIScript("ED#E225",OVERRIDE)' "ED#E2.BCS: no switch to ED#E225 in ToB"
# Epilogues: four TextScreen blocks, each continuing to the vanilla ones.
for n in 1 2 3 4; do
  block_has "$T/AR6200.baf" "TextScreen(\"ED#EP$n\")" 'Continue()' "AR6200: epilogue ED#EP$n missing or does not continue"
  /usr/bin/grep -q '^\*ED#ELARL' "$GAME_DIR/override/ED#EP$n.2DA" || { echo "check: ED#EP$n.2DA has no portrait background"; FAILED=1; }
done
# The override script readies Ser Aldric, the verdict and the talks.
hasnot "$T/ED#E225.baf" 'SetGlobal("ED#E2RomActive","GLOBAL",3)' "ED#E225: she still withdraws in ToB"
hasnot "$T/ED#E225.baf" 'AerieRomanceActive' "ED#E225: still checks vanilla romances"
block_has "$T/ED#E225.baf" 'Global("ED#E2Aldric","GLOBAL",0)' 'CreateCreatureObjectOffScreen("ED#ACCT"' "ED#E225: Ser Aldric is never created"
block_has "$T/ED#E225.baf" 'Dead("ED#ACCT")' 'SetGlobal("ED#E2Aldric","GLOBAL",3)' "ED#E225: Ser Aldric's death is not noticed"
block_has "$T/ED#E225.baf" 'Global("ED#E2Verdict","GLOBAL",0)' 'SetGlobal("ED#E2Verdict","GLOBAL",1)' "ED#E225: the verdict talk is never readied"
block_has "$T/ED#E225.baf" 'GlobalLT("ED#E2Quest","GLOBAL",2)' 'SetGlobal("ED#E2Absentia","GLOBAL",1)' "ED#E225: no absentia block"
block_has "$T/ED#E225.baf" 'Global("ED#E2TFell","LOCALS",0)' 'RemovePaladinHood()' "ED#E225: a summoned fallen Elara does not fall"
# Every ToB talk number the script can make ready has a state in ED#E25J and
# is in the start block.
for v in 1 3 5 7 9 11 13; do
  has "$T/ED#E25J.d" "Global(\"ED#E2Tob\",\"GLOBAL\",$v)" "ED#E25J: no friendship talk for ED#E2Tob $v"
  block_has "$T/ED#E225.baf" "Global(\"ED#E2Tob\",\"GLOBAL\",$v)" 'StartDialogNoSet(Player1)' "ED#E225: ED#E2Tob $v is never started"
done
for v in 1 3 5 7 9; do
  has "$T/ED#E25J.d" "Global(\"ED#E2TobRom\",\"GLOBAL\",$v)" "ED#E25J: no romance talk for ED#E2TobRom $v"
  block_has "$T/ED#E225.baf" "Global(\"ED#E2TobRom\",\"GLOBAL\",$v)" 'StartDialogNoSet(Player1)' "ED#E225: ED#E2TobRom $v is never started"
done
# The verdict redeems a fallen Elara and reforges the sword.
has "$T/ED#E25J.d" 'RegainPaladinHood()' "ED#E25J: no redemption"
has "$T/ED#E25J.d" 'GiveItemCreate("ED#DAWN3",Myself,0,0,0)' "ED#E25J: Dawn's Promise +3 is never given"
# Ser Aldric's hostility is always aimed at him, never at the speaker.
hasnot "$T/ED#E25J.d" '~Enemy()' "ED#E25J: a bare Enemy() would turn Elara hostile"
hasnot "$T/ED#ACCT.d" '~Enemy()' "ED#ACCT: hostility not routed through ActionOverride"
has "$T/ED#ACCT.d" 'ReputationGT(Player1,14)' "ED#ACCT: no Reputation check for the peaceful ending"
# Creatures and the sword.
python3 "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/ED#E2T.CRE" xp=2500000 level=12 thac0=9 hp_max=77 default_script= >/dev/null ||
  { echo "check: ED#E2T.CRE stats differ from the design"; FAILED=1; }
python3 - "$GAME_DIR/override/ED#DAWN3.ITM" <<'PY' || { echo "check: ED#DAWN3.ITM is not +3 or does not apply ED#DAWN3.EFF"; FAILED=1; }
import struct, sys
d = open(sys.argv[1], 'rb').read()
u = lambda o, f='<I': struct.unpack(f, d[o:o + struct.calcsize(f)])[0]
ab, fx = u(0x64), u(0x6a)
ok = u(0x60) == 3 and u(ab + 0x14, '<h') == 3 and u(ab + 0x1a, '<h') == 3
i = u(ab + 0x20, '<H')
ok = ok and any(u(fx + (i + k) * 0x30, '<H') == 177 and d[fx + (i + k) * 0x30 + 0x14:][:8] == b'ED#DAWN3'
                for k in range(u(ab + 0x1e, '<H')))
sys.exit(0 if ok else 1)
PY

[ "$FAILED" = 0 ] || exit 1
echo "checks: OK"
