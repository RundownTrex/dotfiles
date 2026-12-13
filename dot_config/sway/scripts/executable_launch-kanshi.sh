#!/usr/bin/env bash
# Launch a single clean kanshi instance on Sway startup and reload

pkill -x kanshi 2>/dev/null
while pgrep -x kanshi >/dev/null; do
    sleep 0.1
done

exec kanshi
