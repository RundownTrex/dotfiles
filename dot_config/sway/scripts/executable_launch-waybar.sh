#!/usr/bin/env bash
# Launch Waybar cleanly on Sway startup and reload

pkill -x waybar 2>/dev/null
while pgrep -x waybar >/dev/null; do
    sleep 0.1
done

echo "---" > /tmp/waybar.log
exec waybar >> /tmp/waybar.log 2>&1
