#!/bin/bash

# STT Benchmark Script
# Usage: ./run_benchmark.sh <audio_file> [language]
# Example: ./run_benchmark.sh test_podcast.wav zh

set -e

AUDIO_FILE="${1:-test_podcast.wav}"
LANGUAGE="${2:-auto}"
THREADS=4

# Generate timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Create output directories
mkdir -p output/sensevoice output/whisper

echo "=== STT Benchmark ==="
echo "Audio: $AUDIO_FILE"
echo "Language: $LANGUAGE"
echo "Timestamp: $TIMESTAMP"
echo "Threads: $THREADS"
echo ""

# Run SenseVoice
echo "=== Running SenseVoice ==="
SENSEVOICE_OUTPUT="output/sensevoice/sensevoice_${TIMESTAMP}_${AUDIO_FILE}.txt"
time dist/apple-silicon/sense-voice-main-aarch64-apple-darwin \
    -m models/sense-voice-small-q4_k.gguf \
    -f "$AUDIO_FILE" \
    -t $THREADS \
    -l $LANGUAGE \
    -itn -prefix -ng \
    2>&1 | tee "$SENSEVOICE_OUTPUT"

echo ""
echo "SenseVoice output saved to: $SENSEVOICE_OUTPUT"
echo ""

# Run Whisper
echo "=== Running Whisper-base ==="
WHISPER_OUTPUT="output/whisper/whisper_${TIMESTAMP}.txt"
time /opt/homebrew/Cellar/whisper-cpp/1.8.3/bin/whisper-cli \
    -m models/ggml-base.bin \
    -f "$AUDIO_FILE" \
    -t $THREADS \
    -l ${LANGUAGE:-zh} \
    -otxt \
    2>&1 | tee "$WHISPER_OUTPUT"

echo ""
echo "Whisper output saved to: $WHISPER_OUTPUT"
echo ""

# Summary
echo "=== Benchmark Complete ==="
echo "Outputs:"
echo "  - SenseVoice: $SENSEVOICE_OUTPUT"
echo "  - Whisper: $WHISPER_OUTPUT"
echo ""
ls -la output/sensevoice/*.txt output/whisper/*.txt 2>/dev/null | tail -2