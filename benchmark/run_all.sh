#!/bin/bash

# Comprehensive Benchmark Runner
# Runs SenseVoice and Whisper on all test files

set -e

THREADS=4
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
RESULTS_DIR="benchmark/results_${TIMESTAMP}"
mkdir -p "$RESULTS_DIR"

echo "=== STT Comprehensive Benchmark ===" 
echo "Timestamp: $TIMESTAMP"
echo "Results directory: $RESULTS_DIR"
echo ""

# Test files array
declare -A TEST_FILES=(
    ["cn_1min.wav"]="zh"
    ["cn_3min.wav"]="zh"
    ["en_1min.wav"]="en"
    ["en_3min.wav"]="en"
)

# Function to run SenseVoice benchmark
run_sensevoice() {
    local audio_file=$1
    local lang=$2
    local output_file="${RESULTS_DIR}/sensevoice_$(basename $audio_file .wav).log"
    
    echo "=== Running SenseVoice on $audio_file ===" | tee -a "$output_file"
    
    # Run with time measurement
    { time dist/apple-silicon/sense-voice-main-aarch64-apple-darwin \
        -m models/sense-voice-small-q4_k.gguf \
        -f "test_assets/$audio_file" \
        -t $THREADS \
        -l $lang \
        -itn -prefix -ng \
        2>&1; } | tee -a "$output_file"
    
    echo "" >> "$output_file"
}

# Function to run Whisper benchmark
run_whisper() {
    local audio_file=$1
    local lang=$2
    local output_file="${RESULTS_DIR}/whisper_$(basename $audio_file .wav).log"
    
    echo "=== Running Whisper on $audio_file ===" | tee -a "$output_file"
    
    # Run with time measurement
    { time /opt/homebrew/Cellar/whisper-cpp/1.8.3/bin/whisper-cli \
        -m models/ggml-base.bin \
        -f "test_assets/$audio_file" \
        -t $THREADS \
        -l $lang \
        -otxt \
        2>&1; } | tee -a "$output_file"
    
    echo "" >> "$output_file"
}

# Run all benchmarks
for audio_file in "${!TEST_FILES[@]}"; do
    lang="${TEST_FILES[$audio_file]}"
    echo ""
    echo "=================================================="
    echo "Benchmarking: $audio_file (Language: $lang)"
    echo "=================================================="
    
    run_sensevoice "$audio_file" "$lang"
    run_whisper "$audio_file" "$lang"
done

echo ""
echo "=== Benchmark Complete ==="
echo "Results saved to: $RESULTS_DIR"
ls -la "$RESULTS_DIR"

# Create summary file
SUMMARY_FILE="${RESULTS_DIR}/summary.txt"
echo "=== Benchmark Summary ===" > "$SUMMARY_FILE"
echo "Timestamp: $TIMESTAMP" >> "$SUMMARY_FILE"
echo "Threads: $THREADS" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
for f in "$RESULTS_DIR"/*.log; do
    echo "--- $f ---" >> "$SUMMARY_FILE"
    grep -E "(rtf is|total time|decoder audio use)" "$f" >> "$SUMMARY_FILE" 2>/dev/null || true
    echo "" >> "$SUMMARY_FILE"
done

echo ""
echo "Summary saved to: $SUMMARY_FILE"
