#!/bin/bash

# SenseVoice.cpp Multi-Platform Build Script
# Builds binaries for macOS (Apple Silicon), Windows (x86_64), and Linux (x86_64)

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Project root directory
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="${PROJECT_ROOT}/dist"

# Build configuration
BUILD_TYPE="Release"
JOBS=$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4)

# Function to print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to print usage
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Build SenseVoice.cpp binaries for multiple platforms.

OPTIONS:
    -p, --platform PLATFORM    Build for specific platform: macos, windows, linux, all (default: all)
    -j, --jobs N              Number of parallel jobs (default: auto-detect)
    -c, --clean               Clean build directories before building
    -h, --help                Show this help message

PLATFORMS:
    macos                     Build for macOS Apple Silicon (arm64)
    windows                   Build for Windows x86_64 (cross-compile)
    linux                     Build for Linux x86_64 (native or cross-compile)
    all                       Build for all platforms

EXAMPLES:
    $0                        # Build all platforms
    $0 -p macos              # Build only macOS
    $0 -p windows -c         # Clean and build Windows
    $0 -j 8                  # Build with 8 parallel jobs

EOF
}

# Parse command line arguments
PLATFORM="all"
CLEAN=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--platform)
            PLATFORM="$2"
            shift 2
            ;;
        -j|--jobs)
            JOBS="$2"
            shift 2
            ;;
        -c|--clean)
            CLEAN=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
done

# Validate platform
if [[ ! "$PLATFORM" =~ ^(macos|windows|linux|all)$ ]]; then
    print_error "Invalid platform: $PLATFORM"
    usage
    exit 1
fi

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to clean build directory
clean_build_dir() {
    local build_dir=$1
    if [ -d "$build_dir" ]; then
        print_info "Cleaning $build_dir..."
        rm -rf "$build_dir"
    fi
}

# Function to create dist directory structure
setup_dist_dir() {
    print_info "Setting up dist directory structure..."
    mkdir -p "${DIST_DIR}/apple-silicon"
    mkdir -p "${DIST_DIR}/windows"
    mkdir -p "${DIST_DIR}/linux"
}

# Function to build for macOS Apple Silicon
build_macos() {
    print_info "Building for macOS Apple Silicon..."

    local BUILD_DIR="${PROJECT_ROOT}/build-apple-silicon"

    if [ "$CLEAN" = true ]; then
        clean_build_dir "$BUILD_DIR"
    fi

    mkdir -p "$BUILD_DIR"
    cd "$BUILD_DIR"

    print_info "Running CMake configuration..."
    cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
          -DGGML_METAL=ON \
          -DBUILD_SHARED_LIBS=OFF \
          ..

    print_info "Building with $JOBS parallel jobs..."
    make -j${JOBS}

    # Copy binaries to dist
    print_info "Copying binaries to dist/apple-silicon/..."
    cp bin/sense-voice-main "${DIST_DIR}/apple-silicon/sense-voice-main-aarch64-apple-darwin"

    # Copy Metal shader if exists
    if [ -f "bin/ggml-metal.metal" ]; then
        cp bin/ggml-metal.metal "${DIST_DIR}/apple-silicon/"
    fi

    # Make executable
    chmod +x "${DIST_DIR}/apple-silicon/sense-voice-main-aarch64-apple-darwin"

    print_success "macOS build completed!"
    print_info "Binary: ${DIST_DIR}/apple-silicon/sense-voice-main-aarch64-apple-darwin"
}

