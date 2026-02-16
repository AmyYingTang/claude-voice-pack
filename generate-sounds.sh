#!/bin/bash
# 🎀 Generate voice audio files using macOS `say` command
# Run this once to populate the default sound pack
#
# Usage: ./generate-sounds.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PACKS_DIR="$SCRIPT_DIR/packs"

if ! command -v say &>/dev/null; then
  echo "❌ This script requires macOS 'say' command."
  echo "   You can also manually place .mp3/.wav files into the pack directories."
  exit 1
fi

echo "🎀 Generating default sound pack..."
DIR="$PACKS_DIR/default"
mkdir -p "$DIR"/{complete,notification,error}

# Voice: Samantha (warm, clear female voice)
# Calm, minimal style - short and unobtrusive

# Complete
say -v Samantha -r 145 -o "$DIR/complete/01.aiff" "Task complete."
say -v Samantha -r 140 -o "$DIR/complete/02.aiff" "All finished. Take your time."
say -v Samantha -r 145 -o "$DIR/complete/03.aiff" "Done. Ready when you are."

# Notification
say -v Samantha -r 150 -o "$DIR/notification/01.aiff" "Waiting for you."
say -v Samantha -r 145 -o "$DIR/notification/02.aiff" "Your input is needed."
say -v Samantha -r 150 -o "$DIR/notification/03.aiff" "Paused. Need your guidance."

# Error
say -v Samantha -r 140 -o "$DIR/error/01.aiff" "Something needs attention."
say -v Samantha -r 140 -o "$DIR/error/02.aiff" "An issue came up."
say -v Samantha -r 140 -o "$DIR/error/03.aiff" "That didn't work."

echo ""
echo "✅ Default pack generated!"
echo ""
echo "💡 The default pack uses macOS built-in TTS, which sounds okay but not great."
echo "   For better voices, try replacing the files with audio from:"
echo "   • ElevenLabs (https://elevenlabs.io)"
echo "   • OpenAI TTS (nova / shimmer voices)"
echo "   • Edge TTS (free, great Chinese voices too)"
echo ""
echo "   Just drop .mp3/.wav/.aiff files into packs/default/{complete,notification,error}/"
