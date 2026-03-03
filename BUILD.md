# 多平台构建指南

一键构建 macOS、Windows、Linux 平台的 SenseVoice.cpp 二进制文件。

## 🚀 快速开始

```bash
# 构建所有平台
./build_bin.sh

# 只构建 macOS
./build_bin.sh -p macos

# 使用 Make
make build-all
```

---

## 📦 构建脚本

### 1. `build_bin.sh` - 基础版本

简单易用，适合日常开发。

```bash
./build_bin.sh [选项]

选项:
  -p, --platform PLATFORM    指定平台: macos, windows, linux, all (默认: all)
  -j, --jobs N              并行任务数 (默认: 自动检测)
  -c, --clean               构建前清理
  -h, --help                显示帮助

示例:
  ./build_bin.sh                    # 构建所有平台
  ./build_bin.sh -p macos          # 只构建 macOS
  ./build_bin.sh -c                # 清理后构建
  ./build_bin.sh -j 8              # 8 线程并行
```

### 2. `build_bin_advanced.sh` - 高级版本

功能丰富，支持 Docker、归档、符号剥离。

```bash
./build_bin_advanced.sh [选项]

选项:
  -p, --platform PLATFORM    指定平台 (默认: all)
  -j, --jobs N              并行任务数
  -c, --clean               构建前清理
  -d, --docker              使用 Docker 构建 Linux
  -s, --no-strip            不剥离调试符号
  -a, --archive             创建 tar.gz 归档
  -t, --type TYPE           构建类型: Release, Debug (默认: Release)
  -h, --help                显示帮助

示例:
  ./build_bin_advanced.sh -a       # 构建并创建归档
  ./build_bin_advanced.sh -d       # 使用 Docker
  ./build_bin_advanced.sh -c -a    # 清理、构建、归档
  ./build_bin_advanced.sh -t Debug # Debug 版本
```

### 3. `Makefile` - Make 快捷方式

```bash
make                  # 显示帮助
make build-all        # 构建所有平台
make build-macos      # 只构建 macOS
make build-windows    # 只构建 Windows
make build-linux      # 使用 Docker 构建 Linux
make release          # 发布版本（清理 + 归档）
make clean            # 清理构建目录
make test             # 测试二进制文件
make sizes            # 查看文件大小
```

---

## 🎯 平台支持

### macOS (Apple Silicon)

**特性**: Metal GPU 加速，原生 arm64

**要求**:
```bash
xcode-select --install
```

**构建**:
```bash
./build_bin.sh -p macos
```

**输出**:
- `dist/apple-silicon/sense-voice-main-aarch64-apple-darwin` (1.8 MB)
- `dist/apple-silicon/ggml-metal.metal` (287 KB)

---

### Windows (x86_64)

**特性**: 交叉编译，静态链接

**要求**:
```bash
brew install mingw-w64
```

**构建**:
```bash
./build_bin.sh -p windows
```

**输出**:
- `dist/windows/sense-voice-main-x86_64-pc-windows.exe` (1.9 MB)

**注意**: Windows 版本不包含 examples（为避免 SDL2 链接问题）

---

### Linux (x86_64)

**特性**: 原生构建或 Docker

**方式 1: 原生构建（在 Linux 上）**
```bash
sudo apt install build-essential cmake git
./build_bin.sh -p linux
```

**方式 2: Docker 构建（任何平台）**
```bash
./build_bin_advanced.sh -p linux -d
```

**输出**:
- `dist/linux/sense-voice-main-x86_64-unknown-linux-gnu`

---

## 📋 常用场景

### 场景 1: 日常开发
```bash
# 快速构建当前平台
./build_bin.sh -p macos
```

### 场景 2: 发布版本
```bash
# 完整构建：清理 + 所有平台 + 归档
./build_bin_advanced.sh -c -a

# 或使用 Make
make clean
make release
```

### 场景 3: 调试版本
```bash
# Debug 构建，保留符号
./build_bin_advanced.sh -t Debug --no-strip -p macos
```

### 场景 4: 加速构建
```bash
# 使用最大并行任务数
./build_bin.sh -j $(sysctl -n hw.ncpu)
```

---

## 🐛 故障排除

### 问题 1: 权限错误
```bash
chmod +x build_bin.sh build_bin_advanced.sh
```

### 问题 2: MinGW 未找到
```bash
brew install mingw-w64
```

### 问题 3: 子模块未初始化
```bash
git submodule update --init --recursive
```

### 问题 4: Docker 未找到
```bash
# 安装 Docker Desktop
# macOS: https://docs.docker.com/desktop/install/mac-install/
```

### 问题 5: 构建失败
```bash
# 清理后重新构建
./build_bin.sh -c -p <platform>
```

---

## 📊 性能参考

### 构建时间（8 核 CPU）
- macOS: ~2-3 分钟
- Windows: ~3-4 分钟
- Linux: ~2-3 分钟

### 文件大小（已剥离符号）
- macOS: ~1.8 MB
- Windows: ~1.9 MB
- Linux: ~1.8 MB

---

## 🔄 CI/CD 集成

### GitHub Actions

示例配置文件：`.github/workflows/build-binaries.yml.example`

```bash
# 复制并启用
cp .github/workflows/build-binaries.yml.example \
   .github/workflows/build-binaries.yml

# 提交
git add .github/workflows/build-binaries.yml
git commit -m "Add CI/CD workflow"
git push
```

---

## 📖 输出目录结构

```
dist/
├── apple-silicon/
│   ├── sense-voice-main-aarch64-apple-darwin
│   └── ggml-metal.metal
├── windows/
│   └── sense-voice-main-x86_64-pc-windows.exe
└── linux/
    └── sense-voice-main-x86_64-unknown-linux-gnu
```

---

## 🔧 高级技巧

### 自定义 CMake 选项

编辑脚本中的 `cmake` 命令：

```bash
cmake -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
      -DGGML_METAL=ON \
      -DGGML_BLAS=ON \          # 添加 BLAS 支持
      ..
```

### 交叉编译其他架构

```bash
# ARM Linux
cmake -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
      -DCMAKE_C_COMPILER=aarch64-linux-gnu-gcc \
      -DCMAKE_CXX_COMPILER=aarch64-linux-gnu-g++ \
      ..
```

---

## 📝 更新日志

### 2026-03-03
- ✅ 创建多平台构建脚本
- ✅ 修复 Windows 交叉编译问题（禁用 examples）
- ✅ 添加 Makefile 快捷方式
- ✅ 支持 Docker 构建 Linux

---

## 📚 相关文档

- [BUILD_QUICK_REF.md](BUILD_QUICK_REF.md) - 快速参考手册
- [dist/README.md](dist/README.md) - 二进制使用说明
- [CMakeLists.txt](CMakeLists.txt) - CMake 配置

---

## 💡 提示

- 使用 `./build_bin.sh -h` 查看完整帮助
- 使用 `make help` 查看 Make 命令
- 查看 [BUILD_QUICK_REF.md](BUILD_QUICK_REF.md) 获取常用命令速查

---

**祝构建顺利！🚀**
