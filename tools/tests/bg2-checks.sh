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
# ED#E2P and BALDUR (the SoA world script, bg2/baf/vigil.baf on top) for the
# vigil checks in wave3-gate.py.
for f in ED#E2.BCS ED#MSGR.BCS ED#ACCU.BCS ED#E2J.DLG ED#ACCU.DLG ED#E2P.DLG BALDUR.BCS; do
  cp "$GAME_DIR/override/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  out/ED#E2.BCS out/ED#MSGR.BCS out/ED#ACCU.BCS out/ED#E2J.DLG out/ED#ACCU.DLG \
  out/ED#E2P.DLG out/BALDUR.BCS --out out >/dev/null 2>&1)
E2="$WORK/out/ED#E2.baf"; MSGR="$WORK/out/ED#MSGR.baf"; J="$WORK/out/ED#E2J.d"
ACCU="$WORK/out/ED#ACCU.d"
for f in "$E2" "$MSGR" "$J" "$ACCU"; do
  [ -s "$f" ] || { echo "check: could not decompile $(basename "$f")"; exit 1; }
done

# Banters and interjections (Task 7): Elara's banter file, the companions'
# banter files and the interjection targets as installed (out/), and the
# vanilla targets straight from the game's BIFFs (van/), to compare state counts.
BANTER_FILES="BKELDOR BJAHEIR BMINSC BIMOEN2 BAERIE BANOMEN BVICONI BEDWIN BMAZZY BSAREV25 BJAHEI25 BJAN BNALIA BVALYGA BHAERDA BCERND BKORGAN"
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
  /usr/bin/awk -v say="$tc_say" -v m="$tc_match" -v ex="${TC_EXCLUDE:-}" -v req="$(printf '%s\t' "$@")" '
    BEGIN { nr = split(req, r, "\t"); if (r[nr] == "") nr-- }
    /^IF / || /^IF ~/ { instate = (say == ""); intr = 0 }
    /^  SAY / { instate = (say == "" || index($0, say) > 0) }
    /^  IF ~/ { intr = 1; t = "" }
    intr { t = t $0 "\n"
      if ($0 ~ /(GOTO [0-9]+|EXTERN ~[^~]*~ [0-9]+|EXIT)[ \t]*$/) {
        intr = 0
        if (instate && index(t, m) && (ex == "" || !index(t, ex))) {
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
python3 -I "$REPO_DIR/tools/tests/soa-flirt-gate.py" talk1 "$J" || FAILED=1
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
# Skip that block when counting. The optional mature scenes (component 4) put
# blocks above it too, none of which reads PartyRested() while ED#E2Rom is 27
# (their offer needs it above 27); skip those as well.
/usr/bin/awk '/^IF/ { n++; skip = 0 } /GlobalGT\("Chapter","GLOBAL",7\)/ { skip = 1 } /ED#Mature/ { skip = 1 }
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
# (the mature scenes of component 4 fade too; they are not talk 14)
TC_EXCLUDE='ED#Mature' trans_check "$J" "ED#E2J: the bedroll fade leaves ED#E2RomNight set" \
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
#   banters: one state per companion line of its CHAINs (conditional lines too;
#   the arc chains in arc.d add 5 to BKELDOR and 6 to BANOMEN; the knight
#   variants of the Keldorn 1/3, Anomen, Minsc, Keldorn 2 and Viconia banters add
#   9 to BKELDOR, 4 to BANOMEN and 1 each to BMINSC and BVICONI);
#   the six banters of banters2.d (v0.13.0) add their companion's lines: 4 to
#   BJAN, BNALIA, BVALYGA and BCERND, 7 to BHAERDA and BKORGAN (their status
#   variants are 3 of those lines each);
#   interjections: none (her lines go to ED#E2J); HPRELATE: the 15 states of quest.d.
for pair in BKELDOR:28 BJAHEIR:4 BMINSC:5 BIMOEN2:5 BAERIE:4 BANOMEN:14 BVICONI:6 BEDWIN:4 BMAZZY:4 \
            BJAN:4 BNALIA:4 BVALYGA:4 BHAERDA:7 BCERND:4 BKORGAN:7 \
            BODHI:0 GAELAN:0 ARAN:0 PPIRENI2:0 HENDAK:0 MARIA:0 PPSAEM2:0 HPRELATE:15; do
  f=${pair%%:*}; added=${pair#*:}
  van=$(states "$WORK/van/$f.d"); now=$(states "$WORK/out/$f.d")
  [ "$now" = $((van + added)) ] ||
    { echo "check: $f.DLG has $now states, want $van vanilla + $added added"; FAILED=1; }
done
# ED#E2B: her 35 banter lines, 3 of them openers (Keldorn 2, Minsc, Aerie), plus
# the SoA arc banters (arc.d): 46 states, and the 8 states of the knight variants
# (Keldorn 1 and 3, Anomen) and the knight ending of arc stage 5: 90 in all (a multi-line SAY decompiles to one state
# per line) and 4 openers (the player banters of stage 3, 4 and 5, and Mazzy);
# banters2.d adds 23 states (her lines of the six new banters: Jan 3, Nalia 5,
# Valygar 3, Haer'Dalis 4, Cernd 4, Korgan 4) and 2 openers (Nalia, Cernd).
B="$WORK/out/ED#E2B.d"
[ "$(states "$B")" = 113 ] || { echo "check: ED#E2B has $(states "$B") states (want 113)"; FAILED=1; }
OPEN=$(/usr/bin/grep -c '^IF ~[^~]' "$B")
[ "$OPEN" = 9 ] || { echo "check: ED#E2B has $OPEN opening states (want 9)"; FAILED=1; }
# One global per banter, set in the file of the line that opens it.
for pair in BKELDOR:Keldorn1 ED#E2B:Keldorn2 BKELDOR:Keldorn3 BJAHEIR:Jaheira ED#E2B:Minsc \
            BIMOEN2:Imoen ED#E2B:Aerie BANOMEN:Anomen BVICONI:Viconia BEDWIN:Edwin \
            BJAN:Jan ED#E2B:Nalia BVALYGA:Valygar BHAERDA:HaerDalis ED#E2B:Cernd BKORGAN:Korgan; do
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

# --- Caravan quest, act 2: Ammon Varrel, the warehouse and the Bulwark --------
# Decompiled like the files above. A missing file fails its own assertions
# (an empty stand-in is used) instead of stopping the run.
mkdir "$WORK/car"
for f in ED#VARR.DLG ED#VARR.BCS ED#VARRM.BCS AR0318.BCS AR0300.BCS; do
  if cp "$GAME_DIR/override/$f" "$WORK/car/" 2>/dev/null; then :; else
    echo "check: override/$f missing"; FAILED=1
  fi
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  $(cd "$WORK/car" && for f in *; do printf 'car/%s ' "$f"; done) --out car >/dev/null 2>&1 </dev/null)
V="$WORK/car/ED#VARR.d"; VB="$WORK/car/ED#VARR.baf"; VM="$WORK/car/ED#VARRM.baf"
WH="$WORK/car/AR0318.baf"; DK="$WORK/car/AR0300.baf"
for f in "$V" "$VB" "$VM" "$WH" "$DK"; do [ -s "$f" ] || { echo "check: could not decompile $(basename "$f")"; FAILED=1; : > "$f"; }; done
[ -z "${ED_CHECK_KEEP:-}" ] || cp "$V" "$VB" "$VM" "$WH" "$DK" "$ED_CHECK_KEEP"/ 2>/dev/null
# The choice: three player replies set ED#E2Varrel 1 (kill), 2 (the Council's
# guard) and 3 (spared for the shield).
for v in 1 2 3; do
  trans_check "$V" "ED#VARR: no player reply sets ED#E2Varrel $v" \
    "" "SetGlobal(\"ED#E2Varrel\",\"GLOBAL\",$v)" 'REPLY'
done
# Every line of Elara's in his dialogue is reached only while she can talk.
trans_check "$V" "ED#VARR: a transition into Elara's lines (ED#E2J) does not check IsValidForPartyDialogue(\"ED#E2\")" \
  "" 'EXTERN ~ED#E2J~' 'IsValidForPartyDialogue("ED#E2")'
# Her line before the choice has one variant per ED#E2Hask value 1-5.
for v in 1 2 3 4 5; do
  trans_check "$V" "ED#VARR: no pre-choice line of Elara's for ED#E2Hask $v" \
    "" "Global(\"ED#E2Hask\",\"GLOBAL\",$v)" 'IsValidForPartyDialogue("ED#E2")' 'EXTERN ~ED#E2J~'
done
# The shield is given only by her close (ED#E2J), never by his dialogue.
hasnot "$V" 'GiveItemCreate(' "ED#VARR: his dialogue gives an item (the shield comes from Elara's close only)"
# The warehouse (AR0318) creates Varrel and his men once, while the lead is
# heard and Elara is in the party, and closes the choice if he dies first.
block_has_all "$WH" "AR0318.BCS: no one-time spawn of Varrel on ED#E2Caravan 4 with Elara in the party" \
  'Global("ED#E2CarSpawned","GLOBAL",0)' 'Global("ED#E2Caravan","GLOBAL",4)' 'InParty("ED#E2")' \
  'SetGlobal("ED#E2CarSpawned","GLOBAL",1)' 'CreateCreature("ED#VARR",' 'CreateCreature("ED#VARRM",' 'CreateCreature("ED#VARRW",'
# The Docks (AR0300) mark the warehouse door with a map note once, while the
# lead is heard (ED#E2Caravan 4, latched by ED#E2CarNote). WeiDU decompiles
# AddMapNote (action 308) as AddMapNoteColor(...,DEFAULT).
block_has_all "$DK" "AR0300.BCS: no one-time map note at the warehouse door on ED#E2Caravan 4" \
  'Global("ED#E2CarNote","GLOBAL",0)' 'Global("ED#E2Caravan","GLOBAL",4)' \
  'SetGlobal("ED#E2CarNote","GLOBAL",1)' 'AddMapNote' '([1705.535],'
block_has_all "$WH" "AR0318.BCS: Varrel's death before the choice does not set ED#E2Varrel 1" \
  'Dead("ED#VARR")' 'Global("ED#E2Varrel","GLOBAL",0)' 'SetGlobal("ED#E2Varrel","GLOBAL",1)'
# Varrel waits for his men (shared death variable ED#VARRM, five men) on 2 and
# leaves at once on 3; his men turn hostile on 1 and 2 and leave on 3.
block_has_all "$VB" "ED#VARR.BCS: on ED#E2Varrel 2 he does not leave once his five men are dead" \
  'Global("ED#E2Varrel","GLOBAL",2)' 'NumDeadGT("ED#VARRM",4)' 'EscapeArea()'
block_has_all "$VB" "ED#VARR.BCS: on ED#E2Varrel 3 he does not leave" \
  'Global("ED#E2Varrel","GLOBAL",3)' 'EscapeArea()'
block_has_all "$VM" "ED#VARRM.BCS: his men do not turn hostile on ED#E2Varrel 1 and 2" \
  'Global("ED#E2Varrel","GLOBAL",1)' 'Global("ED#E2Varrel","GLOBAL",2)' 'Enemy()'
block_has_all "$VM" "ED#VARRM.BCS: his men do not leave on ED#E2Varrel 3" \
  'Global("ED#E2Varrel","GLOBAL",3)' 'EscapeArea()'
# Her close (ED#E2J): one entry state per outcome, each setting ED#E2Caravan
# 4 -> 6 (nothing else), closing the journal, giving XP and the shield.
for v in 1 2 3; do
  # The decompiler writes one trigger per line: the state's first trigger line
  # is Caravan 4 and its next line Varrel $v.
  c=$(/usr/bin/awk -v v="Global(\"ED#E2Varrel\",\"GLOBAL\",$v)" '
    p && index($0, v) == 1 { n++ }
    { p = ($0 ~ /^IF ~ *Global\("ED#E2Caravan","GLOBAL",4\)$/) }
    END { print n + 0 }' "$J")
  [ "$c" = 1 ] || { echo "check: ED#E2J has $c close states for ED#E2Varrel $v (want 1)"; FAILED=1; }
done
trans_check "$J" "ED#E2J: a close reply does not restart the timer, close the journal, give XP and the shield" \
  "" 'SetGlobal("ED#E2Caravan","GLOBAL",6)' 'RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",' 'SOLVED_JOURNAL' \
  'AddexperienceParty(15000)' 'GiveItemCreate("ED#BULWK","ED#E2",1,0,0)'
SHIELD=$(/usr/bin/grep -c 'GiveItemCreate("ED#BULWK"' "$J")
[ "$SHIELD" = 3 ] || { echo "check: ED#E2J gives the shield $SHIELD times (want 3: once per outcome)"; FAILED=1; }
hasnot "$J" 'SetGlobal("ED#E2Caravan","GLOBAL",5)' "ED#E2J: something sets the unused ED#E2Caravan 5"
# Her override script starts the close: a start block (no raise), safe to talk.
block_has_all "$E2" "ED#E2.BCS: no safe start block for the caravan close after the shield deal (Caravan 4, Varrel 3)" \
  'Global("ED#E2Caravan","GLOBAL",4)' 'Global("ED#E2Varrel","GLOBAL",3)' 'IsValidForPartyDialogue(Myself)' \
  'IsValidForPartyDialogue(Player1)' 'CombatCounter(0)' '!See([ENEMY])' 'StartDialogNoSet(Player1)'
blocks_with_need "$E2" "ED#E2.BCS: a caravan close block raises a counter" \
  'Global("ED#E2Varrel","GLOBAL",3)' 'Global("ED#E2Caravan","GLOBAL",4)' 'StartDialogNoSet(Player1)'
# Review fix: leaving the warehouse no longer closes the quest.
hasnot "$E2" '!AreaCheck("AR0318")' "ED#E2.BCS: leaving the warehouse still closes the caravan quest"
# Fix round 1: on the kill outcome the close needs Varrel dead (never while he
# is alive and hostile in the warehouse), and his men's stand-guard block does
# not run once they are leaving (it would cancel EscapeArea()).
block_has_all "$E2" "ED#E2.BCS: no close start block for the kill outcome that needs Varrel and his men dead" \
  'Global("ED#E2Varrel","GLOBAL",1)' 'Dead("ED#VARR")' 'NumDeadGT("ED#VARRM",4)' 'StartDialogNoSet(Player1)'
blocks_with_need "$E2" "ED#E2.BCS: a close start block for the kill outcome does not need Varrel dead" \
  'Global("ED#E2Varrel","GLOBAL",1)' 'StartDialogNoSet(' 'Dead("ED#VARR")'
blocks_with_need "$VM" "ED#VARRM.BCS: the stand-guard block still runs once the men are leaving" \
  'Allegiance(Myself,NEUTRAL)' 'NoAction()' 'Global("ED#VarrMLeaving","LOCALS",0)'
hasnot "$VM" 'Heard("ED#VARRM"' "ED#VARRM.BCS: listens for shouts by the shared name instead of [ANYONE]"

# The Bulwark: SHLD05 (Large Shield) made +2, save vs. death +1, Remove Fear
# on the party once per day, usable only by ED#E2; flags keep it movable.
python3 - "$GAME_DIR/override/ED#BULWK.ITM" <<'PY' || { echo "check: ED#BULWK.ITM is not the designed shield (+2, AC, save vs. death, daily Remove Fear on the party, ED#E2 only, movable)"; FAILED=1; }
import struct, sys
try:
    d = open(sys.argv[1], 'rb').read()
except OSError:
    sys.exit(1)
u = lambda o, f='<I': struct.unpack(f, d[o:o + struct.calcsize(f)])[0]
fx = u(0x6a)
eff = lambda i: (u(fx + i * 0x30, '<H'), d[fx + i * 0x30 + 2], u(fx + i * 0x30 + 4, '<i'), u(fx + i * 0x30 + 8),
                 d[fx + i * 0x30 + 0x14:fx + i * 0x30 + 0x1c].rstrip(b'\0'))
eq = [eff(u(0x6e, '<H') + k) for k in range(u(0x70, '<H'))]
ok = u(0x60) == 2 and u(0x1c, '<H') == 12 and (u(0x18) & 0x4c) == 0x4c and not (u(0x18) & 0x13)
ok = ok and (0, 1, 3, 0, b'') in [(o, t, p1, p2, b'') for (o, t, p1, p2, r) in eq]      # AC +3
ok = ok and any(o == 33 and p1 == 1 and p2 == 0 for (o, t, p1, p2, r) in eq)            # save vs. death +1
ok = ok and any(o == 319 and p2 == 11 and r == b'ED#E2' for (o, t, p1, p2, r) in eq)    # ED#E2 only
ab = u(0x64)
heads = [ab + k * 0x38 for k in range(u(0x68, '<H'))]
def daily_party_fear(h):
    if d[h] != 3 or u(h + 0x22, '<H') != 1 or u(h + 0x24, '<H') != 3 or not (u(h + 0x26) & 0x800):
        return False
    hx = [eff(u(h + 0x20, '<H') + k) for k in range(u(h + 0x1e, '<H'))]
    return any(o == 161 and t == 3 for (o, t, p1, p2, r) in hx)
ok = ok and any(daily_party_fear(h) for h in heads)
sys.exit(0 if ok else 1)
PY

# Her CRE has no default script. DPLAYER2 there would start the leave-party
# dialogue (ED#E2P) as soon as she is created, before she ever joined.
python3 "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/ED#E2.CRE" default_script= >/dev/null ||
  { echo "check: ED#E2.CRE has a default script (want none)"; FAILED=1; }

# ---------------------------------------------------------------------------
# Throne of Bhaal (component 2)
# ---------------------------------------------------------------------------
TOB_FILES="ED#E225.BCS ED#ACCT.BCS ED#E2.BCS AR4500.BCS AR6200.BCS FATESP.DLG ED#E25J.DLG ED#E25P.DLG ED#E25B.DLG ED#ACCT.DLG AR5000.BCS ED#LANF.BCS ED#LANM.BCS ED#ELTM.BCS"
mkdir "$WORK/tob"
for f in $TOB_FILES; do
  cp "$GAME_DIR/override/$f" "$WORK/tob/" || { echo "check: override/$f missing"; exit 1; }
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  $(for f in $TOB_FILES; do printf 'tob/%s ' "$f"; done) --out tob >/dev/null 2>&1 </dev/null)
T="$WORK/tob"
for f in ED#E225.baf ED#ACCT.baf ED#E2.baf AR4500.baf AR6200.baf FATESP.d ED#E25J.d ED#E25P.d ED#E25B.d ED#ACCT.d AR5000.baf ED#LANF.baf ED#LANM.baf ED#ELTM.baf; do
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
# ---------------------------------------------------------------------------
# Life-arc counter ED#Arc: the floors of SoA (20, 30, 40) in ED#E2.BCS and of
# ToB (50) in ED#E225.BCS only. Chapters are SoA's own here (ed_ch_n = n).
# ---------------------------------------------------------------------------
. "$REPO_DIR/tools/tests/arc-gate.sh"
arc_floor "$T/ED#E2.baf" 20 'GlobalGT("Chapter","GLOBAL",1)' || FAILED=1
arc_floor "$T/ED#E2.baf" 30 'GlobalGT("Chapter","GLOBAL",3)' 'GlobalGT("ED#E2Quest","GLOBAL",1)' || FAILED=1
arc_floor "$T/ED#E2.baf" 40 'GlobalGT("Chapter","GLOBAL",5)' 'GlobalGT("ED#E2Quest","GLOBAL",1)' 'GlobalGT("ED#Arc","GLOBAL",30)' || FAILED=1
arc_floor "$T/ED#E225.baf" 50 || FAILED=1
arc_no_set "$T/ED#E2.baf" 50 || FAILED=1
arc_no_set "$T/ED#E225.baf" 20 || FAILED=1
arc_no_set "$T/ED#E225.baf" 30 || FAILED=1
arc_no_set "$T/ED#E225.baf" 40 || FAILED=1
arc_min_gate "$WORK/out/ED#E2B.d" 20 || FAILED=1
arc_open_free "$WORK/out/ED#E2B.d" || FAILED=1
arc_hearing_variants "$WORK/out/ED#E2B.d" || FAILED=1
arc_opener_has "$WORK/out/BANOMEN.d" Anomen1 'Global("AnomenIsKnight","GLOBAL",1)' || FAILED=1
# SoA arc banters (bg2/dlg/arc.d): the three player banters in ED#E2B at exact
# ED#Arc values, each raising it by one; the three companion chains gate on the
# stage (GlobalGT S-1) and on their own played-once global, and never set ED#Arc.
for v in 20 30 40; do
  arc_player_states "$WORK/out/ED#E2B.d" $v 1 'IsValidForPartyDialogue("ED#E2")' 'See("ED#E2")' 'CombatCounter(0)' '!See([ENEMY])' || FAILED=1
done
for spec in BKELDOR:Keldorn1:19 BANOMEN:Anomen1:29 ED#E2B:Mazzy1:39; do
  f=${spec%%:*}; r=${spec#*:}; g=${r%%:*}; n=${r#*:}
  has "$WORK/out/$f.d" "SetGlobal(\"ED#ArcB$g\",\"GLOBAL\",1)" "$f: arc banter ED#ArcB$g is not opened here"
  /usr/bin/awk -v a="Global(\"ED#ArcB$g\",\"GLOBAL\",0)" -v b="GlobalGT(\"ED#Arc\",\"GLOBAL\",$n)" -v c="SetGlobal(\"ED#ArcB$g\",\"GLOBAL\",1)" '
    /^IF/ { x = y = z = 0 }
    { if (index($0, a)) x = 1; if (index($0, b)) y = 1; if (index($0, c)) z = 1 }
    /^END/ { if (x && y && z) found = 1 }
    END { exit !found }' "$WORK/out/$f.d" || { echo "check: $f: arc banter ED#ArcB$g is not gated on ED#Arc above $n"; FAILED=1; }
done
for f in BKELDOR BANOMEN BMAZZY; do
  hasnot "$WORK/out/$f.d" 'SetGlobal("ED#Arc",' "$f: a companion arc banter sets ED#Arc"
done
arc_min_gate "$T/ED#E25B.d" 50 || FAILED=1
# ToB arc banters (tob/dlg/arc.d, stage 6): two with the player in ED#E25B at ED#Arc
# 50 and 51, each raising it by one; Sarevok (BSAREV25, above 49) and Jaheira
# (BJAHEI25, above 51, after both player banters) open their own chains, gated on the stage and on their
# played-once global, and never set ED#Arc. No opening state reads the romance
# or the hearing, so an ended romance or a fallen Elara still plays them; banter 2
# reads ED#E2RomActive only inside the dialogue, for its closing line.
arc_player_states "$T/ED#E25B.d" 50 2 'IsValidForPartyDialogue("ED#E2")' 'See("ED#E2")' 'CombatCounter(0)' '!See([ENEMY])' || FAILED=1
for spec in BSAREV25:Sarevok1:49 BJAHEI25:Jaheira1:51; do
  f=${spec%%:*}; r=${spec#*:}; g=${r%%:*}; n=${r#*:}
  has "$WORK/out/$f.d" "SetGlobal(\"ED#ArcB$g\",\"GLOBAL\",1)" "$f: arc banter ED#ArcB$g is not opened here"
  /usr/bin/awk -v a="Global(\"ED#ArcB$g\",\"GLOBAL\",0)" -v b="GlobalGT(\"ED#Arc\",\"GLOBAL\",$n)" -v c="SetGlobal(\"ED#ArcB$g\",\"GLOBAL\",1)" '
    /^IF/ { x = y = z = 0 }
    { if (index($0, a)) x = 1; if (index($0, b)) y = 1; if (index($0, c)) z = 1 }
    /^END/ { if (x && y && z) found = 1 }
    END { exit !found }' "$WORK/out/$f.d" || { echo "check: $f: arc banter ED#ArcB$g is not gated on ED#Arc above $n"; FAILED=1; }
  hasnot "$WORK/out/$f.d" 'SetGlobal("ED#Arc",' "$f: a companion arc banter sets ED#Arc"
done
arc_open_free "$T/ED#E25B.d" || FAILED=1
arc_exclusive_fallbacks "$T/ED#E25B.d" || FAILED=1
arc_exclusive_fallbacks "$WORK/out/ED#E2B.d" 'ED#E2Quest","GLOBAL",3' || FAILED=1
# ToB banter 2 is spaced from banter 1 by a real-time timer; its romance closing line
# also needs no open rivalry (IS#RivFreeze 0); Jaheira's chain needs both banters played
arc_state_body_has "$T/ED#E25B.d" 50 'RealSetGlobalTimer("ED#ArcTobT"' || FAILED=1
arc_player_states "$T/ED#E25B.d" 51 1 'RealGlobalTimerExpired("ED#ArcTobT","GLOBAL")' || FAILED=1
has "$T/ED#E25B.d" 'Global("IS#RivFreeze","GLOBAL",0)' "ED#E25B: the romance closing line of arc banter 2 does not check IS#RivFreeze 0"
has "$T/ED#E25B.d" 'Global("ED#E2RomActive","GLOBAL",1)' "ED#E25B: arc banter 2 has no line for an active romance"
arc_played_once "$WORK/out" "$T" || FAILED=1

# Epilogues: four TextScreen blocks, each continuing to the vanilla ones, and
# four more for a finished act 3 (ED#E2TobCar 3) placed before them.
for n in 1 2 3 4 5 6 7 8; do
  block_has "$T/AR6200.baf" "TextScreen(\"ED#EP$n\")" 'Continue()' "AR6200: epilogue ED#EP$n missing or does not continue"
  /usr/bin/grep -q '^\*ED#ELARL' "$GAME_DIR/override/ED#EP$n.2DA" || { echo "check: ED#EP$n.2DA has no portrait background"; FAILED=1; }
done
for n in 5 6 7 8; do
  block_has "$T/AR6200.baf" "TextScreen(\"ED#EP$n\")" 'Global("ED#E2TobCar","GLOBAL",3)' "AR6200: epilogue ED#EP$n is not gated on ED#E2TobCar 3"
  a=$(/usr/bin/grep -n "TextScreen(\"ED#EP$n\")" "$T/AR6200.baf" | head -1 | cut -d: -f1)
  b=$(/usr/bin/grep -n "TextScreen(\"ED#EP$((n-4))\")" "$T/AR6200.baf" | head -1 | cut -d: -f1)
  [ -n "$a" ] && [ -n "$b" ] && [ "$a" -lt "$b" ] || { echo "check: AR6200: ED#EP$n does not come before ED#EP$((n-4))"; FAILED=1; }
done
# ED#EP1-ED#EP4 exclude a finished act 3, so the two sets never both show
# (each block continues to the next).
for n in 1 2 3 4; do
  block_has "$T/AR6200.baf" "TextScreen(\"ED#EP$n\")" '!Global("ED#E2TobCar","GLOBAL",3)' "AR6200: epilogue ED#EP$n does not exclude ED#E2TobCar 3 (both epilogues would show)"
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

# --- Caravan quest carried into ToB (v0.5.0, Task 1) ---------------------------
# An unfinished SoA caravan track is closed in ToB: 2, 3 (the unplayed lead)
# and 4 become 9 with the SoA journal entry erased and a closing entry added;
# the trail-lost entry and the shield-gone entry are different strings. 1 (the
# opener never played, no journal entry yet) becomes 9 silently.
block_has_all "$T/ED#E225.baf" "ED#E225: ED#E2Caravan 1 is not closed in ToB (9)" \
  'Global("ED#E2Caravan","GLOBAL",1)' 'InParty(Myself)' 'SetGlobal("ED#E2Caravan","GLOBAL",9)'
/usr/bin/awk '
  /^IF/ { c1 = j = 0 }
  { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
    if (t == "Global(\"ED#E2Caravan\",\"GLOBAL\",1)") c1 = 1 }
  /JournalEntry\(/ { j = 1 }
  /^END/ { if (c1 && j) bad = 1 }
  END { exit bad }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: closing ED#E2Caravan 1 in ToB touches the journal (want silent)"; FAILED=1; }
for v in 2 3 4; do
  block_has_all "$T/ED#E225.baf" "ED#E225: ED#E2Caravan $v is not closed in ToB (9, SoA journal erased, closing entry added)" \
    "Global(\"ED#E2Caravan\",\"GLOBAL\",$v)" 'InParty(Myself)' 'SetGlobal("ED#E2Caravan","GLOBAL",9)' \
    'EraseJournalEntry(' 'AddJournalEntry(' 'QUEST_DONE'
done
/usr/bin/awk '
  /^IF/ { c2 = c4 = 0; j = "" }
  { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
    if (t == "Global(\"ED#E2Caravan\",\"GLOBAL\",2)") c2 = 1
    if (t == "Global(\"ED#E2Caravan\",\"GLOBAL\",4)") c4 = 1
    if (match(t, /^AddJournalEntry\([0-9]+/)) j = substr(t, RSTART, RLENGTH) }
  /^END/ { if (c2 && j != "") a = j; if (c4 && j != "") b = j }
  END { exit !(a != "" && b != "" && a != b) }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: the ToB closing entries for ED#E2Caravan 1/2 and 4 are not two different strings"; FAILED=1; }
for s in 'The trail of the man in Amn' 'the shield was gone from the warehouse'; do
  /usr/bin/grep -q "$s" "$GAME_DIR/lang/en_US/dialog.tlk" ||
    { echo "check: dialog.tlk lacks the ToB caravan closing entry \"$s\""; FAILED=1; }
done
# The names talk left pending (6 or 7) plays in ToB: 6 -> 7 on the ToB timer
# only while nothing else is ready, 7 is in the start block, and every ToB
# raise block waits while it is ready.
TOB_EXCL=""
for v in 1 3 5 7 9 11 13; do TOB_EXCL="$TOB_EXCL !Global(\"ED#E2Tob\",\"GLOBAL\",$v)"; done
for v in 1 3 5 7 9; do TOB_EXCL="$TOB_EXCL !Global(\"ED#E2TobRom\",\"GLOBAL\",$v)"; done
# shellcheck disable=SC2086
block_has_all "$T/ED#E225.baf" "ED#E225: no raise block 6 -> 7 for the names talk on ED#E2TobTimer that waits for every ready ToB talk" \
  'Global("ED#E2Caravan","GLOBAL",6)' 'InParty(Myself)' 'RealGlobalTimerExpired("ED#E2TobTimer","GLOBAL")' \
  'SetGlobal("ED#E2Caravan","GLOBAL",7)' '!Global("ED#E2Verdict","GLOBAL",1)' $TOB_EXCL
block_has_all "$T/ED#E225.baf" "ED#E225: the start block does not start the names talk (ED#E2Caravan 7, OR(16))" \
  'Global("ED#E2Caravan","GLOBAL",7)' 'OR(16)' 'IsValidForPartyDialogue(Player1)' 'CombatCounter(0)' 'StartDialogNoSet(Player1)'
/usr/bin/awk '
  /^IF/ { raise = 0; c7 = 0 }
  index($0, "IncrementGlobal(\"ED#E2Tob\",\"GLOBAL\",1)") || index($0, "IncrementGlobal(\"ED#E2TobRom\",\"GLOBAL\",1)") { raise = 1 }
  { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
    if (t == "!Global(\"ED#E2Caravan\",\"GLOBAL\",7)") c7 = 1 }
  /^END/ { if (raise) { seen++; if (!c7) bad = 1 } }
  END { exit (bad || seen < 6) }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: a ToB friendship or romance raise block does not wait for the ready names talk (ED#E2Caravan 7)"; FAILED=1; }
c=$(/usr/bin/grep -c '^IF ~ *Global("ED#E2Caravan","GLOBAL",7)' "$T/ED#E25J.d")
[ "$c" = 1 ] || { echo "check: ED#E25J has $c entry states for ED#E2Caravan 7 (want 1)"; FAILED=1; }
trans_check "$T/ED#E25J.d" "ED#E25J: a names talk reply does not end the track (8) and restart ED#E2TobTimer" \
  "" 'SetGlobal("ED#E2Caravan","GLOBAL",8)' 'RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",'
hasnot "$T/ED#E25J.d" 'ED#E2TalkTimer' "ED#E25J: restarts the SoA timer ED#E2TalkTimer"

# --- The collector, act 3: the lead talk (v0.5.0, Task 2) ---------------------
# ED#E2TobCar 0 -> 1 on the ToB timer in Chapter 9 outside the pocket plane,
# only while nothing else is ready (every odd ToB talk, the verdict, a pending
# caravan close or names talk: ED#E2Caravan 4, 6, 7).
# shellcheck disable=SC2086
block_has_all "$T/ED#E225.baf" "ED#E225: no lead raise block ED#E2TobCar 0 -> 1 (InParty, ToB timer, Chapter 9, not AR4500, nothing else ready, no pending caravan talk)" \
  'Global("ED#E2TobCar","GLOBAL",0)' 'InParty(Myself)' 'RealGlobalTimerExpired("ED#E2TobTimer","GLOBAL")' \
  'Global("Chapter","GLOBAL",9)' '!AreaCheck("AR4500")' '!Global("ED#E2Verdict","GLOBAL",1)' \
  '!Global("ED#E2Caravan","GLOBAL",4)' '!Global("ED#E2Caravan","GLOBAL",6)' '!Global("ED#E2Caravan","GLOBAL",7)' \
  'SetGlobal("ED#E2TobCar","GLOBAL",1)' $TOB_EXCL
# The lead ranks above the romance and friendship talks: its raise block comes
# before the first romance raise block.
/usr/bin/awk '
  index($0, "SetGlobal(\"ED#E2TobCar\",\"GLOBAL\",1)") && !lead { lead = NR }
  index($0, "IncrementGlobal(\"ED#E2TobRom\",\"GLOBAL\",1)") && !rom { rom = NR }
  END { exit !(lead && rom && lead < rom) }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: the lead raise block is not above the romance raise blocks"; FAILED=1; }
# Every other raise block (friendship, romance, the names talk 6 -> 7) waits
# while the lead is ready.
/usr/bin/awk '
  /^IF/ { raise = 0; c1 = 0 }
  index($0, "IncrementGlobal(\"ED#E2Tob\",\"GLOBAL\",1)") || index($0, "IncrementGlobal(\"ED#E2TobRom\",\"GLOBAL\",1)") ||
    index($0, "SetGlobal(\"ED#E2Caravan\",\"GLOBAL\",7)") { raise = 1 }
  { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
    if (t == "!Global(\"ED#E2TobCar\",\"GLOBAL\",1)") c1 = 1 }
  /^END/ { if (raise) { seen++; if (!c1) bad = 1 } }
  END { exit (bad || seen < 7) }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: a raise block does not wait for the ready lead (!Global(\"ED#E2TobCar\",\"GLOBAL\",1))"; FAILED=1; }
block_has_all "$T/ED#E225.baf" "ED#E225: the start block does not start the lead (ED#E2TobCar 1, OR(16))" \
  'Global("ED#E2TobCar","GLOBAL",1)' 'OR(16)' 'IsValidForPartyDialogue(Player1)' 'CombatCounter(0)' 'StartDialogNoSet(Player1)'
# ED#E25J: one entry state; the shield, warehouse and retold variants; the
# Varrel lines; every reply ends the lead (2), records the shield, restarts the
# timer, reveals the area and adds the journal entry.
c=$(/usr/bin/grep -c '^IF ~ *Global("ED#E2TobCar","GLOBAL",1)' "$T/ED#E25J.d")
[ "$c" = 1 ] || { echo "check: ED#E25J has $c entry states for ED#E2TobCar 1 (want 1)"; FAILED=1; }
has "$T/ED#E25J.d" 'PartyHasItem("ED#BULWK")' "ED#E25J: the lead has no shield-in-party branch"
has "$T/ED#E25J.d" '!PartyHasItem("ED#BULWK")' "ED#E25J: the lead has no shield-lost branch"
has "$T/ED#E25J.d" '!GlobalGT("ED#E2Caravan","GLOBAL",2)' "ED#E25J: the lead has no self-contained variant for a player who never heard of the Bulwark"
for v in 1 2 3; do
  has "$T/ED#E25J.d" "Global(\"ED#E2Varrel\",\"GLOBAL\",$v)" "ED#E25J: the lead has no line for ED#E2Varrel $v"
done
has "$T/ED#E25J.d" '!GlobalGT("ED#E2Varrel","GLOBAL",0)' "ED#E25J: the lead has no line for ED#E2Varrel 0 (Varrel sold it)"
trans_check "$T/ED#E25J.d" "ED#E25J: a lead reply does not end the lead (2), set ED#E2TobCarShield, restart ED#E2TobTimer, reveal Abazigal's Lair and add the journal entry" \
  "" 'SetGlobal("ED#E2TobCar","GLOBAL",2)' 'SetGlobal("ED#E2TobCarShield","GLOBAL",' \
  'RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",' 'RevealAreaOnMap("AR6000")' 'UNSOLVED_JOURNAL'
trans_check "$T/ED#E25J.d" "ED#E25J: a lead reply with the shield does not record it (ED#E2TobCarShield 1)" \
  "" 'SetGlobal("ED#E2TobCarShield","GLOBAL",1)' 'SetGlobal("ED#E2TobCar","GLOBAL",2)'
# The lead plays only while AR6000 can still be reached: Chapter 9 (Chapter 10
# starts in the Throne of Bhaal, AR6200, with no way back), never in the pocket
# plane, the opening dream area or the Throne.
block_has_all "$T/ED#E225.baf" "ED#E225: the lead raise block is not gated on Chapter 9 and away from AR4500, AR4000 and AR6200" \
  'SetGlobal("ED#E2TobCar","GLOBAL",1)' 'Global("Chapter","GLOBAL",9)' '!AreaCheck("AR4500")' '!AreaCheck("AR4000")' '!AreaCheck("AR6200")'
/usr/bin/awk '
  /^IF/ { gt = 0 }
  index($0, "GlobalGT(\"Chapter\",\"GLOBAL\",8)") { gt = 1 }
  index($0, "SetGlobal(\"ED#E2TobCar\",\"GLOBAL\",1)") { if (gt) bad = 1 }
  END { exit bad }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: the lead can still be raised in Chapter 10 (GlobalGT(\"Chapter\",\"GLOBAL\",8))"; FAILED=1; }
for s in 'The Collector' "Abazigal's Lair, east of Amkethran"; do
  /usr/bin/grep -q "$s" "$GAME_DIR/lang/en_US/dialog.tlk" ||
    { echo "check: dialog.tlk lacks the lead's journal text \"$s\""; FAILED=1; }
done

# --- The collector, act 3: the band and the encounter (v0.5.0, Task 3) -------
# Decompiled like the act 2 files. A missing file fails its own assertions (an
# empty stand-in is used) instead of stopping the run.
mkdir "$WORK/col"
for f in ED#COLL.DLG ED#COLL.BCS ED#COLLM.BCS AR6000.BCS; do
  if cp "$GAME_DIR/override/$f" "$WORK/col/" 2>/dev/null; then :; else
    echo "check: override/$f missing"; FAILED=1
  fi
done
if [ -n "$(ls "$WORK/col")" ]; then
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
    $(cd "$WORK/col" && for f in *; do printf 'col/%s ' "$f"; done) --out col >/dev/null 2>&1 </dev/null)
fi
CD="$WORK/col/ED#COLL.d"; CB="$WORK/col/ED#COLL.baf"; CM="$WORK/col/ED#COLLM.baf"; AZ="$WORK/col/AR6000.baf"
for f in "$CD" "$CB" "$CM" "$AZ"; do [ -s "$f" ] || { echo "check: could not decompile $(basename "$f")"; FAILED=1; : > "$f"; }; done
[ -z "${ED_CHECK_KEEP:-}" ] || cp "$CD" "$CB" "$CM" "$AZ" "$ED_CHECK_KEEP"/ 2>/dev/null
# Some transition of a decompiled .d holds every STRING. A STRING starting with
# "=" is matched un-negated: "=NumDeadGT(x)" must not be preceded by "!".
trans_exists() { # FILE DESCRIPTION STRING...
  te_file=$1; te_desc=$2; shift 2
  /usr/bin/awk -v req="$(printf '%s\t' "$@")" '
    BEGIN { nr = split(req, r, "\t"); if (r[nr] == "") nr-- }
    /^  IF ~/ { intr = 1; t = "" }
    intr { t = t $0 "\n"
      if ($0 ~ /(GOTO [0-9]+|EXTERN ~[^~]*~ [0-9]+|EXIT)[ \t]*$/) {
        intr = 0; ok = 1
        for (i = 1; i <= nr; i++) {
          if (substr(r[i], 1, 1) == "=") {
            s = substr(r[i], 2); p = index(t, s); hit = 0
            while (p) { if (p == 1 || substr(t, p - 1, 1) != "!") hit = 1; q = index(substr(t, p + 1), s); p = q ? p + q : 0 }
            if (!hit) ok = 0
          } else if (!index(t, r[i])) ok = 0
        }
        if (ok) found = 1
      }
    }
    END { exit !found }' "$te_file" || { echo "check: $te_desc"; FAILED=1; }
}
# Abazigal's Lair (AR6000): the vanilla blocks stay; the band is created once,
# on ED#E2TobCar 2 with Elara in the party: the collector and six band members.
has "$AZ" 'AMReturnOfElminster' "AR6000.BCS: the vanilla Elminster block is gone"
has "$AZ" 'TriggerActivation("Tran6001"' "AR6000.BCS: the vanilla lair entrance blocks are gone"
block_has_all "$AZ" "AR6000.BCS: no one-time spawn of the collector on ED#E2TobCar 2 with Elara in the party" \
  'Global("ED#E2TobCarSpawned","GLOBAL",0)' 'Global("ED#E2TobCar","GLOBAL",2)' 'InParty("ED#E2")' \
  'SetGlobal("ED#E2TobCarSpawned","GLOBAL",1)' 'CreateCreature("ED#COLL",' \
  'CreateCreature("ED#COLLC",' 'CreateCreature("ED#COLLW",' 'CreateCreature("ED#COLLP",' 'CreateCreature("ED#COLLB",'
/usr/bin/awk '
  /^IF/ { sp = 0; n = 0 }
  index($0, "SetGlobal(\"ED#E2TobCarSpawned\",\"GLOBAL\",1)") { sp = 1 }
  /CreateCreature\("ED#COLL[CWPB]"/ { n++ }
  /^END/ { if (sp) { blocks++; band = n } }
  END { exit !(blocks == 1 && band == 6) }' "$AZ" ||
  { echo "check: AR6000.BCS: the spawn block does not create exactly six band members (or there is more than one spawn block)"; FAILED=1; }
# The map note at the spawn point, once, after the lead.
block_has_all "$AZ" "AR6000.BCS: no one-time map note at the collector's camp on ED#E2TobCar 2" \
  'Global("ED#E2TobCarNote","GLOBAL",0)' 'Global("ED#E2TobCar","GLOBAL",2)' \
  'SetGlobal("ED#E2TobCarNote","GLOBAL",1)' 'AddMapNote' '([1500.1350],'
# His death: before the choice, or after he was handed over or let go, counts
# as a kill (a dead creature's own script no longer runs).
for v in 0 2 3; do
  block_has_all "$AZ" "AR6000.BCS: the collector's death on ED#E2Coll $v does not set ED#E2Coll 1" \
    'Dead("ED#COLL")' "Global(\"ED#E2Coll\",\"GLOBAL\",$v)" 'SetGlobal("ED#E2Coll","GLOBAL",1)'
done
# His dialogue: one player reply per outcome, each with an alternate for a band
# already dead (NumDeadGT("ED#COLLM",5): all six); Elara's lines only while she
# can talk; her pre-choice line per ED#E2Varrel, for Hask only, and with none.
for v in 1 2 3; do
  trans_exists "$CD" "ED#COLL: no reply sets ED#E2Coll $v while the band lives" \
    'REPLY' "SetGlobal(\"ED#E2Coll\",\"GLOBAL\",$v)" '!NumDeadGT("ED#COLLM",5)'
  trans_exists "$CD" "ED#COLL: no reply sets ED#E2Coll $v once the band is dead" \
    'REPLY' "SetGlobal(\"ED#E2Coll\",\"GLOBAL\",$v)" '=NumDeadGT("ED#COLLM",5)'
done
trans_check "$CD" "ED#COLL: a transition into Elara's lines (ED#E25J) does not check IsValidForPartyDialogue(\"ED#E2\")" \
  "" 'EXTERN ~ED#E25J~' 'IsValidForPartyDialogue("ED#E2")'
for v in 1 2 3; do
  trans_exists "$CD" "ED#COLL: no pre-choice line of Elara's for ED#E2Varrel $v" \
    "Global(\"ED#E2Varrel\",\"GLOBAL\",$v)" 'IsValidForPartyDialogue("ED#E2")' 'EXTERN ~ED#E25J~'
done
trans_exists "$CD" "ED#COLL: no pre-choice line of Elara's for Hask alone (ED#E2Varrel 0, ED#E2Hask > 0)" \
  '=GlobalGT("ED#E2Hask","GLOBAL",0)' '!Global("ED#E2Varrel","GLOBAL",1)' 'EXTERN ~ED#E25J~'
trans_exists "$CD" "ED#COLL: no pre-choice line of Elara's without a callback (ED#E2Varrel and ED#E2Hask 0)" \
  '!GlobalGT("ED#E2Hask","GLOBAL",0)' '!Global("ED#E2Varrel","GLOBAL",1)' 'EXTERN ~ED#E25J~'
# He offers to buy the shield, or to sell it back.
has "$CD" '!PartyHasItem("ED#BULWK")' "ED#COLL: no opening for a party without the shield"
trans_exists "$CD" "ED#COLL: the kill outcome does not turn him hostile" 'Enemy()'
trans_check "$CD" "ED#COLL: a kill exit turns him hostile without the thief combat AI in the same response" \
  "" 'Enemy()' 'ChangeAIScript("CTHIE20B",DEFAULT)'
c=$(/usr/bin/grep -c 'ReputationInc(1)' "$CD")
[ "$c" = 2 ] || { echo "check: ED#COLL has $c ReputationInc(1) (want 2: the temple outcome, with and without the band)"; FAILED=1; }
# The journal says what is left to do after the choice while a fight remains:
# the kill (with and without the band), the temple and the let-go outcomes.
c=$(/usr/bin/grep -c 'UNSOLVED_JOURNAL' "$CD")
[ "$c" = 4 ] || { echo "check: ED#COLL has $c journal updates (want 4)"; FAILED=1; }
/usr/bin/grep -q 'must be defeated' "$GAME_DIR/lang/en_US/dialog.tlk" ||
  { echo "check: dialog.tlk lacks the act 3 journal update (\"must be defeated\")"; FAILED=1; }
hasnot "$CD" 'GiveItemCreate(' "ED#COLL: his dialogue gives an item (the rewards come from Elara's close)"
# His script: hostile if attacked before the talk, the thief AI once hostile,
# leaves after the band on 2 and at once on 3, starts the talk once.
block_has_all "$CB" "ED#COLL.BCS: attacked before the talk, he does not turn hostile with the thief combat AI" \
  'Global("ED#E2Coll","GLOBAL",0)' 'AttackedBy(' 'Enemy()' 'ChangeAIScript("CTHIE20B",DEFAULT)'
block_has_all "$CB" "ED#COLL.BCS: no thief combat script once hostile" \
  'Allegiance(Myself,ENEMY)' 'ChangeAIScript("CTHIE20B",DEFAULT)'
block_has_all "$CB" "ED#COLL.BCS: on ED#E2Coll 2 he does not leave once the band is dead" \
  'Global("ED#E2Coll","GLOBAL",2)' 'NumDeadGT("ED#COLLM",5)' 'EscapeArea()'
block_has_all "$CB" "ED#COLL.BCS: on ED#E2Coll 3 he does not leave" \
  'Global("ED#E2Coll","GLOBAL",3)' 'EscapeArea()'
# The mercy choice holds: on 2 and 3 he is shielded from collateral damage
# (ED#COLLS: minimum HP 1, immune to instant death) before he leaves, and on 2
# he first steps away from the fight to [1650.1000] (walkable on AR6000SR.BMP,
# 583 px from the camp, 800 from Draconis, 900+ from every entrance).
for v in 2 3; do
  block_has_all "$CB" "ED#COLL.BCS: on ED#E2Coll $v he is not protected once (ED#COLLS)" \
    "Global(\"ED#E2Coll\",\"GLOBAL\",$v)" 'Global("ED#CollSafe","LOCALS",0)' 'SetGlobal("ED#CollSafe","LOCALS",1)' 'ApplySpellRES("ED#COLLS",Myself)'
done
block_has_all "$CB" "ED#COLL.BCS: on ED#E2Coll 2 he does not step away from the band to [1650.1000]" \
  'Global("ED#E2Coll","GLOBAL",2)' 'ApplySpellRES("ED#COLLS",Myself)' 'MoveToPoint([1650.1000])'
a=$(/usr/bin/grep -n 'ApplySpellRES("ED#COLLS",Myself)' "$CB" | head -1 | cut -d: -f1)
b=$(/usr/bin/grep -n 'EscapeArea()' "$CB" | head -1 | cut -d: -f1)
[ -n "$a" ] && [ -n "$b" ] && [ "$a" -lt "$b" ] ||
  { echo "check: ED#COLL.BCS: the protection blocks do not come before the leaving blocks (they would cancel EscapeArea)"; FAILED=1; }
python3 - "$GAME_DIR/override/ED#COLLS.SPL" <<'PY2' || { echo "check: ED#COLLS.SPL does not give its target minimum HP 1 and immunity to instant death"; FAILED=1; }
import struct, sys
try:
    d = open(sys.argv[1], 'rb').read()
except OSError:
    sys.exit(1)
u = lambda o, f='<I': struct.unpack(f, d[o:o + struct.calcsize(f)])[0]
ab, fx = u(0x64), u(0x6a)
fxs = [(u(fx + i * 0x30, '<H'), u(fx + i * 0x30 + 4, '<i'), u(fx + i * 0x30 + 8), d[fx + i * 0x30 + 0xc])
       for i in range(u(ab + 0x20, '<H'), u(ab + 0x20, '<H') + u(ab + 0x1e, '<H'))]
ok = d[:8] == b'SPL V1  ' and u(0x68, '<H') == 1
ok = ok and any(o == 208 and p1 == 1 and t == 1 for (o, p1, p2, t) in fxs)
ok = ok and any(o == 101 and p2 == 13 and t == 1 for (o, p1, p2, t) in fxs)
sys.exit(0 if ok else 1)
PY2
block_has_all "$CB" "ED#COLL.BCS: no one-time talk start with Elara in the party and no combat" \
  'Global("ED#CollTalk","LOCALS",0)' 'InParty("ED#E2")' 'CombatCounter(0)' 'SetGlobal("ED#CollTalk","LOCALS",1)' 'StartDialog'
# The band: hostile on every outcome (and when he turns or dies, or one of
# them is attacked or shouts); they stand still while neutral.
block_has_all "$CM" "ED#COLLM.BCS: the band does not turn hostile on every outcome, his hostility or death, an attack or a shout" \
  'Allegiance(Myself,NEUTRAL)' 'Global("ED#E2Coll","GLOBAL",1)' 'Global("ED#E2Coll","GLOBAL",2)' 'Global("ED#E2Coll","GLOBAL",3)' \
  'Allegiance("ED#COLL",ENEMY)' 'Dead("ED#COLL")' 'Heard([ANYONE],99)' 'Shout(99)' 'Enemy()'
block_has_all "$CM" "ED#COLLM.BCS: the band does not stand still while neutral" 'Allegiance(Myself,NEUTRAL)' 'NoAction()'
hasnot "$CM" 'EscapeArea()' "ED#COLLM.BCS: the band leaves (it fights on every outcome)"
# Creatures: neutral, the shared death variable, levels and scripts.
O="$GAME_DIR/override"
# Every outcome earns the same: no kill XP for him, and his own gear never
# drops (his hoard item ED#COLLI does, checked with the rewards below).
python3 "$REPO_DIR/tools/tests/cre.py" "$O/ED#COLL.CRE" xp_value=0 >/dev/null 2>&1 ||
  { echo "check: ED#COLL.CRE gives XP when killed (want 0: the same reward on every outcome)"; FAILED=1; }
python3 - "$O/ED#COLL.CRE" <<'PY2' || { echo "check: ED#COLL.CRE: some of his own gear (all but ED#COLLI) is droppable"; FAILED=1; }
import struct, sys
try:
    d = open(sys.argv[1], 'rb').read()
except OSError:
    sys.exit(1)
u = lambda o, f='<I': struct.unpack(f, d[o:o + struct.calcsize(f)])[0]
off, n = u(0x2bc), u(0x2c0)
items = [(d[off + k * 20:off + k * 20 + 8].rstrip(b'\0').upper(), u(off + k * 20 + 0x10)) for k in range(n)]
own = [f for r, f in items if r != b'ED#COLLI']
sys.exit(0 if own and all(f & 8 for f in own) else 1)
PY2
python3 "$REPO_DIR/tools/tests/cre.py" "$O/ED#COLL.CRE" level=16 ea=128 script_name=ED#COLL dialog=ED#COLL override_script=ED#COLL default_script= >/dev/null 2>&1 ||
  { echo "check: ED#COLL.CRE differs from the design (level 16, neutral, ED#COLL, no default script)"; FAILED=1; }
for c in ED#COLLC:17 ED#COLLW:16 ED#COLLP:16 ED#COLLB:14; do
  python3 "$REPO_DIR/tools/tests/cre.py" "$O/${c%%:*}.CRE" level=${c##*:} ea=128 script_name=ED#COLLM override_script=ED#COLLM dialog= >/dev/null 2>&1 ||
    { echo "check: ${c%%:*}.CRE differs from the design (level ${c##*:}, neutral, death variable and override script ED#COLLM, no dialogue)"; FAILED=1; }
done

# --- The collector, act 3: the close and the rewards (v0.5.0, Task 4) --------
# Her override script starts the close (start blocks only, no raise): the band
# all dead (shared death variable ED#COLLM), and on a kill (ED#E2Coll 1) the
# collector too. Leaving the area does not close the act: no AreaCheck.
for v in 2 3; do
  block_has_all "$T/ED#E225.baf" "ED#E225: no safe close start block for ED#E2Coll $v once the band is dead" \
    "Global(\"ED#E2Coll\",\"GLOBAL\",$v)" 'InParty(Myself)' 'Global("ED#E2TobCar","GLOBAL",2)' 'NumDeadGT("ED#COLLM",5)' \
    'IsValidForPartyDialogue(Myself)' 'IsValidForPartyDialogue(Player1)' 'CombatCounter(0)' '!See([ENEMY])' 'StartDialogNoSet(Player1)'
done
block_has_all "$T/ED#E225.baf" "ED#E225: no safe close start block for the kill (ED#E2Coll 1, the collector and his band dead)" \
  'Dead("ED#COLL")' 'InParty(Myself)' 'Global("ED#E2TobCar","GLOBAL",2)' 'Global("ED#E2Coll","GLOBAL",1)' 'NumDeadGT("ED#COLLM",5)' \
  'IsValidForPartyDialogue(Myself)' 'IsValidForPartyDialogue(Player1)' 'CombatCounter(0)' '!See([ENEMY])' 'StartDialogNoSet(Player1)'
/usr/bin/awk '
  /^IF/ { c = area = raise = nd = k = kd = sd = 0 }
  index($0, "Global(\"ED#E2Coll\",\"GLOBAL\",") { c = 1 }
  index($0, "StartDialog") { sd = 1 }
  index($0, "AreaCheck(") { area = 1 }
  index($0, "SetGlobal(") || index($0, "IncrementGlobal(") { raise = 1 }
  { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
    if (t == "NumDeadGT(\"ED#COLLM\",5)") nd = 1
    if (t == "Global(\"ED#E2Coll\",\"GLOBAL\",1)") k = 1
    if (t == "Dead(\"ED#COLL\")") kd = 1 }
  /^END/ { if (c && sd) { seen++; if (area || raise || !nd || (k && !kd)) bad = 1 } }
  END { exit (bad || seen != 3) }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: the close start blocks are not exactly three, or one checks AreaCheck, raises a counter, lacks the dead band, or (kill) the dead collector"; FAILED=1; }
# ED#E25J: one close state per outcome, with the start block's conditions; each
# path through a close sets ED#E2TobCar 3, restarts the ToB timer, gives the
# XP, closes the journal and gives ED#BULW3 exactly once: after destroying
# ED#BULWK on Player1-6 in place (ActionOverride, never TakePartyItem) when
# the party has it, straight otherwise (a copy in a bag of holding is swept up
# by ED#E225 afterwards, checked below). The kill close opens with one line and then
# names the chain per callback (Varrel, Hask alone, neither): three states,
# each with both paths. The hoard item ED#COLLI is given on 2 and 3 (he walked
# out with his), never on the kill (it is on his body).
/usr/bin/awk '
  function unneg(s, x,   p, q, hit) { p = index(s, x); hit = 0
    while (p) { if (p == 1 || substr(s, p - 1, 1) != "!") hit = 1; q = index(substr(s, p + 1), x); p = q ? p + q : 0 }
    return hit }
  function count(s, x,   n, p) { n = 0; while ((p = index(s, x))) { n++; s = substr(s, p + length(x)) } return n }
  /^IF ~/ { intrig = 1; trig = ""; v = 0; isclose = 0 }
  intrig { trig = trig $0 "\n"
    if (index($0, "THEN BEGIN")) { intrig = 0
      # A state reached only by a plain "IF ~~ THEN GOTO" from a close state
      # (the second half of SAY @a = @b) is part of that close.
      st = $0; sub(/.*THEN BEGIN /, "", st); sub(/[^0-9].*/, "", st)
      if (trig ~ /^IF ~~/ && (st in inherit)) { isclose = 1; v = inherit[st] }
      if (index(trig, "Global(\"ED#E2TobCar\",\"GLOBAL\",2)") && index(trig, "Global(\"ED#E2Coll\",\"GLOBAL\",")) {
        isclose = 1; states++
        for (i = 1; i <= 3; i++) if (unneg(trig, "Global(\"ED#E2Coll\",\"GLOBAL\"," i ")")) { v = i; got[i]++ }
        if (!v || !unneg(trig, "NumDeadGT(\"ED#COLLM\",5)")) bad = "a close state lacks its outcome or the dead band"
        if (v == 1 && !unneg(trig, "Dead(\"ED#COLL\")")) bad = "the kill close state does not need the collector dead"
      }
    }
  }
  /^  IF ~/ { intr = 1; t = "" }
  intr { t = t $0 "\n"
    if ($0 ~ /(GOTO [0-9]+|EXTERN ~[^~]*~ [0-9]+|EXIT)[ \t]*$/) { intr = 0
      if (index(t, "TakePartyItem(\"ED#BULWK\")")) bad = "ED#BULWK is taken with TakePartyItem (dropped at her feet if her pack is full)"
      if (index(t, "DestroyItem(\"ED#BULWK\")") && !unneg(t, "PartyHasItem(\"ED#BULWK\")")) bad = "ED#BULWK is destroyed without PartyHasItem"
      n = count(t, "GiveItemCreate(\"ED#BULW3\"")
      if (n) { gives += n
        if (n != 1) bad = "a transition gives ED#BULW3 more than once"
        g = index(t, "GiveItemCreate(\"ED#BULW3\",\"ED#E2\",1,0,0)"); de = index(t, "DestroyItem(\"ED#BULWK\")")
        if (!g) bad = "ED#BULW3 is not given to ED#E2"
        else if (unneg(t, "PartyHasItem(\"ED#BULWK\")")) { takes++
          for (pn = 1; pn <= 6; pn++) { dp = index(t, "ActionOverride(Player" pn ",DestroyItem(\"ED#BULWK\"))"); if (!dp || dp > g) bad = "the shield branch does not destroy ED#BULWK on Player1-6 (ActionOverride) before giving ED#BULW3" } }
        else if (index(t, "!PartyHasItem(\"ED#BULWK\")")) { if (de) bad = "the no-shield branch destroys ED#BULWK" }
        else bad = "a transition gives ED#BULW3 without checking PartyHasItem(\"ED#BULWK\")"
      }
      if (isclose && !index(t, " DO ~") && match(t, /THEN GOTO [0-9]+/)) {
        g2 = substr(t, RSTART + 10, RLENGTH - 10); inherit[g2] = v
      } else if (isclose) { paths++
        if (!index(t, "SetGlobal(\"ED#E2TobCar\",\"GLOBAL\",3)") || !index(t, "RealSetGlobalTimer(\"ED#E2TobTimer\",\"GLOBAL\",") ||
            !index(t, "AddexperienceParty(50000)") || !index(t, "SOLVED_JOURNAL") || n != 1) bad = "a close path does not set ED#E2TobCar 3, restart the timer, give 50000 XP, close the journal and give ED#BULW3"
        h = count(t, "GiveItemCreate(\"ED#COLLI\"")
        if (v == 1 && h) bad = "the kill close gives ED#COLLI (it is on his body)"
        if (v > 1 && h != 1) bad = "a close for ED#E2Coll 2 or 3 does not give ED#COLLI once"
      } else if (n) bad = "ED#BULW3 is given outside the close states"
    }
  }
  END { if (!bad && (states != 3 || got[1] != 1 || got[2] != 1 || got[3] != 1)) bad = "want exactly one close state per outcome (ED#E2Coll 1, 2, 3)"
        if (!bad && (paths != 10 || gives != 10 || takes != 5)) bad = "want two paths (with and without ED#BULWK) per close state and per kill callback state, each giving ED#BULW3"
        if (bad) print bad; exit (bad != "") }' "$T/ED#E25J.d" > "$WORK/close.txt" ||
  { echo "check: ED#E25J close: $(cat "$WORK/close.txt")"; FAILED=1; }
/usr/bin/grep -q 'take it from his body' "$GAME_DIR/lang/en_US/dialog.tlk" ||
  { echo "check: dialog.tlk lacks the kill close's pointer to the hoard item on his body (\"take it from his body\")"; FAILED=1; }
# His hoard item is in his inventory (dropped on death), and he loses it if the
# act closes while he is still walking out (no second copy from his body).
python3 - "$GAME_DIR/override/ED#COLL.CRE" <<'PY' || { echo "check: ED#COLL.CRE does not carry a droppable, unstealable ED#COLLI"; FAILED=1; }
import struct, sys
try:
    d = open(sys.argv[1], 'rb').read()
except OSError:
    sys.exit(1)
u = lambda o, f='<I': struct.unpack(f, d[o:o + struct.calcsize(f)])[0]
off, n = u(0x2bc), u(0x2c0)
items = [(d[off + k * 20:off + k * 20 + 8].rstrip(b'\0').upper(), u(off + k * 20 + 0x10)) for k in range(n)]
sys.exit(0 if any(r == b'ED#COLLI' and (f & 2) and not (f & 8) for r, f in items) else 1)
PY
block_has_all "$CB" "ED#COLL.BCS: he keeps ED#COLLI when the act closes before he has left" \
  'Global("ED#E2TobCar","GLOBAL",3)' 'HasItem("ED#COLLI",Myself)' 'DestroyItem("ED#COLLI")' 'EscapeArea()'
# The Awakened Bulwark: ED#BULWK made +3, AC one higher (+4), save vs. death
# +1, the daily Remove Fear on the party kept, a second daily power (Protection
# from Evil 10' Radius, cast from the shield), ED#E2 only, movable.
python3 - "$GAME_DIR/override/ED#BULW3.ITM" <<'PY' || { echo "check: ED#BULW3.ITM is not the designed shield (+3, AC +4, save vs. death, daily Remove Fear, daily Protection from Evil 10', ED#E2 only, movable)"; FAILED=1; }
import struct, sys
try:
    d = open(sys.argv[1], 'rb').read()
except OSError:
    sys.exit(1)
u = lambda o, f='<I': struct.unpack(f, d[o:o + struct.calcsize(f)])[0]
fx = u(0x6a)
eff = lambda i: (u(fx + i * 0x30, '<H'), d[fx + i * 0x30 + 2], u(fx + i * 0x30 + 4, '<i'), u(fx + i * 0x30 + 8),
                 d[fx + i * 0x30 + 0x14:fx + i * 0x30 + 0x1c].rstrip(b'\0'))
eq = [eff(u(0x6e, '<H') + k) for k in range(u(0x70, '<H'))]
ok = u(0x60) == 3 and u(0x1c, '<H') == 12 and (u(0x18) & 0x4c) == 0x4c and not (u(0x18) & 0x13)
ok = ok and (0, 1, 4, 0) in [(o, t, p1, p2) for (o, t, p1, p2, r) in eq]               # AC +4
ok = ok and any(o == 33 and p1 == 1 and p2 == 0 for (o, t, p1, p2, r) in eq)            # save vs. death +1
ok = ok and any(o == 319 and p2 == 11 and r == b'ED#E2' for (o, t, p1, p2, r) in eq)    # ED#E2 only
ab = u(0x64)
heads = [ab + k * 0x38 for k in range(u(0x68, '<H'))]
daily = lambda h: d[h] == 3 and u(h + 0x22, '<H') == 1 and u(h + 0x24, '<H') == 3 and (u(h + 0x26) & 0x800)
hx = lambda h: [eff(u(h + 0x20, '<H') + k) for k in range(u(h + 0x1e, '<H'))]
fear = [h for h in heads if daily(h) and any(o == 161 and t == 3 for (o, t, p1, p2, r) in hx(h))]
pfe = [h for h in heads if daily(h) and [o for (o, t, p1, p2, r) in hx(h)] == [146] and hx(h)[0][4] == b'SPPR408']
ok = ok and len(heads) == 2 and len(fear) == 1 and len(pfe) == 1
sys.exit(0 if ok else 1)
PY
# The hoard item: an amulet anyone can wear (no class, race, alignment or kit
# restriction), movable, AC +2, every save +2, protection from level drain.
python3 - "$GAME_DIR/override/ED#COLLI.ITM" <<'PY' || { echo "check: ED#COLLI.ITM is not the designed amulet (usable by anyone, AC +2, saves +2, no level drain, movable)"; FAILED=1; }
import struct, sys
try:
    d = open(sys.argv[1], 'rb').read()
except OSError:
    sys.exit(1)
u = lambda o, f='<I': struct.unpack(f, d[o:o + struct.calcsize(f)])[0]
fx = u(0x6a)
eq = [(u(fx + i * 0x30, '<H'), u(fx + i * 0x30 + 4, '<i'), u(fx + i * 0x30 + 8)) for i in range(u(0x6e, '<H'), u(0x6e, '<H') + u(0x70, '<H'))]
ok = u(0x1c, '<H') == 1 and u(0x1e) == 0 and d[0x29] == d[0x2b] == d[0x2d] == d[0x2f] == 0
ok = ok and (u(0x18) & 0x44) == 0x44 and not (u(0x18) & 0x10)
ok = ok and (0, 2, 0) in eq and all((op, 2, 0) in eq for op in (33, 34, 35, 36, 37)) and (101, 0, 216) in eq
sys.exit(0 if ok else 1)
PY

# --- The collector, act 3: release review fixes (v0.5.0) ---------------------
# 1. Mercy is final. Hostile after outcome 2 or 3 (a party area spell, an
#    attack), he is made neutral again, his actions cleared and his leaving
#    re-armed (on 2 he steps back out of the fight first). The thief combat AI
#    backstop is only for 0 and 1, so it can never override his EscapeArea().
for v in 2 3; do
  block_has_all "$CB" "ED#COLL.BCS: hostile after ED#E2Coll $v, he is not made neutral again with his actions cleared and his leaving re-armed" \
    'Allegiance(Myself,ENEMY)' "Global(\"ED#E2Coll\",\"GLOBAL\",$v)" 'ChangeEnemyAlly(Myself,NEUTRAL)' \
    'ClearActions(Myself)' 'SetGlobal("ED#CollLeaving","LOCALS",0)'
done
block_has_all "$CB" "ED#COLL.BCS: made neutral again on ED#E2Coll 2, he does not step back out of the fight to [1650.1000]" \
  'Global("ED#E2Coll","GLOBAL",2)' 'ChangeEnemyAlly(Myself,NEUTRAL)' 'MoveToPoint([1650.1000])'
blocks_with_need "$CB" "ED#COLL.BCS: the thief combat AI backstop can fire after a mercy choice (want only ED#E2Coll 0 or 1)" \
  'Allegiance(Myself,ENEMY)' 'ChangeAIScript("CTHIE20B",DEFAULT)' 'Global("ED#E2Coll","GLOBAL",0)'
blocks_with_need "$CB" "ED#COLL.BCS: the thief combat AI backstop can fire after a mercy choice (want only ED#E2Coll 0 or 1)" \
  'Allegiance(Myself,ENEMY)' 'ChangeAIScript("CTHIE20B",DEFAULT)' 'Global("ED#E2Coll","GLOBAL",1)'

# 2. Chapter 10 (vanilla CUT248A: the Throne, no way back to AR6000). A lead
#    still ready is dropped (1 -> 0) before the start block can play it; an
#    act not won is closed in the journal at the terminal 4, which no epilogue
#    block reads as done. A won act (band dead, and on a kill the collector
#    too, with ED#E2Coll set) is left for the close.
block_has_all "$T/ED#E225.baf" "ED#E225: a lead still ready in Chapter 10 is not dropped (ED#E2TobCar 1 -> 0)" \
  'GlobalGT("Chapter","GLOBAL",9)' 'Global("ED#E2TobCar","GLOBAL",1)' 'SetGlobal("ED#E2TobCar","GLOBAL",0)'
/usr/bin/awk '
  index($0, "SetGlobal(\"ED#E2TobCar\",\"GLOBAL\",0)") && !drop { drop = NR }
  index($0, "OR(16)") && !start { start = NR }
  END { exit !(drop && start && drop < start) }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: the Chapter 10 lead drop is not above the start block"; FAILED=1; }
for c in '!NumDeadGT("ED#COLLM",5)' 'Global("ED#E2Coll","GLOBAL",0)' '!Dead("ED#COLL")'; do
  block_has_all "$T/ED#E225.baf" "ED#E225: in Chapter 10 an act 3 not won ($c) is not closed (ED#E2TobCar 2 -> 4, journal closed)" \
    "$c" 'GlobalGT("Chapter","GLOBAL",9)' 'Global("ED#E2TobCar","GLOBAL",2)' 'SetGlobal("ED#E2TobCar","GLOBAL",4)' \
    'EraseJournalEntry(' 'AddJournalEntry(' 'QUEST_DONE'
done
block_has_all "$T/ED#E225.baf" "ED#E225: the Chapter 10 close-out for a kill not finished does not need ED#E2Coll 1" \
  '!Dead("ED#COLL")' 'Global("ED#E2Coll","GLOBAL",1)' 'SetGlobal("ED#E2TobCar","GLOBAL",4)'
/usr/bin/awk '
  /^IF ~/ { tr = ""; intrig = 1 }
  intrig { tr = tr $0 "\n"
    if (index($0, "THEN BEGIN")) { intrig = 0
      if (index(tr, "Global(\"ED#E2TobCar\",\"GLOBAL\",1)") && index(tr, "Global(\"Chapter\",\"GLOBAL\",9)")) found = 1 } }
  END { exit !found }' "$T/ED#E25J.d" ||
  { echo "check: ED#E25J: the lead state does not need Chapter 9"; FAILED=1; }
for s in 'before we face Balthazar' 'no road back to Abazigal'; do
  /usr/bin/grep -q "$s" "$GAME_DIR/lang/en_US/dialog.tlk" ||
    { echo "check: dialog.tlk lacks the act 3 Chapter 10 journal text \"$s\""; FAILED=1; }
done

# 3. Removed without dying, the band or the collector would never raise their
#    death variables and the close would never play: all five creature files
#    are immune to Imprisonment (opcode 211) and petrification (134), by
#    permanent opcode 101 effects on the creature.
python3 - "$O"/ED#COLL.CRE "$O"/ED#COLLC.CRE "$O"/ED#COLLW.CRE "$O"/ED#COLLP.CRE "$O"/ED#COLLB.CRE <<'PY3' ||
import struct, sys
bad = 0
for f in sys.argv[1:]:
    try:
        d = open(f, 'rb').read()
    except OSError:
        bad = 1; continue
    u = lambda o, fm='<I': struct.unpack(fm, d[o:o + struct.calcsize(fm)])[0]
    off, n, v2 = u(0x2c4), u(0x2c8), d[0x33]
    if v2:
        fx = [(u(off + k * 0x108 + 8), u(off + k * 0x108 + 0x18)) for k in range(n)]
    else:
        fx = [(u(off + k * 0x30, '<H'), u(off + k * 0x30 + 8)) for k in range(n)]
    for op in (211, 134):
        if (101, op) not in fx:
            print(f.rsplit('/', 1)[-1], 'lacks immunity to opcode', op); bad = 1
sys.exit(bad)
PY3
  { echo "check: the collector or his band can be imprisoned or petrified (want opcode 101 against 211 and 134)"; FAILED=1; }

# 4. A copy of the old Bulwark in a bag of holding: PartyHasItem sees it, the
#    close's in-place DestroyItem on Player1-6 does not. Once the act is done
#    (3), ED#E225 pulls any copy left in the party to Elara and destroys it.
block_has_all "$T/ED#E225.baf" "ED#E225: no sweep of an old Bulwark left in the party after the close (ED#E2TobCar 3: TakePartyItem, then her DestroyItem)" \
  'PartyHasItem("ED#BULWK")' 'Global("ED#E2TobCar","GLOBAL",3)' 'TakePartyItem("ED#BULWK")' 'DestroyItem("ED#BULWK")'
/usr/bin/awk '
  /^IF/ { s = 0 }
  index($0, "TakePartyItem(\"ED#BULWK\")") { s = NR }
  s && index($0, "DestroyItem(\"ED#BULWK\")") && !index($0, "ActionOverride") { ok = 1 }
  END { exit !ok }' "$T/ED#E225.baf" ||
  { echo "check: ED#E225: the Bulwark sweep does not destroy what TakePartyItem took (her own DestroyItem after it)"; FAILED=1; }

# 5a. The kill close names the chain per callback: Varrel, Hask alone, neither.
trans_exists "$T/ED#E25J.d" "ED#E25J: the kill close has no line for Varrel (ED#E2Varrel > 0)" \
  '=GlobalGT("ED#E2Varrel","GLOBAL",0)' 'GOTO'
trans_exists "$T/ED#E25J.d" "ED#E25J: the kill close has no line for Hask alone (ED#E2Varrel 0, ED#E2Hask > 0)" \
  '=GlobalGT("ED#E2Hask","GLOBAL",0)' '!GlobalGT("ED#E2Varrel","GLOBAL",0)'
trans_exists "$T/ED#E25J.d" "ED#E25J: the kill close has no line without a callback (ED#E2Varrel and ED#E2Hask 0)" \
  '!GlobalGT("ED#E2Hask","GLOBAL",0)' '!GlobalGT("ED#E2Varrel","GLOBAL",0)'
for s in 'whose gold was waiting at the far end' 'he has paid for that as well' 'I would rather start before I think better of it'; do
  /usr/bin/grep -q "$s" "$GAME_DIR/lang/en_US/dialog.tlk" ||
    { echo "check: dialog.tlk lacks the act 3 variant line \"$s\""; FAILED=1; }
done
# 5b. Talked to again after the temple choice: one line while his band
#     fights, another once it is dead.
/usr/bin/awk '
  /^IF ~/ { tr = ""; intrig = 1 }
  intrig { tr = tr $0 "\n"
    if (index($0, "THEN BEGIN")) { intrig = 0
      if (index(tr, "Global(\"ED#E2Coll\",\"GLOBAL\",2)")) {
        if (index(tr, "!NumDeadGT(\"ED#COLLM\",5)")) a = 1; else if (index(tr, "NumDeadGT(\"ED#COLLM\",5)")) b = 1 } } }
  END { exit !(a && b) }' "$CD" ||
  { echo "check: ED#COLL: no separate after-temple lines for the band alive and dead"; FAILED=1; }
# 5c. SoA closed in ToB from 4 (the warehouse lead heard, Varrel never
#     judged): recorded, so the lead does not retell the story.
block_has_all "$T/ED#E225.baf" "ED#E225: closing ED#E2Caravan 4 does not record that the SoA lead was heard (ED#E2CarLeadHeard)" \
  'Global("ED#E2Caravan","GLOBAL",4)' 'SetGlobal("ED#E2CarLeadHeard","GLOBAL",1)' 'SetGlobal("ED#E2Caravan","GLOBAL",9)'
trans_exists "$T/ED#E25J.d" "ED#E25J: the lead retells the story to a player who heard the SoA lead (ED#E2CarLeadHeard 1)" \
  '!Global("ED#E2CarLeadHeard","GLOBAL",1)' 'Global("ED#E2Caravan","GLOBAL",9)' '!GlobalGT("ED#E2Varrel","GLOBAL",0)'
trans_exists "$T/ED#E25J.d" "ED#E25J: the lead has no short variant for a player who heard the SoA lead (ED#E2CarLeadHeard 1, ED#E2Varrel 0)" \
  '=Global("ED#E2CarLeadHeard","GLOBAL",1)' '!GlobalGT("ED#E2Varrel","GLOBAL",0)' '!PartyHasItem("ED#BULWK")'

# --- Resource names: at most 8 characters (re-review of v0.5.0) --------------
# The engine reads a resref as 8 bytes: a longer name is cut short and points
# at another resource (ED#BULWK3 would have been read as the old ED#BULWK).
# Every file the mod puts in override/, and every resref a .d or .baf of the
# mod names (items, creatures, spells, scripts, dialogues, areas, 2DAs),
# must fit. Globals and script or death-variable names may be longer.
python3 - "$REPO_DIR" <<'PY4' || FAILED=1
import os, re, sys
repo = sys.argv[1]
bad = []
for lst in ('bg1-files.txt', 'bg2-files.txt'):
    for line in open(os.path.join(repo, 'tools', 'tests', lst)):
        line = line.strip()
        if line.startswith('# patched:'):
            line = line.split(':', 1)[1].strip()
        elif not line or line.startswith('#'):
            continue
        if len(line.rsplit('.', 1)[0]) > 8:
            bad.append('%s: override/%s' % (lst, line))
funcs = ('GiveItemCreate CreateItem GiveItem DestroyItem TakePartyItem TakePartyItemAll '
         'TakePartyItemNum TakePartyItemRange PartyHasItem PartyHasItemIdentified HasItem '
         'HasItemEquiped HasItemEquipedReal HasItemSlot NumItemsParty NumItemsPartyGT '
         'NumItemsPartyLT NumItems NumItemsGT NumItemsLT DropItem EquipItem UseItem '
         'CreateCreature CreateCreatureImpassable CreateCreatureObject CreateCreatureObjectOffScreen '
         'CreateCreatureOffScreen CreateCreatureAtLocation CreateCreatureDoor ApplySpellRES '
         'ReallyForceSpellRES ForceSpellRES SpellRES SpellNoDecRES ChangeAIScript StartCutScene '
         'TextScreen StartStore PlaySound StartMovie SetDialog ChangeDialog CreateVisualEffect '
         'CreateVisualEffectObject AreaCheck RevealAreaOnMap').split()
call = re.compile(r'\b(%s)\(\s*"([^"]*)"' % '|'.join(funcs))
dlg = re.compile(r'~([A-Za-z0-9#_]+)~')
for root, _, files in os.walk(os.path.join(repo, 'ED_Elara')):
    for f in files:
        if not f.endswith(('.d', '.baf')):
            continue
        path = os.path.join(root, f)
        text = re.sub(r'//[^\n]*', '', open(path, encoding='latin-1').read())
        refs = [m.group(2) for m in call.finditer(text)]
        if f.endswith('.d'):
            refs += dlg.findall(text)
        for r in refs:
            if '%' not in r and len(r) > 8:
                bad.append('%s: %s' % (os.path.relpath(path, repo), r))
for b in bad:
    print('check: resref longer than 8 characters:', b)
sys.exit(1 if bad else 0)
PY4

# The bag-of-holding sweep after the close is bounded: at most three tries
# (each re-arms the 6 s timer, so it never fires back to back and starves
# the blocks below it), and the count starts over once no copy is left.
block_has_all "$T/ED#E225.baf" "ED#E225: the Bulwark sweep is not bounded (three tries, each counted and re-arming the timer)" \
  'TakePartyItem("ED#BULWK")' 'GlobalLT("ED#E2BulwkSweep","LOCALS",4)' 'IncrementGlobal("ED#E2BulwkSweep","LOCALS",1)' \
  'SetGlobalTimer("ED#E2BulwkSweepT","LOCALS",' 'GlobalTimerExpired("ED#E2BulwkSweepT","LOCALS")'
block_has_all "$T/ED#E225.baf" "ED#E225: the Bulwark sweep count does not start over once no copy is left" \
  '!PartyHasItem("ED#BULWK")' 'GlobalGT("ED#E2BulwkSweep","LOCALS",1)' 'SetGlobal("ED#E2BulwkSweep","LOCALS",1)'

# Wave 3 plot talks 20-24 (bg2/dlg/romance2.d, PLOT TALKS blocks of ED#E2.baf)
# and the knighting vigil (ED#E2P, BALDUR and the ToB cleanup in ED#E225).
cp "$T/ED#E225.baf" "$WORK/out/" 2>/dev/null || { echo "check: ED#E225.baf was not decompiled"; FAILED=1; }
cp "$T/ED#E25J.d" "$WORK/out/" 2>/dev/null || { echo "check: ED#E25J.d was not decompiled"; FAILED=1; }
cp "$T/ED#E25B.d" "$WORK/out/" 2>/dev/null || { echo "check: ED#E25B.d was not decompiled"; FAILED=1; }
# Ser Elara's First Command (wave3b-gate.py lance_*): the area script, the two creature scripts.
for f in AR5000.baf ED#LANF.baf ED#LANM.baf ED#ELTM.baf; do
  cp "$T/$f" "$WORK/out/" 2>/dev/null || { echo "check: $f was not decompiled"; FAILED=1; }
done
[ -z "${ED_CHECK_KEEP:-}" ] || cp "$T/ED#E25J.d" "$T/ED#E25B.d" "$T/ED#E225.baf" "$T/AR5000.baf" "$T/ED#LANF.baf" "$T/ED#LANM.baf" "$T/ED#ELTM.baf" "$ED_CHECK_KEEP/" 2>/dev/null
python3 -I "$REPO_DIR/tools/tests/wave3-gate.py" "$WORK/out" 0 || FAILED=1

# Wave 3 part 2 (v0.13.0): the 21 SoA reactions (bg2/dlg/reactions2.d), the
# 10 ToB reactions (tob/dlg/reactions.d) and the three ToB banters (tob/dlg/
# banters2.d). The installed targets are decompiled next to ED#E2J.d,
# ED#E25J.d and ED#E25B.d; wave3b-gate.py lists them.
RX_FILES=$(python3 -I "$REPO_DIR/tools/tests/wave3b-gate.py" targets)
for f in $RX_FILES; do
  cp "$GAME_DIR/override/$f.DLG" "$WORK/out/" || { echo "check: override/$f.DLG missing (SoA reactions)"; FAILED=1; }
done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  $(for f in $RX_FILES; do printf 'out/%s.DLG ' "$f"; done) --out out >/dev/null 2>&1 </dev/null)
[ -z "${ED_CHECK_KEEP:-}" ] || for f in $RX_FILES; do cp "$WORK/out/$f.d" "$ED_CHECK_KEEP/" 2>/dev/null; done
python3 -I "$REPO_DIR/tools/tests/wave3b-gate.py" all "$WORK/out" 0 || FAILED=1
# Her reactions never run the speaker's actions (I_C_T2 on C6BODHI 5).
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$WORK/out" "$REPO_DIR/ED_Elara/bg2/dlg/reactions2.d" ED#E2J || FAILED=1
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$WORK/out" "$REPO_DIR/ED_Elara/tob/dlg/reactions.d" ED#E25J,ED#E2J || FAILED=1

[ "$FAILED" = 0 ] || exit 1
echo "checks: OK"
