#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
app="build/GPT Welcome Mini.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" build/Mini.iconset
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
xcrun swiftc -O -target "$(uname -m)-apple-macos14.0" -module-cache-path "$CLANG_MODULE_CACHE_PATH" Sources/*.swift -o "$app/Contents/MacOS/GPTWelcomeMini"
xcrun swift -module-cache-path "$CLANG_MODULE_CACHE_PATH" Scripts/icon.swift
iconutil -c icns build/Mini.iconset -o "$app/Contents/Resources/Mini.icns"
cp Scripts/Info.plist "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo '构建成功 / Built build/GPT Welcome Mini.app'
