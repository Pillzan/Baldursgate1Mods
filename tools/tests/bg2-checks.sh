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

# --- The order's hearing (Task 5 review fixes) -------------------------------
# a. Ser Aldric is created again while he is missing and not dead; if he dies
#    before the hearing the quest ends as a win.
has "$E2" '!InMyArea("ED#ACCU")'          "ED#E2.BCS: the accuser is not re-created when missing"
has "$E2" '!Dead("ED#ACCU")'              "ED#E2.BCS: accuser creation does not check his death"
has "$E2" 'Dead("ED#ACCU")'               "ED#E2.BCS: no win when the accuser dies before the hearing"
has "$J"  'Global("ED#E2AccuDead","GLOBAL",1)' "ED#E2J: no line for the accuser's death"
#    The same if Prelate Wessalen dies before the hearing.
has "$E2" 'Dead("hprelate")'              "ED#E2.BCS: no win when the Prelate dies before the hearing"
has "$J"  'Global("ED#E2PrelateDead","GLOBAL",1)' "ED#E2J: no line for the Prelate's death"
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
[ "$ENDS" -ge 6 ] || { echo "check: ED#E2J has $ENDS kind romance endings (want 6, talks 1-6)"; FAILED=1; }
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

[ "$FAILED" = 0 ] || exit 1
echo "checks: OK"
