#!/bin/sh
# Structural checks of a BG:EE game with ED_Elara component 0, run by
# check-install.sh (or regress.sh) while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/bg1-files.txt tools/tests/bg1-checks.sh
#
# Decompiles from GAME_DIR/override into a temporary folder (the game folder is
# only read) and asserts that BG1-only content closes after chapter 7: see
# chapter-gate.sh. Exit 0 = pass; otherwise prints "check: <reason>" lines and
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
S2304=$(area_script AR2304); S2400=$(area_script AR2400)
[ -n "$S2304" ] && [ -n "$S2400" ] || fail "could not read the area scripts of AR2304 / AR2400"
for f in ED#ELARA.BCS ED#ELARB.DLG BIMOEN.DLG BKHALI.DLG BJAHEI.DLG BAJANT.DLG BMINSC.DLG BVICON.DLG BEDWIN.DLG TARNES.DLG BASSIL.DLG BRAGE.DLG MULAHE.DLG NEB.DLG TRANZI.DLG TAZOK.DLG DAVAEO.DLG "$S2304.BCS" "$S2400.BCS"; do
  [ -f "$OV/$f" ] && cp "$OV/$f" "$WORK/out/$f" || fail "override/$f missing"
done
(cd "$WORK" && ls out | sed 's|^|out/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out out >"$WORK/decompile.log" 2>&1)
O="$WORK/out"
[ -f "$O/ED#ELARA.baf" ] || { fail "could not decompile ED#ELARA.BCS"; tail -5 "$WORK/decompile.log"; }

gate_all "$O" "$O/$S2304.baf" "$O/$S2400.baf" "$O/NEB.d $O/TAZOK.d"
gate_banters "$O/ED#ELARB.d" "$O/BIMOEN.d" "$O/BKHALI.d" "$O/BJAHEI.d" "$O/BAJANT.d" "$O/BMINSC.d" "$O/BVICON.d" "$O/BEDWIN.d"

[ "$FAILED" = 0 ] && echo "bg1-checks: all checks passed"
exit $FAILED
