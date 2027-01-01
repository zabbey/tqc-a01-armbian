#!/bin/bash
# 将私有定制内容注入 armbian-build
# 用法: ./inject.sh [armbian-build 路径]

set -e

CUSTOM_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${1:-../armbian-build}"

if [ ! -d "$BUILD_DIR" ]; then
    echo "[ERROR] armbian-build 目录不存在: $BUILD_DIR"
    exit 1
fi

echo "[INFO] 定制源: $CUSTOM_DIR"
echo "[INFO] 构建目录: $BUILD_DIR"

# 注入板子配置
mkdir -p "$BUILD_DIR/config/boards"
cp -v "$CUSTOM_DIR/boards/"*.tvb "$BUILD_DIR/config/boards/" 2>/dev/null || true
cp -v "$CUSTOM_DIR/boards/"*.csc "$BUILD_DIR/config/boards/" 2>/dev/null || true

# 注入 crust 补丁
if [ -d "$CUSTOM_DIR/patches/crust" ]; then
    mkdir -p "$BUILD_DIR/userpatches/crust"
    cp -rv "$CUSTOM_DIR/patches/crust/"* "$BUILD_DIR/userpatches/crust/"
fi

# 注入 atf 补丁
if [ -d "$CUSTOM_DIR/patches/atf" ]; then
    mkdir -p "$BUILD_DIR/userpatches/atf"
    cp -rv "$CUSTOM_DIR/patches/atf/"* "$BUILD_DIR/userpatches/atf/"
fi

# 注入 U-Boot 补丁
if [ -d "$CUSTOM_DIR/patches/uboot" ]; then
    mkdir -p "$BUILD_DIR/userpatches/u-boot"
    cp -rv "$CUSTOM_DIR/patches/uboot/"* "$BUILD_DIR/userpatches/u-boot/"
fi

# 注入内核补丁
if [ -d "$CUSTOM_DIR/patches/kernel" ]; then
    mkdir -p "$BUILD_DIR/userpatches/kernel"
    cp -rv "$CUSTOM_DIR/patches/kernel/"* "$BUILD_DIR/userpatches/kernel/"
fi

# 注入全局配置
if [ -f "$CUSTOM_DIR/config/lib.config" ]; then
    cp -v "$CUSTOM_DIR/config/lib.config" "$BUILD_DIR/userpatches/lib.config"
fi

# 注入 customize-image.sh
if [ -f "$CUSTOM_DIR/config/customize-image.sh" ]; then
    cp -v "$CUSTOM_DIR/config/customize-image.sh" "$BUILD_DIR/userpatches/customize-image.sh"
    chmod +x "$BUILD_DIR/userpatches/customize-image.sh"
fi

# 注入内核编译配置
if [ -d "$CUSTOM_DIR/config/kernel" ]; then
    mkdir -p "$BUILD_DIR/userpatches"
    cp -rv "$CUSTOM_DIR/config/kernel/"* "$BUILD_DIR/userpatches/"
fi

# 注入 overlay 自定义文件
if [ -d "$CUSTOM_DIR/overlay" ]; then
    mkdir -p "$BUILD_DIR/userpatches/overlay"
    cp -rv "$CUSTOM_DIR/overlay/"* "$BUILD_DIR/userpatches/overlay/"
fi

echo "[OK] 定制内容注入完成"