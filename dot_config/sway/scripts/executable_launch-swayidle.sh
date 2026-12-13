#!/usr/bin/env bash
# Launch a single clean swayidle instance using hyprlock on Sway startup/reload

pkill -x swayidle 2>/dev/null
while pgrep -x swayidle >/dev/null; do
    sleep 0.1
done

exec swayidle -w \
    lock 'pidof swaylock-plugin || swaylock-plugin -f' \
    before-sleep 'pidof swaylock-plugin || swaylock-plugin -f'
