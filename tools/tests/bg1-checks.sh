#!/bin/sh
# Structural checks of a BG:EE game with ED_Elara component 0, run by
# check-install.sh (or regress.sh) while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/bg1-files.txt tools/tests/bg1-checks.sh
#
# Decompiles from GAME_DIR/override into a temporary folder (the game folder is
# only read) and asserts that BG1-only content closes after chapter 7: see
# chapter-gate.sh. With ED_CHECK_KEEP=DIR the decompiled files are copied to DIR. Exit 0 = pass; otherwise prints "check: <reason>" lines and
# exits 1.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OV="$GAME_DIR/override"
FAILED=0
fail() { echo "check: $1"; FAILED=1; }
. "$REPO_DIR/tools/tests/chapter-gate.sh"
. "$REPO_DIR/tools/tests/arc-gate.sh"

grep -qi '^~ED_ELARA/ED_ELARA.TP2~ #[0-9]* #0 ' "$GAME_DIR/WeiDU.log" || { echo "check: WeiDU.log has no ED_Elara component 0"; exit 1; }

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
mkdir "$WORK/out"
mkdir "$WORK/are"
area_script() { # AREA -> upper-case name of the script in the ARE header (0x94)
  # Vanilla areas are in a BIF, not in override/: extract the .ARE from the game.
  (cd "$WORK" && "$WEIDU" --game . --out are --biff-get "$1.ARE" >/dev/null 2>&1)
  A="$WORK/are/$1.ARE"; [ -f "$A" ] || A="$WORK/are/$1.are"; [ -f "$A" ] || A="$OV/$1.ARE"
  python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$A" 2>/dev/null
}
S2304=$(area_script AR2304); S2400=$(area_script AR2400); S2700=$(area_script AR2700); S3200=$(area_script AR3200)
S0118=$(area_script AR0118); S0100=$(area_script AR0100)
[ -n "$S2304" ] && [ -n "$S2400" ] && [ -n "$S2700" ] && [ -n "$S3200" ] && [ -n "$S0118" ] && [ -n "$S0100" ] || fail "could not read the area scripts of AR2304 / AR2400 / AR2700 / AR3200 / AR0118 / AR0100"
for f in ED#ELARA.BCS ED#ELARB.DLG ED#ELARJ.DLG ED#HASK.BCS ED#HASKM.BCS BIMOEN.DLG BKHALI.DLG BJAHEI.DLG BAJANT.DLG BMINSC.DLG BVICON.DLG BEDWIN.DLG TARNES.DLG BASSIL.DLG BRAGE.DLG MULAHE.DLG NEB.DLG TRANZI.DLG TAZOK.DLG DAVAEO.DLG BELT.DLG KOVERA.DLG RIELTA.DLG SAREVO.DLG SCAR.DLG SLYTHE.DLG TAMOKO.DLG TETHTO.DLG ULCAST.DLG PRISM.DLG ENDER.DLG DELTAN2.DLG WINSKI.DLG ANGELO.DLG CYTHAN.DLG VAI.DLG MIRIAN.DLG "$S2304.BCS" "$S2400.BCS" "$S2700.BCS" "$S3200.BCS" "$S0118.BCS" "$S0100.BCS" BALDUR.BCS ED#E1FOE.BCS ED#E1L1.DLG ED#E1L2.DLG ED#E1L3.DLG ED#E1MLD.DLG ED#E1WID.DLG ED#E1MLD.BCS ED#E1MER.BCS ED#E1WID.BCS AR1900.BCS; do
  [ -f "$OV/$f" ] && cp "$OV/$f" "$WORK/out/$f" || fail "override/$f missing"
