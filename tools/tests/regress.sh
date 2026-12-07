#!/bin/sh
# Regression harness: install ED_Elara into an APFS clone of a game folder and
# write a manifest of the resulting files, so two source trees can be compared.
#
# Usage: tools/tests/regress.sh SRC_GAME REPO_DIR "COMPONENTS" OUT_MANIFEST
#
# SRC_GAME     game folder with chitin.key; it is only read, never written
# REPO_DIR     repository (or worktree) whose ED_Elara folder is installed
# COMPONENTS   e.g. "0" for BG:EE or "1 2" for BG2:EE
# OUT_MANIFEST receives one "NAME SHA1" line per file: every override/ file
#              listed in tools/tests/bg1-files.txt and bg2-files.txt (absent
#              ones show as "absent"), plus lang/en_US/dialog.tlk as dialog.tlk
#
# The clone is made with `cp -cR` (copy-on-write, no space used). If the source
# already has ED_Elara installed (WeiDU.log), it is uninstalled in the clone
# first, with the clone's own setup-ED_Elara, so the manifest starts from the
# game without Elara. Other installed mods stay. The clone is deleted at the end.
set -eu

[ $# -eq 4 ] || { echo "Usage: $0 SRC_GAME REPO_DIR \"COMPONENTS\" OUT_MANIFEST" >&2; exit 2; }
SRC=$1; REPO=$(cd "$2" && pwd -P); COMPONENTS=$3
mkdir -p "$(dirname "$4")"
OUT=$(cd "$(dirname "$4")" && pwd -P)/$(basename "$4")
HERE=$(cd "$(dirname "$0")" && pwd)
SCRATCH=${TMPDIR:-/tmp}
SCRATCH=${REGRESS_SCRATCH:-$SCRATCH}

[ -f "$SRC/chitin.key" ] || { echo "SRC_GAME has no chitin.key: $SRC" >&2; exit 2; }
SRC=$(cd "$SRC" && pwd -P)
mkdir -p "$SCRATCH"; SCRATCH=$(cd "$SCRATCH" && pwd -P)
case "$SRC/" in "$SCRATCH"/*) echo "SRC_GAME is inside the scratch folder: $SRC" >&2; exit 2 ;; esac
[ -d "$REPO/ED_Elara" ] || { echo "no ED_Elara in $REPO" >&2; exit 2; }
WEIDU="$REPO/tools/weidu/weidu"
[ -x "$WEIDU" ] || WEIDU="$HERE/../weidu/weidu"
[ -x "$WEIDU" ] || { echo "WeiDU binary not found" >&2; exit 2; }

guard() { (cd "$SRC" && ls -lR . 2>&1 | shasum -a 1 | cut -d' ' -f1); }
GUARD_BEFORE=$(guard)

CLONE=$(mktemp -d "$SCRATCH/regress-clone.XXXXXX")
trap 'rm -rf "$CLONE"' EXIT INT TERM
G="$CLONE/game"
cp -cR "$SRC" "$G"
cd "$G"

ARGS="--language 0 --use-lang en_US --no-exit-pause --noautoupdate --skip-at-view --log setup-ED_Elara.debug"
# Remove an older ED_Elara that the source has installed (clone only).
if [ -f setup-ED_Elara ] && grep -qi '^~ED_ELARA/ED_ELARA.TP2~' WeiDU.log 2>/dev/null; then
  OLD=$(grep -i '^~ED_ELARA/ED_ELARA.TP2~' WeiDU.log | sed 's/.*#0 #\([0-9]*\).*/\1/' | sort -rn | tr '\n' ' ')
  ./setup-ED_Elara $ARGS --force-uninstall-list $OLD </dev/null >/dev/null 2>&1 || true
  if grep -qi '^~ED_ELARA/ED_ELARA.TP2~' WeiDU.log; then
    echo "FAIL: could not uninstall the old ED_Elara in the clone" >&2; exit 1
  fi
fi
rm -rf ED_Elara
cp -R "$REPO/ED_Elara" ED_Elara
cp "$WEIDU" setup-ED_Elara
./setup-ED_Elara $ARGS --force-install-list $COMPONENTS </dev/null >"$CLONE/install.log" 2>&1 || true
for c in $COMPONENTS; do
  grep -qi "^~ED_ELARA/ED_ELARA.TP2~ #0 #$c " WeiDU.log ||
    { echo "FAIL: component $c not installed; see $CLONE/install.log" >&2; tail -20 "$CLONE/install.log" >&2; trap - EXIT; exit 1; }
done

NAMES=$( { grep -hv '^#' "$HERE/bg1-files.txt" "$HERE/bg2-files.txt"
           grep -h '^# patched:' "$HERE/bg1-files.txt" "$HERE/bg2-files.txt" | sed 's/^# patched: *//'
         } | grep -v '^$' | sort -u)
{
  for n in $NAMES; do
    if [ -f "override/$n" ]; then echo "$n $(shasum -a 1 "override/$n" | cut -d' ' -f1)"; else echo "$n absent"; fi
  done
  echo "dialog.tlk $(shasum -a 1 lang/en_US/dialog.tlk | cut -d' ' -f1)"
} >"$OUT"

cd /
rm -rf "$CLONE"; trap - EXIT INT TERM
GUARD_AFTER=$(guard)
[ "$GUARD_BEFORE" = "$GUARD_AFTER" ] || { echo "FAIL: SRC_GAME changed during the run: $SRC" >&2; exit 1; }
echo "wrote $OUT ($(wc -l <"$OUT" | tr -d ' ') lines)"
