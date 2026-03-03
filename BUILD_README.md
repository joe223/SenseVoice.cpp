# 构建文档说明

## 📚 文档结构

| 文件 | 说明 | 适用场景 |
|------|------|---------|
| **BUILD.md** | 完整构建指南 | 详细了解所有选项和功能 |
| **BUILD_QUICK_REF.md** | 快速参考 | 快速查找常用命令 |

## 🚀 快速开始

```bash
# 1. 查看快速参考
cat BUILD_QUICK_REF.md

# 2. 构建所有平台
./build_bin.sh

# 3. 或使用 Make
make build-all
```

## 📖 查看帮助

```bash
# 脚本帮助
./build_bin.sh -h
./build_bin_advanced.sh -h

# Make 帮助
make help

# 完整文档
cat BUILD.md
```

## 🎯 推荐阅读顺序

1. **首次使用**: 先看 `BUILD_QUICK_REF.md`，快速上手
2. **深入了解**: 再看 `BUILD.md`，了解所有功能
3. **遇到问题**: 查看 `BUILD.md` 的故障排除部分

---

**提示**: 所有脚本都支持 `-h` 参数查看帮助！
