#!/bin/bash

# SenseVoice.cpp - Advanced Multi-Platform Build Script with Docker Support
# Supports: macOS (Apple Silicon), Windows (x86_64), Linux (x86_64)

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="${PROJECT_ROOT}/dist"
BUILD_TYPE="Release"
JOBS=$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4)
USE_DOCKER=false
STRIP_BINARIES=true
CREATE_ARCHIVE=false

# Print functions
print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[✓]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[⚠]${NC} $1"; }
print_error() { echo -e "${RED}[✗]${NC} $1"; }
print_step() { echo -e "${CYAN}[→]${NC} $1"; }

# Usage
usage() {
    cat << EOF
${GREEN}SenseVoice.cpp Multi-Platform Build Script${NC}

${CYAN}USAGE:${NC}
    $0 [OPTIONS]

${CYAN}OPTIONS:${NC}
    -p, --platform PLATFORM    Build for specific platform (default: all)
                              Options: macos, windows, linux, all
    -j, --jobs N              Number of parallel jobs (default: auto)
    -c, --clean               Clean build directories before building
    -d, --docker              Use Docker for Linux build
    -s, --no-strip            Don't strip debug symbols from binaries
    -a, --archive             Create tar.gz archives of binaries
    -t, --type TYPE           Build type: Release, Debug (default: Release)
    -h, --help                Show this help message

${CYAN}EXAMPLES:${NC}
    $0                                    # Build all platforms
    $0 -p macos                          # Build only macOS
    $0 -p linux -d                       # Build Linux using Docker
    $0 -c -a                             # Clean build all, create archives
    $0 -p windows -j 8 --no-strip       # Windows with 8 jobs, keep symbols

${CYAN}PLATFORMS:${NC}
    ${GREEN}macos${NC}     - macOS Apple Silicon (arm64) with Metal GPU support
    ${GREEN}windows${NC}   - Windows x86_64 (cross-compile with MinGW)
    ${GREEN}linux${NC}     - Linux x86_64 (native or Docker)
    ${GREEN}all${NC}       - Build for all supported platforms

${CYAN}REQUIREMENTS:${NC}
    macOS:   Xcode Command Line Tools
    Windows: MinGW-w64 (brew install mingw-w64)
    Linux:   Docker (for cross-platform) or native Linux

EOF
}

# Parse arguments
PLATFORM="all"
CLEAN=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--platform) PLATFORM="$2"; shift 2 ;;
        -j|--jobs) JOBS="$2"; shift 2 ;;
        -c|--clean) CLEAN=true; shift ;;
        -d|--docker) USE_DOCKER=true; shift ;;
        -s|--no-strip) STRIP_BINARIES=false; shift ;;
        -a|--archive) CREATE_ARCHIVE=true; shift ;;
        -t|--type) BUILD_TYPE="$2"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) print_error "Unknown option: $1"; usage; exit 1 ;;
    esac
done

# Validate
if [[ ! "$PLATFORM" =~ ^(macos|windows|linux|all)$ ]]; then
    print_error "Invalid platform: $PLATFORM"
    exit 1
fi

if [[ ! "$BUILD_TYPE" =~ ^(Release|Debug)$ ]]; then
    print_error "Invalid build type: $BUILD_TYPE"
    exit 1
fi

# Utility functions
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

clean_build_dir() {
    local dir=$1
    if [ -d "$dir" ]; then
        print_step "Cleaning $dir..."
        rm -rf "$dir"
    fi
}

setup_dist_dir() {
    print_step "Setting up dist directory..."
    mkdir -p "${DIST_DIR}"/{apple-silicon,windows,linux}
}

strip_binary() {
    local binary=$1
    if [ "$STRIP_BINARIES" = true ] && [ -f "$binary" ]; then
        print_step "Stripping debug symbols from $(basename $binary)..."
        strip "$binary" 2>/dev/null || true
    fi
}

create_archive_file() {
    local platform=$1
    local dir="${DIST_DIR}/${platform}"

    if [ "$CREATE_ARCHIVE" = true ] && [ -d "$dir" ]; then
        print_step "Creating archive for $platform..."
        cd "${DIST_DIR}"
        tar -czf "sensevoice-${platform}-${BUILD_TYPE}.tar.gz" "${platform}"
        print_success "Archive created: sensevoice-${platform}-${BUILD_TYPE}.tar.gz"
    fi
}

