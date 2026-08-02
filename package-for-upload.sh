#!/bin/bash
# ============================================================
# 打包脚本：下载 JDK + Android SDK 并打包为 tar.gz
# 运行后，将生成的 tar.gz 上传到 GitHub Releases
# ============================================================
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

PACKAGE_DIR="/tmp/apk-packages"
mkdir -p "$PACKAGE_DIR"

echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  打包 JDK 和 Android SDK${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""

# ---- 1. 下载并打包 JDK 17 ----
JDK_PKG="$PACKAGE_DIR/jdk17.tar.gz"
if [ -f "$JDK_PKG" ]; then
    echo -e "${YELLOW}[1/2] jdk17.tar.gz 已存在 ($(du -h "$JDK_PKG" | cut -f1))，跳过${NC}"
else
    echo -e "${YELLOW}[1/2] 下载 JDK 17 (Temurin)...${NC}"
    JDK_URL="https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.10%2B7/OpenJDK17U-jdk_x64_linux_hotspot_17.0.10_7.tar.gz"
    curl -L --progress-bar -o "$JDK_PKG" "$JDK_URL"
    echo -e "${GREEN}  ✓ JDK 打包完成 ($(du -h "$JDK_PKG" | cut -f1))${NC}"
fi

# ---- 2. 下载并打包 Android SDK cmdline-tools ----
SDK_PKG="$PACKAGE_DIR/android-cmdline-tools.tar.gz"
if [ -f "$SDK_PKG" ]; then
    echo -e "${YELLOW}[2/2] android-cmdline-tools.tar.gz 已存在 ($(du -h "$SDK_PKG" | cut -f1))，跳过${NC}"
else
    echo -e "${YELLOW}[2/2] 下载 Android SDK cmdline-tools...${NC}"
    SDK_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"

    # 下载 zip 并转为 tar.gz
    TMPDIR=$(mktemp -d)
    curl -L --progress-bar -o "$TMPDIR/cmdline-tools.zip" "$SDK_URL"
    unzip -q "$TMPDIR/cmdline-tools.zip" -d "$TMPDIR/extracted"

    # 重新打包为 tar.gz
    tar -czf "$SDK_PKG" -C "$TMPDIR/extracted/cmdline-tools" .
    rm -rf "$TMPDIR"
    echo -e "${GREEN}  ✓ Android SDK 打包完成 ($(du -h "$SDK_PKG" | cut -f1))${NC}"
fi

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  打包完成！文件位于：${NC}"
echo -e "${GREEN}  $PACKAGE_DIR${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
ls -lh "$PACKAGE_DIR"/*.tar.gz
echo ""

echo -e "${YELLOW}=== 下一步：上传到 GitHub Releases ===${NC}"
echo ""
echo "1. 在你的 GitHub 仓库页面点击 Releases → Create a new release"
echo "2. Tag 填写: v1.0"
echo "3. 将上面的两个 .tar.gz 文件拖入上传区域"
echo "4. 点击 Publish release"
echo ""
echo "5. 发布后，修改 setup-env.sh 中的 GITHUB_RELEASES_BASE 变量："
echo "   GITHUB_RELEASES_BASE=\"https://github.com/你的用户名/你的仓库/releases/download/v1.0\""
echo ""
echo "⚠️  注意：GitHub Releases 单文件限制 2GB，这两个文件都在限制内"