#!/bin/sh
# Install, verify and uninstall ED_Elara in a game folder, then leave the game
# as it was found.
#
# Usage: tools/tests/check-install.sh GAME_DIR EXPECT_FILE
#
# EXPECT_FILE lists one override/ file per line. A line "# patched: NAME" names
# a resource that the mod patches in place; its SHA-1 (or absence) must be the
# same before install and after uninstall. Exit 0 = pass; otherwise prints
# "FAIL: <reason>" and exits 1. If the mod was installed at the start it is
# reinstalled from the current repo at the end; if that fails the script fails.
# WeiDU never removes strings from dialog.tlk on uninstall, so the script saves
# lang/en_US/dialog.tlk after the first uninstall and puts it back after the
# last one; a failed run leaves the mod (and its strings) installed.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
EXPECT=${2:-}
if [ -z "$GAME_DIR" ] || [ ! -f "$GAME_DIR/chitin.key" ] || [ ! -f "$EXPECT" ]; then
  echo "Usage: $0 GAME_DIR EXPECT_FILE" >&2
  exit 2
fi
INSTALL="$REPO_DIR/tools/dev-install.sh"
OVERRIDE="$GAME_DIR/override"
TLK="$GAME_DIR/lang/en_US/dialog.tlk"
TLK_SAVE=$(mktemp -d)/dialog.tlk

sha() { # SHA-1 of override/NAME, or "absent"
  if [ -f "$OVERRIDE/$1" ]; then shasum -a 1 "$OVERRIDE/$1" | cut -d' ' -f1; else echo absent; fi
}

WAS_INSTALLED=0
grep -qi '^~ED_ELARA/ED_ELARA.TP2~' "$GAME_DIR/WeiDU.log" 2>/dev/null && WAS_INSTALLED=1

# Reinstall the mod if it was installed at the start. Returns non-zero if that fails.
restore() {
  if [ "$WAS_INSTALLED" = 1 ]; then
    if "$INSTALL" "$GAME_DIR" reinstall >/dev/null 2>&1; then
      echo "restored: ED_Elara reinstalled"
    else
      echo "FAIL: could not reinstall ED_Elara to restore the game folder"
      return 1
    fi
  fi
}
fail() { echo "FAIL: $1"; restore; exit 1; }

FILES=$(grep -v '^#' "$EXPECT" | grep -v '^$')
PATCHED=$(sed -n 's/^# patched: *//p' "$EXPECT")

# 1. Clean baseline (uninstall if present), then record checksums.
"$INSTALL" "$GAME_DIR" uninstall >/dev/null 2>&1 || fail "initial uninstall failed"
BEFORE=$(for p in $PATCHED; do echo "$p $(sha "$p")"; done)
TLK_MODE=$(stat -f '%Lp' "$TLK")
cp -p "$TLK" "$TLK_SAVE" || fail "could not save dialog.tlk"

# 2. Install and check every expected file exists.
"$INSTALL" "$GAME_DIR" install >/dev/null 2>&1 || fail "install failed"
for f in $FILES; do
  [ -f "$OVERRIDE/$f" ] || fail "missing after install: override/$f"
done
grep -qi '^~ED_ELARA/ED_ELARA.TP2~' "$GAME_DIR/WeiDU.log" || fail "WeiDU.log has no ED_Elara entry"

# 3. Uninstall: nothing created remains, patched files are back to their original checksum.
"$INSTALL" "$GAME_DIR" uninstall >/dev/null 2>&1 || fail "uninstall failed"
for f in $FILES; do
  case " $(echo $PATCHED) " in *" $f "*) continue ;; esac
  [ ! -e "$OVERRIDE/$f" ] || fail "left behind after uninstall: override/$f"
done
AFTER=$(for p in $PATCHED; do echo "$p $(sha "$p")"; done)
if [ "$BEFORE" != "$AFTER" ]; then
  echo "before:"; echo "$BEFORE"; echo "after:"; echo "$AFTER"
  fail "patched files differ after uninstall"
fi
cp "$TLK_SAVE" "$TLK" && chmod "$TLK_MODE" "$TLK" || fail "could not restore dialog.tlk"
rm -rf "$(dirname "$TLK_SAVE")"

restore || exit 1
echo "PASS: $(echo "$FILES" | wc -l | tr -d ' ') files installed and removed, $(echo "$PATCHED" | wc -w | tr -d ' ') patched files restored"
