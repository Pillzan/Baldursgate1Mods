#!/bin/sh
# Check the installed WeiDU resources, including EET's merged join dialogue.
# ED_MATURE_CYCLE=1 also removes and reinstalls component 4 on a test copy.
set -eu

REPO=$(cd "$(dirname "$0")/../.." && pwd -P)
[ $# = 1 ] && [ -f "$1/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
GAME=$(cd "$1" && pwd -P)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
WEIDU="$REPO/tools/weidu/weidu"

comp_logged() {
  grep -qi "^~ED_ELARA/ED_ELARA.TP2~ #[0-9]* #$1 " "$GAME/WeiDU.log"
}
check_absent() {
  if grep -rla 'ED#Mature' "$GAME/override" | grep -q .; then
    echo "Mature scripts or dialogues found without component 4." >&2
    return 1
  fi
  if grep -qaF 'I’ve been thinking about taking you in my mouth since supper.' "$GAME/lang/en_US/dialog.tlk"; then
    echo "Mature text found without component 4." >&2
    return 1
  fi
}

FILES='ED#E2.BCS ED#E2J.DLG'
TOB=0
EET=0
MERGED=0
if comp_logged 3; then EET=1; fi
if comp_logged 2 || [ "$EET" = 1 ]; then
  FILES="$FILES ED#E225.BCS ED#E25J.DLG"
  TOB=1
fi
if grep -qi '^~EET_END/EET_END.TP2~' "$GAME/WeiDU.log"; then MERGED=1; fi

check_installed() {
  for entry in chitin.key data lang; do ln -sf "$GAME/$entry" "$WORK/$entry"; done
  mkdir -p "$WORK/out"
  for file in $FILES; do cp "$GAME/override/$file" "$WORK/out/$file"; done
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
    $(for file in $FILES; do printf 'out/%s ' "$file"; done) --out out) >"$WORK/decompile.log" 2>&1
  if grep -qiE 'parse error|parse warning|fatal' "$WORK/decompile.log"; then
    cat "$WORK/decompile.log" >&2
    return 1
  fi
  python3 "$REPO/tools/tests/mature-gates.py" "$WORK/out" "$TOB" "$EET" "$MERGED"
  KEEP=$(printenv ED_CHECK_KEEP || true)
  if [ -n "$KEEP" ]; then
    mkdir -p "$KEEP"
    cp "$WORK"/out/*.baf "$WORK"/out/*.d "$KEEP"
  fi
}

sha() {
  for file in $FILES; do shasum "$GAME/override/$file"; done
}
if comp_logged 4; then
  check_installed
else
  check_absent
fi

if [ "$(printenv ED_MATURE_CYCLE || true)" = 1 ]; then
  if [ "$EET" = 1 ]; then
    echo "Use a standalone test copy for the component-only checksum cycle." >&2
    exit 2
  fi
  (
    cd "$GAME"
    ./setup-ED_Elara --force-uninstall 4 --no-exit-pause --noautoupdate </dev/null >/dev/null
  )
  if comp_logged 4; then echo "Component 4 uninstall failed." >&2; exit 1; fi
  check_absent
  BASE=$(sha)
  (
    cd "$GAME"
    ./setup-ED_Elara --force-install 4 --language 0 --use-lang en_US --no-exit-pause --noautoupdate </dev/null >/dev/null
  )
  comp_logged 4
  check_installed
  [ "$BASE" != "$(sha)" ]
  (
    cd "$GAME"
    ./setup-ED_Elara --force-uninstall 4 --no-exit-pause --noautoupdate </dev/null >/dev/null
  )
  if comp_logged 4; then echo "Component 4 uninstall failed." >&2; exit 1; fi
  check_absent
  [ "$BASE" = "$(sha)" ]
  echo "Component 4 uninstall restores Elara's original resources."
fi
echo "mature-checks: PASS"
