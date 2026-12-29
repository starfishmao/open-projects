#!/bin/bash
set -euo pipefail
label=io.github.starfishmao.gptwelcomemini
app="$HOME/Applications/GPT Welcome Mini.app"
agent="$HOME/Library/LaunchAgents/$label.plist"
domain="gui/$(id -u)"
[[ ! -L "$app" && ! -L "$agent" ]] || exit 1
if [[ -e "$app" ]]; then [[ "$(plutil -extract CFBundleIdentifier raw -o - "$app/Contents/Info.plist")" == "$label" ]]; fi
if [[ -e "$agent" ]]; then [[ "$(plutil -extract Label raw -o - "$agent")" == "$label" ]]; fi
read -r -p '移除 GPT Welcome Mini 和登录项？ / Remove GPT Welcome Mini and its login item? [y/N] ' answer
[[ "$answer" == [yY] ]] || exit 0
if launchctl print "$domain/$label" >/dev/null 2>&1; then launchctl bootout "$domain/$label"; fi
bin="$(mktemp -d "$HOME/.Trash/GPTWelcomeMini.XXXXXXXX")"
if [[ -e "$agent" ]]; then mv "$agent" "$bin/"; fi
if [[ -e "$app" ]]; then mv "$app" "$bin/"; fi
echo '已移至废纸篓，保留偏好设置。 / Moved to Trash. Preferences retained.'
