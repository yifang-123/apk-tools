#!/bin/bash
# ============================================================
# Android APK 编译环境一键初始化脚本（零网络依赖版）
# 从 GitHub Releases 下载预打包的 JDK 和 Android SDK
# 解压即用，无需 sdkmanager 在线下载任何组件
# ============================================================
set -e

# ---- 配置区 ----
GITHUB_RELEASES_BASE="https://github.com/yifang-123/apk-tools/releases/download/v1.0"

# JDK 和 SDK 的安装目录
TOOLS_DIR="$HOME/.apk-tools"
JDK_DIR="$TOOLS_DIR/jdk-17"
ANDROID_SDK_ROOT="$TOOLS_DIR/android-sdk"

# ---- 颜色输出 ----
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Android APK 编译环境初始化（离线版）${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""

mkdir -p "$TOOLS_DIR"

# ---- 1. 下载并解压 JDK ----
if [ ! -d "$JDK_DIR" ]; then
    echo -e "${YELLOW}[1/2] 下载 JDK 17 (184MB)...${NC}"
    curl -L --progress-bar -o /tmp/jdk17.tar.gz "$GITHUB_RELEASES_BASE/jdk17.tar.gz"
    echo "解压 JDK..."
    mkdir -p "$JDK_DIR"
    tar -xzf /tmp/jdk17.tar.gz -C "$JDK_DIR" --strip-components=1
    rm -f /tmp/jdk17.tar.gz
    echo -e "${GREEN}  ✓ JDK 17 安装完成${NC}"
else
    echo -e "${GREEN}[1/2] JDK 17 已存在，跳过${NC}"
fi

# ---- 2. 下载并解压完整 Android SDK ----
if [ ! -d "$ANDROID_SDK_ROOT/platforms" ]; then
    echo -e "${YELLOW}[2/2] 下载 Android SDK 完整包 (248MB)...${NC}"
    echo "  (包含 cmdline-tools + platforms + build-tools + platform-tools)"
    curl -L --progress-bar -o /tmp/android-sdk-full.tar.gz "$GITHUB_RELEASES_BASE/android-sdk-full.tar.gz"
    echo "解压 Android SDK..."
    mkdir -p "$TOOLS_DIR"
    tar -xzf /tmp/android-sdk-full.tar.gz -C "$TOOLS_DIR"
    rm -f /tmp/android-sdk-full.tar.gz
    echo -e "${GREEN}  ✓ Android SDK 安装完成${NC}"
else
    echo -e "${GREEN}[2/2] Android SDK 已存在，跳过${NC}"
fi

# ---- 3. 生成环境变量文件 ----
cat > "$TOOLS_DIR/env.sh" << 'ENVEOF'
export JAVA_HOME="$HOME/.apk-tools/jdk-17"
export ANDROID_SDK_ROOT="$HOME/.apk-tools/android-sdk"
export ANDROID_HOME="$HOME/.apk-tools/android-sdk"
export PATH="$JAVA_HOME/bin:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools:$ANDROID_SDK_ROOT/build-tools/34.0.0:$PATH"
echo "✓ Android 编译环境已加载"
echo "  JAVA_HOME=$JAVA_HOME"
echo "  ANDROID_SDK_ROOT=$ANDROID_SDK_ROOT"
echo "  JDK: $(java -version 2>&1 | head -1)"
ENVEOF

source "$TOOLS_DIR/env.sh"

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  环境初始化完成！（零网络依赖）${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "已安装组件："
echo "  JDK:        $(java -version 2>&1 | head -1)"
echo "  SDK:        $ANDROID_SDK_ROOT"
echo "  Platforms:  $(ls $ANDROID_SDK_ROOT/platforms/ 2>/dev/null | tr '\n' ' ')"
echo "  BuildTools: $(ls $ANDROID_SDK_ROOT/build-tools/ 2>/dev/null | tr '\n' ' ')"
echo ""
echo "下次新会话直接运行："
echo "  source ~/.apk-tools/env.sh"
echo "  cd 你的项目目录 && ./gradlew assembleDebug"
echo ""