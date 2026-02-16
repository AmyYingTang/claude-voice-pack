#!/bin/bash
# 🎀 Claude Code Voice Pack - Play Script
# Triggered by Claude Code hooks to play audio feedback

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config.json"
EVENT="$1"  # complete, notification, tool_use, error

# --- Check if enabled ---
if [ ! -f "$CONFIG_FILE" ]; then
  exit 0
fi

ENABLED=$(jq -r '.enabled // false' "$CONFIG_FILE" 2>/dev/null)
if [ "$ENABLED" != "true" ]; then
  exit 0
fi

# --- Get active pack ---
PACK=$(jq -r '.active_pack // ""' "$CONFIG_FILE" 2>/dev/null)
if [ -z "$PACK" ]; then
  exit 0
fi

SOUNDS_DIR="$SCRIPT_DIR/packs/$PACK/$EVENT"

if [ ! -d "$SOUNDS_DIR" ]; then
  exit 0
fi

# --- Collect audio files ---
FILES=()
while IFS= read -r -d '' f; do
  FILES+=("$f")
done < <(find "$SOUNDS_DIR" -type f \( -name "*.mp3" -o -name "*.wav" -o -name "*.aiff" -o -name "*.m4a" \) -print0 2>/dev/null)

if [ ${#FILES[@]} -eq 0 ]; then
  exit 0
fi

# --- Avoid repeating the same sound consecutively ---
LAST_PLAYED_FILE="$SCRIPT_DIR/.last_played_${PACK}_${EVENT}"
LAST_PLAYED=""
if [ -f "$LAST_PLAYED_FILE" ]; then
  LAST_PLAYED=$(cat "$LAST_PLAYED_FILE" 2>/dev/null || true)
fi

CANDIDATES=("${FILES[@]}")
if [ ${#FILES[@]} -gt 1 ] && [ -n "$LAST_PLAYED" ]; then
  CANDIDATES=()
  for f in "${FILES[@]}"; do
    if [ "$f" != "$LAST_PLAYED" ]; then
      CANDIDATES+=("$f")
    fi
  done
  # Fallback if filtering removed everything
  if [ ${#CANDIDATES[@]} -eq 0 ]; then
    CANDIDATES=("${FILES[@]}")
  fi
fi

# --- Random select ---
RANDOM_INDEX=$((RANDOM % ${#CANDIDATES[@]}))
SELECTED="${CANDIDATES[$RANDOM_INDEX]}"

# --- Remember this selection ---
echo "$SELECTED" > "$LAST_PLAYED_FILE"

# --- Play audio (platform-aware, non-blocking) ---
if command -v afplay &>/dev/null; then
  # macOS
  afplay "$SELECTED" &
elif command -v paplay &>/dev/null; then
  # Linux (PulseAudio)
  paplay "$SELECTED" &
elif command -v aplay &>/dev/null; then
  # Linux (ALSA)
  aplay "$SELECTED" &
elif command -v mpv &>/dev/null; then
  mpv --no-video --really-quiet "$SELECTED" &
elif command -v ffplay &>/dev/null; then
  ffplay -nodisp -autoexit -loglevel quiet "$SELECTED" &
fi

exit 0
