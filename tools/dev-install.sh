#!/bin/sh
# Copy the mod into a BG:EE installation and (re)install it with WeiDU.
#
# Usage:
#   tools/dev-install.sh "/path/to/Baldur's Gate Enhanced Edition" [install|uninstall|reinstall]
#
# The game path can also be given through the BGEE_DIR environment variable.
# The folder must contain chitin.key. If the game has Siege of Dragonspear as
# dlc/sod-dlc.zip, merge it first with DLC Merger (see README.md).
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
GAME_DIR=${1:-${BGEE_DIR:-}}
ACTION=${2:-reinstall}

if [ -z "$GAME_DIR" ] || [ ! -f "$GAME_DIR/chitin.key" ]; then
  echo "Give the BG:EE folder (the one with chitin.key) as the first argument or in BGEE_DIR." >&2
  exit 1
fi

if [ -f "$GAME_DIR/dlc/sod-dlc.zip" ]; then
  echo "dlc/sod-dlc.zip is still active: merge it with DLC Merger before installing mods." >&2
  exit 1
fi

case "$(uname -s)-$(uname -m)" in
  Darwin-*) WEIDU="$REPO_DIR/tools/weidu/weidu" ;;
  *) WEIDU=$(command -v weidu || true) ;;
esac
if [ -z "$WEIDU" ] || [ ! -x "$WEIDU" ]; then
  echo "WeiDU not found. Put the WeiDU binary in tools/weidu/ or on PATH." >&2
  exit 1
fi

cd "$GAME_DIR"
WEIDU_ARGS="--language 0 --use-lang en_US --no-exit-pause --noautoupdate --skip-at-view --log setup-ED_Elara.debug"

if [ "$ACTION" = uninstall ] || [ "$ACTION" = reinstall ]; then
  if [ -f setup-ED_Elara ] && grep -qi "ED_ELARA" WeiDU.log 2>/dev/null; then
    ./setup-ED_Elara $WEIDU_ARGS --force-uninstall 0 </dev/null
  fi
fi

if [ "$ACTION" = install ] || [ "$ACTION" = reinstall ]; then
  rm -rf ED_Elara
  cp -R "$REPO_DIR/ED_Elara" ED_Elara
  cp "$WEIDU" setup-ED_Elara
  ./setup-ED_Elara $WEIDU_ARGS --force-install 0 </dev/null
fi
