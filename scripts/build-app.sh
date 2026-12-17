#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

swift build -c release -Xswiftc -Osize -Xlinker -dead_strip

APP_DIR="$ROOT_DIR/Archive.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cp "$ROOT_DIR/.build/release/Archive" "$APP_DIR/Contents/MacOS/Archive"
cp "$ROOT_DIR/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"

strip -rSTx "$APP_DIR/Contents/MacOS/Archive"
xcrun actool "$ROOT_DIR/Resources/Archive.icon" \
    --compile "$APP_DIR/Contents/Resources" \
    --app-icon Archive \
    --output-partial-info-plist /dev/null \
    --platform macosx \
    --minimum-deployment-target 14.0 >/dev/null

codesign --force --sign - "$APP_DIR"

echo "Built $APP_DIR ($(du -sh "$APP_DIR" | cut -f1))"
