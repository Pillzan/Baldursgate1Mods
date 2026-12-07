#!/bin/sh
# Build a distributable zip in dist/: the mod folder, README, CROSSMOD.md and
# the setup launchers: setup-ED_Elara (macOS WeiDU binary),
# setup-ED_Elara.command (macOS double-click) and setup-ED_Elara.exe (Windows
# WeiDU binary), all copies of the binaries in tools/weidu/.
#
# Linux players use their own WeiDU, renamed to setup-ED_Elara. See README.md.
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
VERSION=$(sed -n 's/^VERSION ~\(.*\)~/\1/p' "$REPO_DIR/ED_Elara/ED_Elara.tp2")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

cp -R "$REPO_DIR/ED_Elara" "$STAGE/ED_Elara"
cp "$REPO_DIR/README.md" "$STAGE/ED_Elara/README.md"
cp "$REPO_DIR/WALKTHROUGH.md" "$STAGE/ED_Elara/WALKTHROUGH.md"
cp "$REPO_DIR/CROSSMOD.md" "$STAGE/ED_Elara/CROSSMOD.md"
cp "$REPO_DIR/tools/weidu/weidu" "$STAGE/setup-ED_Elara"
cp "$REPO_DIR/tools/weidu/weidu.exe" "$STAGE/setup-ED_Elara.exe"
cp "$REPO_DIR/tools/weidu/COPYING" "$STAGE/WeiDU-COPYING"
cat > "$STAGE/setup-ED_Elara.command" <<'EOF'
#!/bin/sh
cd "$(dirname "$0")"
./setup-ED_Elara
EOF
chmod +x "$STAGE/setup-ED_Elara" "$STAGE/setup-ED_Elara.command"

mkdir -p "$REPO_DIR/dist"
OUT="$REPO_DIR/dist/ED_Elara-$VERSION.zip"
rm -f "$OUT"
(cd "$STAGE" && zip -qr -X "$OUT" ED_Elara setup-ED_Elara setup-ED_Elara.command setup-ED_Elara.exe WeiDU-COPYING)
echo "$OUT"
