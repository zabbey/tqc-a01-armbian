#!/bin/bash
# 一键编译：克隆官方框架 → 注入定制 → 编译

set -e

CUSTOM_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$CUSTOM_DIR/../armbian-build"
ARMBIAN_REPO="https://github.com/armbian/build"

# 1. 首次拉取官方框架（浅克隆）
if [ ! -d "$BUILD_DIR/.git" ]; then
    echo "[INFO] 克隆 Armbian 构建框架..."
    git clone --depth=1 --single-branch --branch main "$ARMBIAN_REPO" "$BUILD_DIR"
fi

# 2. 注入定制内容
"$CUSTOM_DIR/scripts/inject.sh" "$BUILD_DIR"

# 3. 编译
cd "$BUILD_DIR"
./compile.sh build \
    BOARD=tqc-a01 \
    BRANCH=current \
    RELEASE=bookworm \
    BUILD_MINIMAL=yes \
    BUILD_DESKTOP=no \
    KERNEL_CONFIGURE=no

echo "[OK] 镜像输出: $BUILD_DIR/output/images/"