# Function to build for Windows (cross-compile)
build_windows() {
    print_info "Building for Windows x86_64 (cross-compile)..."

    # Check for MinGW
    if ! command_exists x86_64-w64-mingw32-gcc; then
        print_error "MinGW-w64 not found. Install it with: brew install mingw-w64"
        return 1
    fi

    local BUILD_DIR="${PROJECT_ROOT}/build-windows"

    if [ "$CLEAN" = true ]; then
        clean_build_dir "$BUILD_DIR"
    fi

    mkdir -p "$BUILD_DIR"
    cd "$BUILD_DIR"

    print_info "Running CMake configuration for Windows..."
    cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
          -DCMAKE_C_COMPILER=x86_64-w64-mingw32-gcc \
          -DCMAKE_CXX_COMPILER=x86_64-w64-mingw32-g++ \
          -DCMAKE_SYSTEM_NAME=Windows \
          -DBUILD_SHARED_LIBS=OFF \
          -DGGML_NATIVE=OFF \
          -DGGML_OPENBLAS=OFF \
          -DGGML_METAL=OFF \
          -DSENSE_VOICE_BUILD_EXAMPLES=OFF \
          ..

    print_info "Building with $JOBS parallel jobs..."
    make sense-voice-main -j${JOBS}

    # Copy binary to dist
    print_info "Copying binary to dist/windows/..."
    cp bin/sense-voice-main.exe "${DIST_DIR}/windows/sense-voice-main-x86_64-pc-windows.exe"

    print_success "Windows build completed!"
    print_info "Binary: ${DIST_DIR}/windows/sense-voice-main-x86_64-pc-windows.exe"
}

# Function to build for Linux
build_linux() {
    print_info "Building for Linux x86_64..."

    local BUILD_DIR="${PROJECT_ROOT}/build-linux"

    # Check if we're on Linux
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        print_info "Native Linux build..."

        if [ "$CLEAN" = true ]; then
            clean_build_dir "$BUILD_DIR"
        fi

        mkdir -p "$BUILD_DIR"
        cd "$BUILD_DIR"

        print_info "Running CMake configuration..."
        cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
              -DBUILD_SHARED_LIBS=OFF \
              ..

        print_info "Building with $JOBS parallel jobs..."
        make -j${JOBS}

        # Copy binary to dist
        print_info "Copying binary to dist/linux/..."
        cp bin/sense-voice-main "${DIST_DIR}/linux/sense-voice-main-x86_64-unknown-linux-gnu"
        chmod +x "${DIST_DIR}/linux/sense-voice-main-x86_64-unknown-linux-gnu"

        print_success "Linux build completed!"
        print_info "Binary: ${DIST_DIR}/linux/sense-voice-main-x86_64-unknown-linux-gnu"
    else
        print_warning "Linux cross-compilation from macOS is not supported in this script."
        print_info "Please build on a Linux machine or use Docker."
        print_info "Example Docker command:"
        echo "  docker run --rm -v \$(pwd):/workspace -w /workspace ubuntu:22.04 bash -c \\"
        echo "    'apt update && apt install -y build-essential cmake git && \\"
        echo "     mkdir -p build-linux && cd build-linux && \\"
        echo "     cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF .. && \\"
        echo "     make -j\$(nproc)'"
        return 1
    fi
}

# Main build process
main() {
    print_info "SenseVoice.cpp Multi-Platform Build Script"
    print_info "==========================================="
    print_info "Platform: $PLATFORM"
    print_info "Jobs: $JOBS"
    print_info "Clean: $CLEAN"
    echo ""

    # Check if we're in the project root
    if [ ! -f "${PROJECT_ROOT}/CMakeLists.txt" ]; then
        print_error "CMakeLists.txt not found. Please run this script from the project root."
        exit 1
    fi

    # Initialize submodules if needed
    if [ ! -f "${PROJECT_ROOT}/sense-voice/csrc/third-party/ggml/CMakeLists.txt" ]; then
        print_info "Initializing git submodules..."
        git submodule sync
        git submodule update --init --recursive
    fi

    # Setup dist directory
    setup_dist_dir

    # Build based on platform selection
    case $PLATFORM in
        macos)
            build_macos
            ;;
        windows)
            build_windows
            ;;
        linux)
            build_linux
            ;;
        all)
            build_macos
            echo ""
            build_windows
            echo ""
            if [[ "$OSTYPE" == "linux-gnu"* ]]; then
                build_linux
            else
                print_warning "Skipping Linux build (not on Linux platform)"
            fi
            ;;
    esac

    echo ""
    print_success "Build process completed!"
    echo ""
    print_info "Built binaries are in: ${DIST_DIR}"
    ls -lh "${DIST_DIR}"/*/* 2>/dev/null || true
}

# Run main function
main