get_binary_size() {
    local binary=$1
    if [ -f "$binary" ]; then
        local size=$(du -h "$binary" | cut -f1)
        echo "$size"
    else
        echo "N/A"
    fi
}

# Build functions
build_macos() {
    print_info "Building for macOS Apple Silicon (arm64)..."

    local BUILD_DIR="${PROJECT_ROOT}/build-apple-silicon"

    [ "$CLEAN" = true ] && clean_build_dir "$BUILD_DIR"

    mkdir -p "$BUILD_DIR"
    cd "$BUILD_DIR"

    print_step "Configuring CMake..."
    cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
          -DGGML_METAL=ON \
          -DGGML_METAL_EMBED_LIBRARY=ON \
          -DBUILD_SHARED_LIBS=OFF \
          -DCMAKE_OSX_ARCHITECTURES=arm64 \
          .. > /dev/null

    print_step "Building ($JOBS jobs)..."
    make -j${JOBS} > /dev/null

    # Copy binaries
    local DEST="${DIST_DIR}/apple-silicon"
    cp bin/sense-voice-main "${DEST}/sense-voice-main-aarch64-apple-darwin"

    # Copy Metal shader
    if [ -f "bin/ggml-metal.metal" ]; then
        cp bin/ggml-metal.metal "${DEST}/"
    fi

    chmod +x "${DEST}/sense-voice-main-aarch64-apple-darwin"
    strip_binary "${DEST}/sense-voice-main-aarch64-apple-darwin"

    local size=$(get_binary_size "${DEST}/sense-voice-main-aarch64-apple-darwin")
    print_success "macOS build completed! (Size: $size)"

    create_archive_file "apple-silicon"
}

build_windows() {
    print_info "Building for Windows x86_64 (cross-compile)..."

    if ! command_exists x86_64-w64-mingw32-gcc; then
        print_error "MinGW-w64 not found!"
        print_info "Install with: brew install mingw-w64"
        return 1
    fi

    local BUILD_DIR="${PROJECT_ROOT}/build-windows"

    [ "$CLEAN" = true ] && clean_build_dir "$BUILD_DIR"

    mkdir -p "$BUILD_DIR"
    cd "$BUILD_DIR"

    print_step "Configuring CMake for Windows..."
    cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
          -DCMAKE_C_COMPILER=x86_64-w64-mingw32-gcc \
          -DCMAKE_CXX_COMPILER=x86_64-w64-mingw32-g++ \
          -DCMAKE_SYSTEM_NAME=Windows \
          -DBUILD_SHARED_LIBS=OFF \
          -DGGML_NATIVE=OFF \
          -DGGML_OPENBLAS=OFF \
          -DGGML_METAL=OFF \
          -DSENSE_VOICE_BUILD_EXAMPLES=OFF \
          .. > /dev/null

    print_step "Building ($JOBS jobs)..."
    make sense-voice-main -j${JOBS} > /dev/null

    # Copy binary
    local DEST="${DIST_DIR}/windows"
    cp bin/sense-voice-main.exe "${DEST}/sense-voice-main-x86_64-pc-windows.exe"

    if [ "$STRIP_BINARIES" = true ]; then
        print_step "Stripping Windows binary..."
        x86_64-w64-mingw32-strip "${DEST}/sense-voice-main-x86_64-pc-windows.exe" 2>/dev/null || true
    fi

    local size=$(get_binary_size "${DEST}/sense-voice-main-x86_64-pc-windows.exe")
    print_success "Windows build completed! (Size: $size)"

    create_archive_file "windows"
}

build_linux_native() {
    print_info "Building for Linux x86_64 (native)..."

    local BUILD_DIR="${PROJECT_ROOT}/build-linux"

    [ "$CLEAN" = true ] && clean_build_dir "$BUILD_DIR"

    mkdir -p "$BUILD_DIR"
    cd "$BUILD_DIR"

    print_step "Configuring CMake..."
    cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
          -DBUILD_SHARED_LIBS=OFF \
          .. > /dev/null

    print_step "Building ($JOBS jobs)..."
    make -j${JOBS} > /dev/null

    # Copy binary
    local DEST="${DIST_DIR}/linux"
    cp bin/sense-voice-main "${DEST}/sense-voice-main-x86_64-unknown-linux-gnu"
    chmod +x "${DEST}/sense-voice-main-x86_64-unknown-linux-gnu"
    strip_binary "${DEST}/sense-voice-main-x86_64-unknown-linux-gnu"

    local size=$(get_binary_size "${DEST}/sense-voice-main-x86_64-unknown-linux-gnu")
    print_success "Linux build completed! (Size: $size)"

    create_archive_file "linux"
}

