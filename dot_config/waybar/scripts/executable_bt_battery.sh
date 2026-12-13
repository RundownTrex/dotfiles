#!/usr/bin/env bash
# Bluetooth device battery indicator for Waybar (uses Polybar bt-battery-monitor.sh logic)

out=$("$HOME/.config/polybar/scripts/bt-battery-monitor.sh" 2>/dev/null)
if [[ -z "$out" ]]; then
    echo '{"text": "", "class": "empty"}'
else
    # out is like "| 80%"
    pct=$(echo "$out" | tr -d '| ')
    echo "{\"text\": \"<span color='#BF5A45'></span> ${pct}\", \"tooltip\": \"Bluetooth battery: ${pct}\", \"class\": \"connected\"}"
fi
