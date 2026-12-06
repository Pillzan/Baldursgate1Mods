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
for f in ED#E2.BCS ED#MSGR.BCS ED#ACCU.BCS ED#E2J.DLG; do
  cp "$GAME_DIR/override/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  out/ED#E2.BCS out/ED#MSGR.BCS out/ED#ACCU.BCS out/ED#E2J.DLG --out out >/dev/null 2>&1)
E2="$WORK/out/ED#E2.baf"; MSGR="$WORK/out/ED#MSGR.baf"; J="$WORK/out/ED#E2J.d"
for f in "$E2" "$MSGR" "$J"; do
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
has "$J" 'FadeToColor('                    "ED#E2J: no fade to black for the bedroll"
has "$J" 'FadeFromColor('                  "ED#E2J: no fade back from black"
has "$J" 'Global("ED#E2RomBye","GLOBAL",1)' "ED#E2J: no withdrawal line"
has "$E2" 'IncrementGlobal("ED#E2Rom","GLOBAL",1)' "ED#E2.BCS: the romance counter is never raised"
has "$E2" 'SetGlobal("ED#E2RomActive","GLOBAL",3)' "ED#E2.BCS: no withdrawal"
# Another romance counts only once committed (2), not at 1.
for g in Aerie Anomen Jaheira Viconia Neera Dorn Rasaad Hexxat; do
  has "$E2" "Global(\"${g}RomanceActive\",\"GLOBAL\",2)" "ED#E2.BCS: withdrawal does not check ${g}RomanceActive 2"
  has "$J"  "Global(\"${g}RomanceActive\",\"GLOBAL\",2)" "ED#E2J: romance start does not check ${g}RomanceActive 2"
  hasnot "$E2" "Global(\"${g}RomanceActive\",\"GLOBAL\",1)" "ED#E2.BCS: ${g}RomanceActive 1 still counts as another romance"
  hasnot "$J"  "Global(\"${g}RomanceActive\",\"GLOBAL\",1)" "ED#E2J: ${g}RomanceActive 1 still blocks the romance start"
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


[ "$FAILED" = 0 ] || exit 1
echo "checks: OK"
