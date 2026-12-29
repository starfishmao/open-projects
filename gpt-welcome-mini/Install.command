#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
label=io.github.starfishmao.gptwelcomemini
dest="$HOME/Applications/GPT Welcome Mini.app"
agent="$HOME/Library/LaunchAgents/$label.plist"
if [[ -e "$dest" || -L "$dest" || -e "$agent" || -L "$agent" ]]; then
  echo '已存在同名应用或启动项。请先卸载旧版。 / Existing app or job found. Uninstall the previous version first.'; exit 1
fi
if [[ -f "$HOME/Library/LaunchAgents/local.chatgpt.bloom.plist" ]]; then
  echo '检测到旧版 Bloom，请先移除以免重复播放。 / Remove the older Bloom helper first.'; exit 1
fi
src='GPT Welcome Mini.app'
if [[ ! -d "$src" ]]; then bash Scripts/build.sh; src="build/$src"; fi
codesign --verify --strict "$src"
[[ "$(plutil -extract CFBundleIdentifier raw -o - "$src/Contents/Info.plist")" == "$label" ]]
mkdir -p "$HOME/Applications" "$HOME/Library/LaunchAgents"
ditto "$src" "$dest"
plutil -create xml1 "$agent"
plutil -insert Label -string "$label" "$agent"
plutil -insert ProgramArguments -xml '<array/>' "$agent"
plutil -insert ProgramArguments.0 -string "$dest/Contents/MacOS/GPTWelcomeMini" "$agent"
plutil -insert ProgramArguments.1 -string --watch "$agent"
plutil -insert RunAtLoad -bool YES "$agent"
plutil -insert LimitLoadToSessionType -string Aqua "$agent"
launchctl bootstrap "gui/$(id -u)" "$agent"
echo '安装完成。下次启动 ChatGPT 时生效。 / Installed. Takes effect on the next ChatGPT launch.'