done
(cd "$WORK" && ls out | sed 's|^|out/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out out >"$WORK/decompile.log" 2>&1)
O="$WORK/out"
if [ -n "${ED_CHECK_KEEP:-}" ]; then
  mkdir -p "$ED_CHECK_KEEP" && cp "$O"/*.baf "$O"/*.d "$ED_CHECK_KEEP"/
fi
[ -f "$O/ED#ELARA.baf" ] || { fail "could not decompile ED#ELARA.BCS"; tail -5 "$WORK/decompile.log"; }

gate_all "$O" "$O/$S2304.baf" "$O/$S2400.baf" "$O/NEB.d $O/TAZOK.d" "$O/ED#ELARJ.d"
gate_talk_states "$O/ED#ELARJ.d"
gate_flirt "$O/ED#ELARJ.d"
gate_talk9 "$O/ED#ELARJ.d"
# Her eight new talks with the player (ED#ElaraTalkB, bg1/dlg/talks_group.d).
python3 -I "$REPO_DIR/tools/tests/group-gate.py" "$O" ED#ELARJ || FAILED=1
gate_hask "$O/ED#HASK.baf"
gate_ravine "$O/ED#ELARJ.d" "$O/ED#ELARA.baf" "$O/AR1900.baf" "$O/$S2400.baf"
gate_ravine_fights "$O/ED#ELARJ.d" "$O/ED#ELARA.baf" "$O/$S2700.baf" "$O/$S3200.baf" "$O/BALDUR.baf" "$OV"
gate_peldvale "$O/ED#ELARJ.d" "$O/ED#ELARA.baf" "$O/$S2400.baf" "$O/ED#HASKM.baf" "$OV"
gate_athkatla "$O/ED#ELARJ.d" "$O/ED#ELARA.baf" "$O/$S0118.baf" "$O/$S0100.baf" "$O/BALDUR.baf" "$O" "$OV"
# Life arc, stage 1: four banters with the player, ED#Arc 0-3, each raising by one.
arc_player_states "$O/ED#ELARB.d" 0 4 'IsValidForPartyDialogue("ED#ELARA")' 'See("ED#ELARA")' 'GlobalLT("CHAPTER","GLOBAL",8)' 'Global("SOD_fromimport","GLOBAL",0)' 'CombatCounter(0)' '!See([ENEMY])' 'StateCheck("ED#ELARA",STATE_SLEEPING)' || FAILED=1
arc_min_gate "$O/ED#ELARB.d" 0 || FAILED=1
gate_banters "$O/ED#ELARB.d" "$O/BIMOEN.d" "$O/BKHALI.d" "$O/BJAHEI.d" "$O/BAJANT.d" "$O/BMINSC.d" "$O/BVICON.d" "$O/BEDWIN.d"

# A never-recruited BG1 Elara leaves once BG1 is over (chapter 8 on): her first
# block. On EET SoA creates another ED#ELARA; on BG:EE the chapter never passes
# 7 in BG1 areas, and with SoD only an Elara who was in the party is moved.
python3 -I - "$O/ED#ELARA.baf" <<'EOF2' || fail "ED#ELARA.BCS: the first block is not !InPartyAllowDead/ED#ElaraTalkTimerStarted 0/CHAPTER > 7 -> DestroySelf()"
import re, sys
t = open(sys.argv[1], encoding="latin-1").read()
m = re.search(r"^IF\n(.*?)^THEN\n(.*?)^END", t, re.M | re.S)
tr = sorted(l.strip().lower() for l in m.group(1).splitlines() if l.strip()) if m else []
ac = [l.strip().lower() for l in m.group(2).splitlines() if l.strip() and not l.strip().startswith("RESPONSE")] if m else []
sys.exit(0 if tr == sorted(['!inpartyallowdead(myself)', 'global("ed#elaratalktimerstarted","global",0)', 'globalgt("chapter","global",7)']) and ac == ["destroyself()"] else 1)
EOF2

# BG1 interjections never make her run the speaker's actions (Enemy(), LOCALS...),
# and I_C_T2 sits only on states whose transitions share their actions.
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$O" "$REPO_DIR/ED_Elara/bg1/dlg/interjections.d" ED#ELARJ || FAILED=1

[ "$FAILED" = 0 ] && echo "bg1-checks: all checks passed"
exit $FAILED
