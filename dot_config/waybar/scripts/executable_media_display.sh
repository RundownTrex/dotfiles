#!/usr/bin/env bash
# Multi-player scrolling media display for Waybar (display-width aware for CJK/ASCII)

MAX_WIDTH=24
SCROLL_SPEED=2
TEMP_FILE="/tmp/waybar_music_index"
PLAYER_FILE="/tmp/waybar_music_active_player"

SPOTIFY_PLAYERS="spotify spotify_player"
BROWSER_PLAYERS="chromium chrome firefox brave edge opera vivaldi"
MPV_PLAYERS="mpv"

get_active_player() {
    local best_player=""
    local all_players
    all_players=$(playerctl -l 2>/dev/null) || return 1

    while IFS= read -r player; do
        [[ -z "$player" ]] && continue
        local status base_player is_music_player=false
        status=$(playerctl -p "$player" status 2>/dev/null)
        base_player="${player%%.*}"

        for p in $SPOTIFY_PLAYERS $BROWSER_PLAYERS $MPV_PLAYERS; do
            if [[ "$base_player" == "$p" ]]; then
                is_music_player=true
                break
            fi
        done

        $is_music_player || continue

        if [[ "$status" == "Playing" ]]; then
            echo "$player"
            return 0
        elif [[ "$status" == "Paused" && -z "$best_player" ]]; then
            best_player="$player"
        fi
    done <<< "$all_players"

    if [[ -n "$best_player" ]]; then
        echo "$best_player"
        return 0
    fi
    return 1
}

active_player=$(get_active_player)

if [[ -z "$active_player" ]]; then
    rm -f "$TEMP_FILE" "$PLAYER_FILE"
    echo '{"text": "", "class": "inactive"}'
    exit 0
fi

echo "$active_player" > "$PLAYER_FILE"

base_player="${active_player%%.*}"
is_mpv=false
for mp in $MPV_PLAYERS; do
    [[ "$base_player" == "$mp" ]] && is_mpv=true && break
done

title=$(playerctl -p "$active_player" metadata --format "{{ title }}" 2>/dev/null)
if $is_mpv; then
    artist=""
else
    artist=$(playerctl -p "$active_player" metadata --format "{{ artist }}" 2>/dev/null)
fi

if [[ -z "$title" && -z "$artist" ]]; then
    rm -f "$TEMP_FILE" "$PLAYER_FILE"
    echo '{"text": "", "class": "inactive"}'
    exit 0
fi

status=$(playerctl -p "$active_player" status 2>/dev/null)
case "$status" in
    "Playing") status_icon="" ;;
    "Paused")  status_icon="" ;;
    *)         status_icon="" ;;
esac

python3 - "$title" "$artist" "$active_player" "$status_icon" "$MAX_WIDTH" "$SCROLL_SPEED" "$TEMP_FILE" "$PLAYER_FILE" <<'PY'
import html
import json
import os
import re
import sys
import unicodedata

raw_title, raw_artist, active_player, status_icon, max_w_str, step_str, temp_file, player_file = sys.argv[1:9]
max_w = int(max_w_str)
step = int(step_str)

def normalize_line(text: str) -> str:
    # Collapse line breaks, tabs, and control chars so Waybar/Pango keeps a single line.
    cleaned = "".join(
        " " if ch in "\r\n\t\v\f\x85\u2028\u2029" or unicodedata.category(ch) == "Cc" else ch
        for ch in text
    )
    return re.sub(r"\s+", " ", cleaned).strip()

clean_title = normalize_line(raw_title)
clean_artist = normalize_line(raw_artist)

if clean_title and clean_artist:
    song = f"{clean_title} - {clean_artist}"
else:
    song = clean_title or clean_artist

if not song:
    for path in (temp_file, player_file):
        try:
            os.remove(path)
        except OSError:
            pass
    print(json.dumps({"text": "", "class": "inactive"}))
    sys.exit(0)

def char_width(ch: str) -> int:
    return 2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1

total_w = sum(char_width(c) for c in song)

if total_w > max_w:
    try:
        with open(temp_file, "r", encoding="utf-8") as f:
            idx = int(f.read().strip() or "0")
    except (OSError, ValueError):
        idx = 0

    sep = "   •   "
    loop_str = song + sep
    idx %= len(loop_str)
    padded = loop_str + song

    out_chars = []
    cur_w = 0
    for ch in padded[idx:]:
        cw = char_width(ch)
        if cur_w + cw > max_w:
            break
        out_chars.append(ch)
        cur_w += cw

    display_text = "".join(out_chars)
    if cur_w < max_w:
        display_text += " " * (max_w - cur_w)

    next_idx = (idx + step) % len(loop_str)
    with open(temp_file, "w", encoding="utf-8") as f:
        f.write(str(next_idx))
else:
    display_text = song
    try:
        os.remove(temp_file)
    except OSError:
        pass

text_html = f"<span color='#BF5A45'>{status_icon}</span> {html.escape(display_text)}"
tooltip_html = html.escape(f"{song} ({active_player})")
print(json.dumps({"text": text_html, "tooltip": tooltip_html, "class": "playing"}))
PY
