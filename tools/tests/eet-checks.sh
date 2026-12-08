#!/bin/sh
# Structural checks of the installed EET component (3), run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/eet-files.txt tools/tests/eet-checks.sh
#
# Decompiles from GAME_DIR/override into a temporary folder (the game folder is
# only read) and asserts the EET paths: NPC table rows, the creature's script
# name, voice and BG1 shield, the BG1 "_" dialogues, IMOEN2, the BG1 spawn in
# the script named by BG2304.ARE, ToB chapter numbers, and that "ED#E2" is
# never used as a script name, and that BG1 talks, spawns and interjections stop
# after chapter 7 (chapter-gate.sh), and the SoD rejoin blocks in BD0101/BD7100/BD3000
# and ED#ELARP's SoD states, and her SoD banters and interjections (sod-gate.sh),
# and the SoD to SoA move (eet-soa-gate.py), and ToB (eet-tob-gate.py). Exit 0 = pass; otherwise prints "check: <reason>"
# lines and exits 1. With ED_CHECK_KEEP=DIR the decompiled files are copied to
# DIR for review.
#
# EET_end state is read from WeiDU.log, never assumed: when EET_end is installed
# after ED_Elara it has merged the join files of each row key into the SoA one
# (ED#E2J), so the BGDIALOG/25DIALOG join column is ED#E2J then. BDDIALOG's is
# ED#E2J either way: her SoD interjections are states of ED#E2J on EET.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
[ -f "$GAME_DIR/EET/EET.tp2" ] || { echo "check: $GAME_DIR is not an EET game (no EET/EET.tp2)"; exit 1; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OV="$GAME_DIR/override"
FILES_LIST="$REPO_DIR/tools/tests/eet-files.txt"

FAILED=0
fail() { echo "check: $1"; FAILED=1; }
. "$REPO_DIR/tools/tests/chapter-gate.sh"
. "$REPO_DIR/tools/tests/sod-gate.sh"

# --- WeiDU.log: ED_Elara component 3, and where EET_end stands ---------------
LOG="$GAME_DIR/WeiDU.log"
ELARA_LINE=$(grep -ni '^~ED_ELARA/ED_ELARA.TP2~ #[0-9]* #3 ' "$LOG" | head -1 | cut -d: -f1)
EETEND_LINE=$(grep -ni '^~EET_END/EET_END.TP2~' "$LOG" | tail -1 | cut -d: -f1)
[ -n "$ELARA_LINE" ] || { echo "check: WeiDU.log has no ED_Elara component 3"; exit 1; }
EETEND_AFTER=0
if [ -n "$EETEND_LINE" ] && [ "$EETEND_LINE" -gt "$ELARA_LINE" ]; then EETEND_AFTER=1; fi
echo "eet-checks: EET_end installed after ED_Elara: $EETEND_AFTER"

# --- NPC tables (row key ED#ELARA; no ED#E2 row anywhere) ---------------------
if [ "$EETEND_AFTER" = 1 ]; then J1=ED#E2J; J25=ED#E2J; else J1=ED#ELARJ; J25=ED#E25J; fi
python3 -I - "$OV" "$J1" "$J25" <<'EOF' || FAILED=1
import sys, os
ov, j1, j25 = sys.argv[1:4]
want = {
    "BGDIALOG": ["ED#ELARP", j1, "ED#ELARD"],
    # SoD's join file is ED#E2J before and after EET_end (lib/eet.tpa).
    "BDDIALOG": ["ED#ELARP", "ED#E2J", "ED#ELARD"],
    "PDIALOG":  ["ED#E2P", "ED#E2J", "ED#E2D"],
    "25DIALOG": ["ED#E25P", j25, "ED#E2D"],
    "BGBANTER": ["ED#ELARB"],
    "BDBANTER": ["ED#ELARB"],
    "INTERDIA": ["ED#E2B"],
    "25BANTER": ["ED#E25B"],
}
bad = 0
for t, cols in want.items():
    p = os.path.join(ov, t + ".2DA")
    if not os.path.exists(p):
        print(f"check: override/{t}.2DA missing"); bad = 1; continue
    rows = [l.split() for l in open(p, encoding="latin-1").read().splitlines()[3:]]
    mine = [r for r in rows if r and r[0].upper() == "ED#ELARA"]
    e2 = [r for r in rows if r and r[0].upper() == "ED#E2"]
    if e2:
        print(f"check: {t}.2DA has an ED#E2 row: {' '.join(e2[0])}"); bad = 1
    if len(mine) != 1:
        print(f"check: {t}.2DA has {len(mine)} ED#ELARA rows (want 1)"); bad = 1; continue
    got = [c.upper() for c in mine[0][1:]]
    extra = got[len(cols):]
    if got[:len(cols)] != cols or any(c != "***" for c in extra):
        print(f"check: {t}.2DA row is '{' '.join(mine[0])}', want 'ED#ELARA {' '.join(cols)}' (rest ***)"); bad = 1
sys.exit(bad)
EOF

# --- Creatures: script names, BG1 voice (BGFEML8), BG1 shield (SHLD03A) -------
python3 -I - "$OV" <<'EOF' || FAILED=1
import sys, os, glob, struct
ov = sys.argv[1]
bad = 0
def cre(name):
    with open(os.path.join(ov, name), "rb") as f: return f.read()
def cstr(d, off, n): return d[off:off+n].split(b"\0", 1)[0].decode("latin-1")
for name in ("ED#ELARA.CRE", "ED#E2.CRE", "ED#E2T.CRE"):
    d = cre(name)
    if cstr(d, 0x280, 32).upper() != "ED#ELARA":
        print(f"check: {name} script name is '{cstr(d, 0x280, 32)}', want ED#ELARA"); bad = 1
for p in glob.glob(os.path.join(ov, "ED#*.CRE")):
    d = open(p, "rb").read()
    if cstr(d, 0x280, 32).upper() == "ED#E2":
        print(f"check: {os.path.basename(p)} uses script name ED#E2"); bad = 1
# Voice: every soundset slot listed in CHARSND.2DA holds the BGFEML8 strref.
lines = open(os.path.join(ov, "CHARSND.2DA"), encoding="latin-1").read().splitlines()
hdr = lines[2].split()
col = [h.upper() for h in hdr].index("BGFEML8") + 1
d = cre("ED#ELARA.CRE")
checked = 0
for l in lines[3:]:
    r = l.split()
    # Slot 74 (0x1cc) is the biography strref, not a sound.
    if len(r) <= col or not r[0].isdigit() or int(r[0]) >= 100 or int(r[0]) == 74: continue
    want = int(r[col]); got = struct.unpack_from("<i", d, 0xa4 + int(r[0]) * 4)[0]
    checked += 1
    if got != want:
        print(f"check: ED#ELARA.CRE sound slot {r[0]} is {got}, want BGFEML8 {want}"); bad = 1
if checked == 0:
    print("check: no CHARSND.2DA slot compared for BGFEML8"); bad = 1
# Items: the BG1 Medium Shield SHLD03A, not BG2's SHLD03.
off, cnt = struct.unpack_from("<II", d, 0x2bc)
items = [cstr(d, off + i * 0x14, 8).upper() for i in range(cnt)]
if "SHLD03A" not in items or "SHLD03" in items:
    print(f"check: ED#ELARA.CRE items {items}: want SHLD03A and no SHLD03"); bad = 1
sys.exit(bad)
EOF

# --- Source: CreateCreature names a CRE file, never the script name ---------
# %ed_dv% is her script name (ED#E2 on BG2:EE, ED#ELARA on EET); the SoA
# creature file is ED#E2.CRE on both. A CreateCreature("%ed_dv%",...) only
# works by accident on BG2:EE.
BAD_CC=$(grep -rn 'CreateCreature("%ed_dv%"' "$REPO_DIR/ED_Elara" 2>/dev/null)
[ -z "$BAD_CC" ] || fail "CreateCreature uses the script name %ed_dv% as a CRE file: $BAD_CC"

# --- Decompile the mod's and the patched vanilla BCS/DLG ----------------------
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
mkdir "$WORK/out"
PATCHED=$(sed -n 's/^# patched: *//p' "$FILES_LIST" | grep -iE '\.(BCS|DLG)$')
# EET_end recompiles files with lower-case extensions (ED#E2.dlg), so copy by
# case-insensitive name and give every copy an upper-case name.
copy_up() { # SOURCE-PATH -> out/NAME in upper case
  cp "$1" "$WORK/out/$(basename "$1" | tr '[:lower:]' '[:upper:]')"
}
find "$OV" -maxdepth 1 -type f \( -iname 'ED#*.BCS' -o -iname 'ED#*.DLG' \) | while read -r f; do copy_up "$f"; done
# The SoD banter files of Corwin, Glint, Dorn and Neera, which the mod creates when missing.
for f in BDCORWIB.DLG BDGLINTB.DLG BDDORNB.DLG BDNEERAB.DLG; do
  g=$(find "$OV" -maxdepth 1 -type f -iname "$f" | head -1)
  [ -n "$g" ] && copy_up "$g" || fail "override/$f missing"
done
for f in $PATCHED; do
  [ -f "$OV/$f" ] && copy_up "$OV/$f" || fail "override/$f missing"
done
# EET's ToB start, which the mod does not patch: checked to never name her.
for f in AR4000.BCS; do
  g=$(find "$OV" -maxdepth 1 -type f -iname "$f" | head -1)
  [ -n "$g" ] && copy_up "$g" || fail "override/$f missing"
done
# BG2304's area script, named in the ARE header (0x94) as lib/bg1.tpa reads it.
SPAWN_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1"))' "$OV/BG2304.ARE" 2>/dev/null)
[ -n "$SPAWN_SCRIPT" ] || fail "could not read the area script name of override/BG2304.ARE"
SPAWN_SCRIPT=$(echo "$SPAWN_SCRIPT" | tr '[:lower:]' '[:upper:]')
[ -n "$SPAWN_SCRIPT" ] && { [ -f "$OV/$SPAWN_SCRIPT.BCS" ] && copy_up "$OV/$SPAWN_SCRIPT.BCS" || fail "override/$SPAWN_SCRIPT.BCS missing"; }
# BG2400 (Peldvale) script, for the Corvin Hask spawn block.
HASK_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$OV/BG2400.ARE" 2>/dev/null)
[ -n "$HASK_SCRIPT" ] || fail "could not read the area script name of override/BG2400.ARE"
[ -n "$HASK_SCRIPT" ] && { [ -f "$OV/$HASK_SCRIPT.BCS" ] && copy_up "$OV/$HASK_SCRIPT.BCS" || fail "override/$HASK_SCRIPT.BCS missing"; }
# BG2700 (the cache, Lion's Way) and BG3200 (the meeting place, High Hedge):
# the scripts that spawn the ravine fights, named in their ARE headers.
CACHE_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$OV/BG2700.ARE" 2>/dev/null)
[ -n "$CACHE_SCRIPT" ] || fail "could not read the area script name of override/BG2700.ARE"
[ -n "$CACHE_SCRIPT" ] && { [ -f "$OV/$CACHE_SCRIPT.BCS" ] && copy_up "$OV/$CACHE_SCRIPT.BCS" || fail "override/$CACHE_SCRIPT.BCS missing"; }
MEET_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$OV/BG3200.ARE" 2>/dev/null)
[ -n "$MEET_SCRIPT" ] || fail "could not read the area script name of override/BG3200.ARE"
[ -n "$MEET_SCRIPT" ] && { [ -f "$OV/$MEET_SCRIPT.BCS" ] && copy_up "$OV/$MEET_SCRIPT.BCS" || fail "override/$MEET_SCRIPT.BCS missing"; }
# BG0118 (the mercenaries' back room) and BG0100 (the widow's plaza): the scripts that
# spawn the epilogue's hideout and widow, named in their ARE headers.
HIDE6_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$OV/BG0118.ARE" 2>/dev/null)
[ -n "$HIDE6_SCRIPT" ] || fail "could not read the area script name of override/BG0118.ARE"
[ -n "$HIDE6_SCRIPT" ] && { [ -f "$OV/$HIDE6_SCRIPT.BCS" ] && copy_up "$OV/$HIDE6_SCRIPT.BCS" || fail "override/$HIDE6_SCRIPT.BCS missing"; }
CITY_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$OV/BG0100.ARE" 2>/dev/null)
[ -n "$CITY_SCRIPT" ] || fail "could not read the area script name of override/BG0100.ARE"
[ -n "$CITY_SCRIPT" ] && { [ -f "$OV/$CITY_SCRIPT.BCS" ] && copy_up "$OV/$CITY_SCRIPT.BCS" || fail "override/$CITY_SCRIPT.BCS missing"; }
(cd "$WORK" && ls out | sed 's|^|out/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out out >"$WORK/decompile.log" 2>&1)
for f in "$WORK"/out/*.BCS "$WORK"/out/*.DLG; do
  b=$(basename "$f"); s="${b%.*}"
  # An empty script (the dream scripts) decompiles to an empty .baf.
  case "$b" in *.BCS) d="$WORK/out/$s.baf"; t=-e ;; *) d="$WORK/out/$s.d"; t=-s ;; esac
  [ $t "$d" ] || { fail "could not decompile $b"; DECOMP_BAD=1; }
done
[ -z "${DECOMP_BAD:-}" ] || tail -5 "$WORK/decompile.log"
if [ -n "${ED_CHECK_KEEP:-}" ]; then
  mkdir -p "$ED_CHECK_KEEP" && cp "$WORK"/out/*.baf "$WORK"/out/*.d "$ED_CHECK_KEEP"/
fi
O="$WORK/out"

# --- "ED#E2" only as a resource name ------------------------------------------
# Allowed: ChangeAIScript("ED#E2", SetDialog(ue)("ED#E2", CreateCreature("ED#E2".
for f in "$O"/*.baf "$O"/*.d; do
  hits=$(perl -pe 's/(ChangeAIScript|SetDialog(?:ue)?|CreateCreature)\("ED#E2"//gi' "$f" | grep -ci '"ED#E2"')
  [ "$hits" = 0 ] || fail "$(basename "$f") uses \"ED#E2\" as a script name ($hits lines)"
done

# --- BG1 paths ------------------------------------------------------------------
has() { /usr/bin/grep -qiF "$2" "$1" 2>/dev/null || fail "$3"; }
hasnot() { ! /usr/bin/grep -qiF "$2" "$1" 2>/dev/null || fail "$3"; }
# Spawn block in BG2304's script.
if [ -n "$SPAWN_SCRIPT" ]; then
  /usr/bin/awk '
    /^IF/ { a = b = 0 }
    index($0, "Global(\"ED#ElaraSpawned\",\"GLOBAL\",0)") { a = 1 }
    index($0, "CreateCreature(\"ED#ELARA\"") { b = 1 }
    /^END/ { if (a && b) found = 1 }
    END { exit !found }' "$O/$SPAWN_SCRIPT.baf" || fail "$SPAWN_SCRIPT.BCS (BG2304's script) has no spawn block"
fi
# BG1 "_" dialogues get the BG1 content; BG2's namesakes get only theirs.
has "$O/BMINSC_.d" "ED#ElaraBMinsc" "BMINSC_.DLG has no Elara banter"
has "$O/BEDWIN_.d" "ED#ElaraBEdwin" "BEDWIN_.DLG has no Elara banter"
has "$O/NEB_.d" "ED#ElaraNeb" "NEB_.DLG has no Elara interjection"
has "$O/TAZOK_.d" "ED#ElaraTazok" "TAZOK_.DLG has no Elara interjection"
hasnot "$O/BMINSC.d" "ED#ElaraBMinsc" "BG2's BMINSC.DLG got the BG1 banter"
hasnot "$O/BEDWIN.d" "ED#ElaraBEdwin" "BG2's BEDWIN.DLG got the BG1 banter"
# Imoen's BG1 script name.
has "$O/ED#ELARB.d" "IsValidForPartyDialogue(\"IMOEN2\")" "ED#ELARB.DLG does not use IMOEN2"
hasnot "$O/ED#ELARB.d" "IsValidForPartyDialogue(\"Imoen\")" "ED#ELARB.DLG still uses Imoen"
# BG1 areas: Candlekeep is BG26xx in the dismissal dialogue, never AR26xx.
cat "$O"/ED#ELAR*.d > "$WORK/elar.d"
has "$WORK/elar.d" "AreaCheck(\"BG2600\")" "ED#ELAR*.DLG have no BG2600 (Candlekeep) check"
hasnot "$WORK/elar.d" "AreaCheck(\"AR26" "ED#ELAR*.DLG check AR26xx instead of BG26xx"

# --- BG1 content closes after chapter 7 (the party can return to BG1 areas) ----
gate_all "$O" "$O/$SPAWN_SCRIPT.baf" "$O/$HASK_SCRIPT.baf" "$O/NEB_.d $O/TAZOK_.d" "$O/$J1.d"
# Her BG1 talk states: in ED#ELARJ, which EET_end merges into ED#E2J.
gate_talk_states "$O/$J1.d"
gate_flirt "$O/$J1.d"
gate_talk9 "$O/$J1.d"
# Her eight new talks with the player (ED#ElaraTalkB, bg1/dlg/talks_group.d).
python3 -I "$REPO_DIR/tools/tests/group-gate.py" "$O" "$J1" || FAILED=1
gate_hask "$O/ED#HASK.baf"
gate_ravine "$O/$J1.d" "$O/ED#ELARA.baf" "$O/BG1900.baf" "$O/$HASK_SCRIPT.baf"
gate_ravine_fights "$O/$J1.d" "$O/ED#ELARA.baf" "$O/$CACHE_SCRIPT.baf" "$O/$MEET_SCRIPT.baf" "$O/BALDUR.baf" "$OV"
gate_peldvale "$O/$J1.d" "$O/ED#ELARA.baf" "$O/$HASK_SCRIPT.baf" "$O/ED#HASKM.baf" "$OV"
gate_athkatla "$O/$J1.d" "$O/ED#ELARA.baf" "$O/$HIDE6_SCRIPT.baf" "$O/$CITY_SCRIPT.baf" "$O/BALDUR.baf" "$O" "$OV"
gate_banters "$O/ED#ELARB.d" "$O/BIMOEN.d" "$O/BKHALI.d" "$O/BJAHEI.d" "$O/BAJANT.d" "$O/BMINSC_.d" "$O/BVICON.d" "$O/BEDWIN_.d"

# --- SoD rejoin and dismissal (lib/sod.tpa) -----------------------------------
# BD0101, BD7100 and BD3000 name scripts of their own names in their ARE headers.
sod_move_block "$O/BD0101.baf" BD0101 'Global("ED#SoDMoved","GLOBAL",0)' 1
sod_move_block "$O/BD7100.baf" BD7100 'GlobalLT("ED#SoDMoved","GLOBAL",3)' 3
sod_move_block "$O/BD3000.baf" BD3000 'GlobalLT("ED#SoDMoved","GLOBAL",4)' 4
sod_dialogue "$O/ED#ELARP.d"
# Her SoD banters and interjections; BDBANTER.2DA must name Corwin's and
# Glint's, Dorn's and Neera's banter files as the ones the mod puts her banters in (EET core's
# table has these rows; before EET_end it has CRLF line ends).
sod_talks "$O" ED#E2J eet
sod_flirt "$O" ED#E2J
python3 -I "$REPO_DIR/tools/tests/soa-flirt-gate.py" talk1 "$O/ED#E2J.d" || FAILED=1
python3 -I "$REPO_DIR/tools/tests/soa-flirt-gate.py" reunion "$O/ED#E2.d" || FAILED=1
for r in CORWIN:BDCORWIB GLINT:BDGLINTB DORN:BDDORNB NEERA:BDNEERAB; do
  /usr/bin/awk -v k="${r%%:*}" -v v="${r#*:}" '{ sub(/\r$/, "") } NR > 3 && toupper($1) == k && toupper($2) == v { f = 1 } END { exit !f }' \
    "$OV/BDBANTER.2DA" || fail "BDBANTER.2DA has no row '${r%%:*} ${r#*:}'"
done

# --- Transfers into her join files resolve (EET_end merges them into ED#E2J) --
# Every EXTERN into ED#E2J, ED#ELARJ or ED#E25J, in her own DLGs and the
# vanilla DLGs she patches, must name a state that exists in the target. With
# EET_end installed every one of them points into ED#E2J.
perl -e '
  my %n; my $bad = 0; my $seen = 0;
  for my $f (@ARGV) { open my $h, "<", $f or next; local $/; my $t = <$h>;
    (my $b = $f) =~ s{.*/}{}; $b =~ s/\.d$//i; $n{uc $b} = () = $t =~ /^IF .*?THEN BEGIN \d+/msg; }
  for my $f (@ARGV) { open my $h, "<", $f or next; local $/; my $t = <$h>;
    while ($t =~ /EXTERN ~(ED#E2J|ED#ELARJ|ED#E25J)~ (\d+)/gi) {
      my ($to, $s) = (uc $1, $2); $seen++;
      if (!exists $n{$to} || $s >= $n{$to}) {
        (my $b = $f) =~ s{.*/}{};
        print "check: $b: EXTERN ~$to~ $s, but $to has ", ($n{$to} // "no"), " states\n"; $bad = 1; } } }
  print "check: no EXTERN into her join files found\n" and $bad = 1 unless $seen;
  exit $bad' "$O"/*.d || FAILED=1

# --- SoD to SoA (lib/eet.tpa): AR0903 spawn, arrest, K#TELBGT, reunion, caravan --
python3 -I "$REPO_DIR/tools/tests/eet-soa-gate.py" "$O" || FAILED=1

# --- ToB on EET (lib/tob.tpa, lib/eet.tpa): Fate Spirit, AR4500, ED#E225 ----
python3 -I "$REPO_DIR/tools/tests/eet-tob-gate.py" "$O" || FAILED=1

# --- ToB chapters: vanilla 9 is 21 on EET -----------------------------------------
has "$O/ED#E225.baf" "GlobalGT(\"Chapter\",\"GLOBAL\",21)" "ED#E225.BCS has no chapter 21 check"
hasnot "$O/ED#E225.baf" "GlobalGT(\"Chapter\",\"GLOBAL\",9)" "ED#E225.BCS still uses chapter 9"

# --- Life-arc counter ED#Arc: floors 20/30/40 in ED#E2, 50 in ED#E225 only (chapters +12), 10 in the SoD areas ---
. "$REPO_DIR/tools/tests/arc-gate.sh"
arc_floor "$O/ED#E2.baf" 20 'GlobalGT("Chapter","GLOBAL",13)' || FAILED=1
arc_floor "$O/ED#E2.baf" 30 'GlobalGT("Chapter","GLOBAL",15)' 'GlobalGT("ED#E2Quest","GLOBAL",1)' || FAILED=1
arc_floor "$O/ED#E2.baf" 40 'GlobalGT("Chapter","GLOBAL",17)' 'GlobalGT("ED#E2Quest","GLOBAL",1)' 'GlobalGT("ED#Arc","GLOBAL",30)' || FAILED=1
arc_floor "$O/ED#E225.baf" 50 || FAILED=1
arc_no_set "$O/ED#E2.baf" 50 || FAILED=1
for v in 20 30 40; do arc_no_set "$O/ED#E225.baf" $v || FAILED=1; done
arc_min_gate "$O/ED#E2B.d" 20 || FAILED=1
arc_open_free "$O/ED#E2B.d" || FAILED=1
arc_hearing_variants "$O/ED#E2B.d" || FAILED=1
arc_opener_has "$O/BANOMEN.d" Anomen1 'Global("AnomenIsKnight","GLOBAL",1)' || FAILED=1
# SoA arc banters (arc.d): three with the player in ED#E2B, three chains gated on the stage
for v in 20 30 40; do
  arc_player_states "$O/ED#E2B.d" $v 1 'IsValidForPartyDialogue("ED#ELARA")' 'See("ED#ELARA")' 'CombatCounter(0)' '!See([ENEMY])' || FAILED=1
done
for spec in BKELDOR:Keldorn1:19 BANOMEN:Anomen1:29 ED#E2B:Mazzy1:39; do
  f=${spec%%:*}; r=${spec#*:}; g=${r%%:*}; n=${r#*:}
  /usr/bin/awk -v a="Global(\"ED#ArcB$g\",\"GLOBAL\",0)" -v b="GlobalGT(\"ED#Arc\",\"GLOBAL\",$n)" -v c="SetGlobal(\"ED#ArcB$g\",\"GLOBAL\",1)" '
    /^IF/ { x = y = z = 0 }
    { if (index($0, a)) x = 1; if (index($0, b)) y = 1; if (index($0, c)) z = 1 }
    /^END/ { if (x && y && z) found = 1 }
    END { exit !found }' "$O/$f.d" || fail "$f: arc banter ED#ArcB$g is not gated on ED#Arc above $n"
done
for f in BKELDOR BANOMEN BMAZZY; do
  hasnot "$O/$f.d" 'SetGlobal("ED#Arc",' "$f: a companion arc banter sets ED#Arc"
done
# ToB arc banters (tob/dlg/arc.d): two with the player in ED#E25B (her ToB banter file on EET
# too), Sarevok (BSAREV25) and Jaheira (BJAHEI25) chains gated on the stage
arc_min_gate "$O/ED#E25B.d" 50 || FAILED=1
arc_player_states "$O/ED#E25B.d" 50 2 'IsValidForPartyDialogue("ED#ELARA")' 'See("ED#ELARA")' 'CombatCounter(0)' '!See([ENEMY])' || FAILED=1
arc_open_free "$O/ED#E25B.d" || FAILED=1
arc_exclusive_fallbacks "$O/ED#E25B.d" || FAILED=1
arc_exclusive_fallbacks "$O/ED#E2B.d" 'ED#E2Quest","GLOBAL",3' || FAILED=1
arc_state_body_has "$O/ED#E25B.d" 50 'RealSetGlobalTimer("ED#ArcTobT"' || FAILED=1
arc_player_states "$O/ED#E25B.d" 51 1 'RealGlobalTimerExpired("ED#ArcTobT","GLOBAL")' || FAILED=1
has "$O/ED#E25B.d" 'Global("IS#RivFreeze","GLOBAL",0)' "ED#E25B: the romance closing line of arc banter 2 does not check IS#RivFreeze 0"
has "$O/ED#E25B.d" 'Global("ED#E2RomActive","GLOBAL",1)' "ED#E25B: arc banter 2 has no line for an active romance"
arc_played_once "$O" || FAILED=1
for spec in BSAREV25:Sarevok1:49 BJAHEI25:Jaheira1:51; do
  f=${spec%%:*}; r=${spec#*:}; g=${r%%:*}; n=${r#*:}
  /usr/bin/awk -v a="Global(\"ED#ArcB$g\",\"GLOBAL\",0)" -v b="GlobalGT(\"ED#Arc\",\"GLOBAL\",$n)" -v c="SetGlobal(\"ED#ArcB$g\",\"GLOBAL\",1)" '
    /^IF/ { x = y = z = 0 }
    { if (index($0, a)) x = 1; if (index($0, b)) y = 1; if (index($0, c)) z = 1 }
    /^END/ { if (x && y && z) found = 1 }
    END { exit !found }' "$O/$f.d" || fail "$f: arc banter ED#ArcB$g is not gated on ED#Arc above $n"
  hasnot "$O/$f.d" 'SetGlobal("ED#Arc",' "$f: a companion arc banter sets ED#Arc"
done
arc_player_states "$O/ED#ELARB.d" 0 4 'IsValidForPartyDialogue("ED#ELARA")' 'See("ED#ELARA")' 'CombatCounter(0)' '!See([ENEMY])' || FAILED=1
arc_floor "$O/BD0101.baf" 10 'BeenInParty("ED#ELARA")' || FAILED=1
arc_floor "$O/BD7100.baf" 10 'BeenInParty("ED#ELARA")' || FAILED=1
arc_floor "$O/BD3000.baf" 10 'BeenInParty("ED#ELARA")' || FAILED=1

# Wave 3 plot talks 20-24 (chapters +12).
python3 -I "$REPO_DIR/tools/tests/wave3-gate.py" "$O" 12 || FAILED=1
# Wave 3 part 2 (v0.13.0): the 21 SoA and 10 ToB reactions and the three ToB
# banters (their targets are listed as patched files in eet-files.txt, so they
# are decompiled into $O).
python3 -I "$REPO_DIR/tools/tests/wave3b-gate.py" all "$O" 12 || FAILED=1
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$O" "$REPO_DIR/ED_Elara/bg2/dlg/reactions2.d" ED#E2J || FAILED=1
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$O" "$REPO_DIR/ED_Elara/tob/dlg/reactions.d" ED#E25J,ED#E2J || FAILED=1
# BG1 interjections never make her run the speaker's actions (Enemy(), LOCALS...),
# and I_C_T2 sits only on states whose transitions share their actions.
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$O" "$REPO_DIR/ED_Elara/bg1/dlg/interjections.d" ED#ELARJ,ED#E2J || FAILED=1

[ "$FAILED" = 0 ] && echo "eet-checks: all checks passed"
exit $FAILED
