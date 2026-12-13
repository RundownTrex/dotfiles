#!/usr/bin/env bash
# Native Wayland region screenshot (replaces flameshot gui on Sway)

DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/screenshot_$(date +%Y%m%d_%H%M%S).png"

REGION=$(slurp) || exit 0
grim -g "$REGION" "$FILE" && wl-copy < "$FILE" && \
    notify-send -i "$FILE" "Screenshot captured" "Saved to $FILE and copied to clipboard"
