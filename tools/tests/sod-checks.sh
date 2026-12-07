#!/bin/sh
# Structural checks of a BG:EE game with Siege of Dragonspear and ED_Elara
# component 0, run by regress.sh (or check-install.sh) while the mod is
# installed:
#
#   tools/tests/regress.sh SRC_GAME REPO "0" OUT tools/tests/sod-checks.sh
#
# Runs bg1-checks.sh first, then asserts the SoD rejoin (lib/sod.tpa): her
# BDDIALOG.2DA row (and BDBANTER.2DA row if the game has that table), the
# rejoin blocks in the scripts of BD0101 and BD3000 (read from their ARE
# headers), and ED#ELARP's reunion and chapter 13 states (sod-gate.sh).
# Decompiles into a temporary folder; the game folder is only read. With
# ED_CHECK_KEEP=DIR the decompiled files are copied to DIR. Exit 0 = pass;
# otherwise prints "check: <reason>" lines and exits 1.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OV="$GAME_DIR/override"
FAILED=0
fail() { echo "check: $1"; FAILED=1; }
. "$REPO_DIR/tools/tests/sod-gate.sh"

"$REPO_DIR/tools/tests/bg1-checks.sh" "$GAME_DIR" || FAILED=1

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
# The merged SoD BIFs live in sod-dlc/.
[ -e "$GAME_DIR/sod-dlc" ] && ln -s "$GAME_DIR/sod-dlc" "$WORK/sod-dlc"
mkdir "$WORK/out" "$WORK/are"
(cd "$WORK" && "$WEIDU" --game . --noautoupdate --list-files 2>/dev/null) | grep -qi '^BD0103\.ARE' ||
  { echo "check: $GAME_DIR has no Siege of Dragonspear (BD0103.ARE)"; exit 1; }

# --- NPC tables -----------------------------------------------------------------
python3 -I - "$OV" <<'PY' || FAILED=1
import sys, os
ov = sys.argv[1]
bad = 0
for t, cols, need in (("BDDIALOG", ["ED#ELARP", "ED#ELARJ", "ED#ELARD"], True),
                      ("BDBANTER", ["ED#ELARB"], False)):
    p = os.path.join(ov, t + ".2DA")
    if not os.path.exists(p):
        if need: print(f"check: override/{t}.2DA missing"); bad = 1
        else: print(f"sod-checks: no {t}.2DA in this game (INTERDIA.2DA row is used)")
        continue
    rows = [l.split() for l in open(p, encoding="latin-1").read().splitlines()[3:]]
    mine = [r for r in rows if r and r[0].upper() == "ED#ELARA"]
    if len(mine) != 1 or [c.upper() for c in mine[0][1:len(cols) + 1]] != cols:
        print(f"check: {t}.2DA rows for ED#ELARA: {mine}, want one 'ED#ELARA {' '.join(cols)}'"); bad = 1
sys.exit(bad)
PY

# --- Decompile the two SoD area scripts and ED#ELARP -----------------------------
area_script() { # AREA -> upper-case name of the script in the ARE header (0x94)
  A="$OV/$1.ARE"
  if [ ! -f "$A" ]; then
    (cd "$WORK" && "$WEIDU" --game . --noautoupdate --out are --biff-get "$1.ARE" >/dev/null 2>&1)
    A="$WORK/are/$1.ARE"
  fi
  python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$A" 2>/dev/null
}
S0101=$(area_script BD0101); S3000=$(area_script BD3000)
[ -n "$S0101" ] && [ -n "$S3000" ] || fail "could not read the area scripts of BD0101 / BD3000"
for f in ED#ELARP.DLG "$S0101.BCS" "$S3000.BCS"; do
  [ -f "$OV/$f" ] && cp "$OV/$f" "$WORK/out/$f" || fail "override/$f missing"
done
for f in "$WORK"/out/*; do
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out out "out/$(basename "$f")" >>"$WORK/decompile.log" 2>&1)
done
O="$WORK/out"
[ -n "${ED_CHECK_KEEP:-}" ] && mkdir -p "$ED_CHECK_KEEP" && cp "$O"/*.baf "$O"/*.d "$ED_CHECK_KEEP"/ 2>/dev/null

sod_move_block "$O/$S0101.baf" BD0101 'Global("ED#SoDMoved","GLOBAL",0)' 1
sod_move_block "$O/$S3000.baf" BD3000 'GlobalLT("ED#SoDMoved","GLOBAL",2)' 2
sod_dialogue "$O/ED#ELARP.d"

[ "$FAILED" = 0 ] && echo "sod-checks: all checks passed"
exit $FAILED
