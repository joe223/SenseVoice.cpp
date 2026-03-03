# SenseVoice.cpp Build Shortcuts
#
# Usage: make <target>
# Example: make build-all

.PHONY: help build-all build-macos build-windows build-linux clean release test

# Default target
help:
	@echo "SenseVoice.cpp Build Shortcuts"
	@echo ""
	@echo "Available targets:"
	@echo "  make build-all      - Build all platforms"
	@echo "  make build-macos    - Build macOS only"
	@echo "  make build-windows  - Build Windows only"
	@echo "  make build-linux    - Build Linux only (Docker)"
	@echo "  make clean          - Clean all build directories"
	@echo "  make release        - Build release with archives"
	@echo "  make test           - Test built binaries"
	@echo ""
	@echo "Quick commands:"
	@echo "  make                - Show this help"
	@echo "  make all            - Same as build-all"

# Build all platforms
build-all all:
	@echo "Building all platforms..."
	./build_bin.sh

# Build specific platforms
build-macos:
	@echo "Building macOS..."
	./build_bin.sh -p macos

build-windows:
	@echo "Building Windows..."
	./build_bin.sh -p windows

build-linux:
	@echo "Building Linux with Docker..."
	./build_bin_advanced.sh -p linux -d

# Clean build directories
clean:
	@echo "Cleaning build directories..."
	rm -rf build-apple-silicon build-windows build-linux
	@echo "Clean complete!"

# Release build with archives
release:
	@echo "Building release version..."
	./build_bin_advanced.sh -c -a
	@echo "Release build complete!"
	@echo "Archives created in dist/"

# Test binaries
test:
	@echo "Testing binaries..."
	@if [ -f dist/apple-silicon/sense-voice-main-aarch64-apple-darwin ]; then \
		echo "✓ macOS binary exists"; \
		dist/apple-silicon/sense-voice-main-aarch64-apple-darwin --help 2>&1 | head -5; \
	else \
		echo "✗ macOS binary not found"; \
	fi
	@if [ -f dist/windows/sense-voice-main-x86_64-pc-windows.exe ]; then \
		echo "✓ Windows binary exists"; \
	else \
		echo "✗ Windows binary not found"; \
	fi
	@if [ -f dist/linux/sense-voice-main-x86_64-unknown-linux-gnu ]; then \
		echo "✓ Linux binary exists"; \
	else \
		echo "✗ Linux binary not found"; \
	fi

# Quick rebuild (clean + build)
rebuild: clean build-all

# Development build (current platform only)
dev:
	@echo "Building for development (current platform)..."
	./build_bin.sh -p macos -j 8

# Show binary sizes
sizes:
	@echo "Binary sizes:"
	@ls -lh dist/*/* 2>/dev/null | awk '{print $$9 " - " $$5}' || echo "No binaries found"
