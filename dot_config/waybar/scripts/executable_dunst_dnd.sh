#!/usr/bin/env bash
# Instant Do-Not-Disturb indicator for Waybar using makoctl (with dunstctl fallback)

if command -v makoctl >/dev/null 2>&1 && makoctl mode >/dev/null 2>&1; then
    if [[ "$1" == "--toggle" ]]; then
        makoctl mode -t do-not-disturb >/dev/null
    fi
    if makoctl mode | grep -qx "do-not-disturb"; then
        echo '{"text": "󰂛", "tooltip": "Do Not Disturb: ON", "class": "paused"}'
    else
        echo '{"text": "󰂚", "tooltip": "Do Not Disturb: OFF", "class": "active"}'
    fi
else
    if [[ "$1" == "--toggle" ]]; then
        dunstctl set-paused toggle
    fi
    if dunstctl is-paused 2>/dev/null | grep -q "true"; then
        echo '{"text": "󰂛", "tooltip": "Do Not Disturb: ON", "class": "paused"}'
    else
        echo '{"text": "󰂚", "tooltip": "Do Not Disturb: OFF", "class": "active"}'
    fi
fi
