#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

swift build -c release

APP_DIR="$ROOT_DIR/Archive.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources" "$APP_DIR/Contents/Helpers"

cp "$ROOT_DIR/.build/release/Archive" "$APP_DIR/Contents/MacOS/Archive"
cp "$ROOT_DIR/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"

strip -rSTx "$APP_DIR/Contents/MacOS/Archive"

for tool in unar lsar 7zz; do
  for dir in /opt/homebrew/bin /usr/local/bin; do
    if [[ -x "$dir/$tool" ]]; then
      cp -L "$dir/$tool" "$APP_DIR/Contents/Helpers/$tool"
      chmod 755 "$APP_DIR/Contents/Helpers/$tool"
      strip -rSTx "$APP_DIR/Contents/Helpers/$tool" 2>/dev/null || true
      codesign --force --sign - "$APP_DIR/Contents/Helpers/$tool"
      break
    fi
  done
done

codesign --force --sign - "$APP_DIR"

echo "Built $APP_DIR ($(du -sh "$APP_DIR" | cut -f1))"
