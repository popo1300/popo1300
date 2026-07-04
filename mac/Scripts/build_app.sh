#!/usr/bin/env bash
set -euo pipefail

# Builds PushToTalk.app from the Swift package. Run this on macOS with
# Xcode command line tools installed (`xcode-select --install`).
#
# A plain `swift build` produces a bare executable with no Info.plist,
# which is not enough for TCC (mic/speech/accessibility) permission
# prompts to work correctly. This script assembles a real .app bundle
# and ad-hoc code-signs it so it can be granted permissions and
# double-clicked like a normal app.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="PushToTalk"
APP_BUNDLE="$ROOT_DIR/build/$APP_NAME.app"

echo "==> swift build (release)"
swift build -c release --package-path "$ROOT_DIR"

BINARY_PATH="$ROOT_DIR/.build/release/$APP_NAME"

echo "==> assembling app bundle at $APP_BUNDLE"
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BINARY_PATH" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
cp "$ROOT_DIR/Resources/Info.plist" "$APP_BUNDLE/Contents/Info.plist"

echo "==> ad-hoc code signing"
codesign --force --deep --sign - \
    --entitlements "$ROOT_DIR/Resources/$APP_NAME.entitlements" \
    "$APP_BUNDLE"

echo "==> done: $APP_BUNDLE"
echo "初回起動後、システム設定 > プライバシーとセキュリティ で"
echo "マイク / 音声認識 / アクセシビリティ / 入力監視 の許可が必要です。"
