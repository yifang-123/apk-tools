#!/bin/bash
# ============================================================
# 打包脚本：下载 JDK + Android SDK 完整组件并打包
# 运行后，将生成的 tar.gz 上传到 GitHub Releases
# ============================================================
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PACKAGE_DIR="/tmp/apk-packages"
TMPDIR=$(mktemp -d)
mkdir -p "$PACKAGE_DIR"

echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  打包 JDK 和 Android SDK（完整版）${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""

# ---- 1. 下载 JDK 17 ----
JDK_PKG="$PACKAGE_DIR/jdk17.tar.gz"
if [ -f "$JDK_PKG" ]; then
    echo -e "${YELLOW}[1/3] jdk17.tar.gz 已存在 ($(du -h "$JDK_PKG" | cut -f1))，跳过${NC}"
else
    echo -e "${YELLOW}[1/3] 下载 JDK 17 (Temurin)...${NC}"
    JDK_URL="https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.10%2B7/OpenJDK17U-jdk_x64_linux_hotspot_17.0.10_7.tar.gz"
    curl -L --progress-bar -o "$JDK_PKG" "$JDK_URL"
    echo -e "${GREEN}  ✓ JDK 打包完成 ($(du -h "$JDK_PKG" | cut -f1))${NC}"
fi

# ---- 2. 下载 Android SDK cmdline-tools ----
echo -e "${YELLOW}[2/3] 下载 Android SDK cmdline-tools...${NC}"
SDK_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"

curl -L --progress-bar -o "$TMPDIR/cmdline-tools.zip" "$SDK_URL"
unzip -q "$TMPDIR/cmdline-tools.zip" -d "$TMPDIR"

mkdir -p "$TMPDIR/android-sdk/cmdline-tools/latest"
mv "$TMPDIR/cmdline-tools"/* "$TMPDIR/android-sdk/cmdline-tools/latest/"

# ---- 3. 解压 JDK 并用 sdkmanager 下载完整组件 ----
echo -e "${YELLOW}[3/3] 下载 SDK 组件 (platforms, build-tools, platform-tools)...${NC}"

mkdir -p "$TMPDIR/jdk-17"
tar -xzf "$JDK_PKG" -C "$TMPDIR/jdk-17" --strip-components=1

export JAVA_HOME="$TMPDIR/jdk-17"
export ANDROID_SDK_ROOT="$TMPDIR/android-sdk"
export PATH="$JAVA_HOME/bin:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$PATH"

yes | sdkmanager --sdk_root="$ANDROID_SDK_ROOT" --licenses > /dev/null 2>&1 || true

sdkmanager --sdk_root="$ANDROID_SDK_ROOT" \
    "platform-tools" \
    "build-tools;34.0.0" \
    "platforms;android-34" 2>&1 | tail -5

# ---- 打包完整 SDK ----
echo ""
echo "打包完整 Android SDK..."
tar -czf "$PACKAGE_DIR/android-sdk-full.tar.gz" -C "$TMPDIR" android-sdk
rm -rf "$TMPDIR"

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  打包完成！${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
ls -lh "$PACKAGE_DIR"/*.tar.gz
echo ""
echo "上传到 GitHub Releases 的文件："
echo "  jdk17.tar.gz              ($(du -h "$PACKAGE_DIR/jdk17.tar.gz" | cut -f1))"
echo "  android-sdk-full.tar.gz   ($(du -h "$PACKAGE_DIR/android-sdk-full.tar.gz" | cut -f1))"
echo "  合计:                       ~$(echo "$(du -b "$PACKAGE_DIR/jdk17.tar.gz" | cut -f1) + $(du -b "$PACKAGE_DIR/android-sdk-full.tar.gz" | cut -f1)" | bc | numfmt --to=iec) "