build_linux_docker() {
    print_info "Building for Linux x86_64 (Docker)..."

    if ! command_exists docker; then
        print_error "Docker not found!"
        print_info "Install Docker from: https://www.docker.com/get-started"
        return 1
    fi

    print_step "Building in Docker container..."

    docker run --rm \
        -v "${PROJECT_ROOT}:/workspace" \
        -w /workspace \
        ubuntu:22.04 \
        bash -c "
            set -e
            apt-get update -qq > /dev/null 2>&1
            apt-get install -y -qq build-essential cmake git > /dev/null 2>&1

            if [ ! -f sense-voice/csrc/third-party/ggml/CMakeLists.txt ]; then
                git submodule sync
                git submodule update --init --recursive
            fi

            mkdir -p build-linux
            cd build-linux
            cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} -DBUILD_SHARED_LIBS=OFF .. > /dev/null
            make -j${JOBS} > /dev/null

            mkdir -p /workspace/dist/linux
            cp bin/sense-voice-main /workspace/dist/linux/sense-voice-main-x86_64-unknown-linux-gnu
            chmod +x /workspace/dist/linux/sense-voice-main-x86_64-unknown-linux-gnu

            if [ '${STRIP_BINARIES}' = 'true' ]; then
                strip /workspace/dist/linux/sense-voice-main-x86_64-unknown-linux-gnu 2>/dev/null || true
            fi
        "

    local size=$(get_binary_size "${DIST_DIR}/linux/sense-voice-main-x86_64-unknown-linux-gnu")
    print_success "Linux Docker build completed! (Size: $size)"

    create_archive_file "linux"
}

build_linux() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        build_linux_native
    elif [ "$USE_DOCKER" = true ]; then
        build_linux_docker
    else
        print_warning "Linux build skipped (not on Linux, use -d for Docker build)"
        return 1
    fi
}

# Print build summary
print_summary() {
    echo ""
    print_info "═══════════════════════════════════════════════════════"
    print_success "Build Summary"
    print_info "═══════════════════════════════════════════════════════"
    echo ""

    if [ -d "${DIST_DIR}" ]; then
        for platform in apple-silicon windows linux; do
            local dir="${DIST_DIR}/${platform}"
            if [ -d "$dir" ] && [ "$(ls -A $dir 2>/dev/null)" ]; then
                echo -e "${CYAN}${platform}:${NC}"
                ls -lh "$dir"/* 2>/dev/null | awk '{print "  " $9 " (" $5 ")"}'
                echo ""
            fi
        done
    fi

    print_info "All binaries are in: ${DIST_DIR}"

    if [ "$CREATE_ARCHIVE" = true ]; then
        echo ""
        print_info "Archives:"
        ls -lh "${DIST_DIR}"/*.tar.gz 2>/dev/null | awk '{print "  " $9 " (" $5 ")"}'
    fi

    echo ""
}

# Main
main() {
    echo ""
    print_info "═══════════════════════════════════════════════════════"
    print_info "  SenseVoice.cpp Multi-Platform Build Script"
    print_info "═══════════════════════════════════════════════════════"
    echo ""
    print_info "Configuration:"
    echo "  Platform:      ${GREEN}${PLATFORM}${NC}"
    echo "  Build Type:    ${GREEN}${BUILD_TYPE}${NC}"
    echo "  Jobs:          ${GREEN}${JOBS}${NC}"
    echo "  Clean:         ${GREEN}${CLEAN}${NC}"
    echo "  Docker:        ${GREEN}${USE_DOCKER}${NC}"
    echo "  Strip:         ${GREEN}${STRIP_BINARIES}${NC}"
    echo "  Archive:       ${GREEN}${CREATE_ARCHIVE}${NC}"
    echo ""

    # Check project root
    if [ ! -f "${PROJECT_ROOT}/CMakeLists.txt" ]; then
        print_error "CMakeLists.txt not found!"
        exit 1
    fi

    # Initialize submodules
    if [ ! -f "${PROJECT_ROOT}/sense-voice/csrc/third-party/ggml/CMakeLists.txt" ]; then
        print_step "Initializing git submodules..."
        git submodule sync
        git submodule update --init --recursive
    fi

    # Setup dist
    setup_dist_dir

    # Build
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
            build_linux || true
            ;;
    esac

    # Summary
    print_summary
    print_success "All done! 🎉"
    echo ""
}

main
