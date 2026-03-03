# 构建命令速查

## 🚀 基础脚本

```bash
./build_bin.sh                    # 构建所有平台
./build_bin.sh -p macos          # 只构建 macOS
./build_bin.sh -p windows        # 只构建 Windows
./build_bin.sh -c                # 清理后构建
./build_bin.sh -j 8              # 8 线程并行
```

## ⚡ 高级脚本

```bash
./build_bin_advanced.sh -a       # 构建 + 归档
./build_bin_advanced.sh -d       # 使用 Docker (Linux)
./build_bin_advanced.sh -c -a    # 清理 + 构建 + 归档
./build_bin_advanced.sh -t Debug # Debug 版本
./build_bin_advanced.sh --no-strip # 保留符号
```

## 🔨 Make 命令

```bash
make                  # 显示帮助
make build-all        # 构建所有平台
make build-macos      # 只构建 macOS
make build-windows    # 只构建 Windows
make build-linux      # Docker 构建 Linux
make release          # 发布版本
make clean            # 清理
make test             # 测试
make sizes            # 查看大小
```

## 📦 平台要求

```bash
# macOS
xcode-select --install

# Windows 交叉编译
brew install mingw-w64

# Linux (Docker)
# 无需额外依赖
```

## 📂 输出位置

```
dist/
├── apple-silicon/sense-voice-main-aarch64-apple-darwin
├── windows/sense-voice-main-x86_64-pc-windows.exe
└── linux/sense-voice-main-x86_64-unknown-linux-gnu
```

## 📖 完整文档

查看 [BUILD.md](BUILD.md) 获取详细说明。
