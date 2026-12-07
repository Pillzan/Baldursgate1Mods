#!/bin/sh
# Build a distributable zip in dist/: the mod folder, README and a macOS
# setup-ED_Elara launcher (a copy of the WeiDU binary in tools/weidu/).
#
# Windows/Linux players replace setup-ED_Elara with their platform's WeiDU
# binary, renamed to setup-ED_Elara(.exe). See README.md.
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
VERSION=$(sed -n 's/^VERSION ~\(.*\)~/\1/p' "$REPO_DIR/ED_Elara/ED_Elara.tp2")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

cp -R "$REPO_DIR/ED_Elara" "$STAGE/ED_Elara"
cp "$REPO_DIR/README.md" "$STAGE/ED_Elara/README.md"
cp "$REPO_DIR/WALKTHROUGH.md" "$STAGE/ED_Elara/WALKTHROUGH.md"
cp "$REPO_DIR/tools/weidu/weidu" "$STAGE/setup-ED_Elara"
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
(cd "$STAGE" && zip -qr -X "$OUT" ED_Elara setup-ED_Elara setup-ED_Elara.command WeiDU-COPYING)
echo "$OUT"
