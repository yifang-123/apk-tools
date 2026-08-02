#!/bin/bash
# ============================================================
# Android APK 编译环境一键初始化脚本
# 从 GitHub Releases 下载预打包的 JDK 和 Android SDK
# ============================================================
set -e

# ---- 配置区（请修改为你的 GitHub Releases 地址）----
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
echo -e "${GREEN}  Android APK 编译环境初始化${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""

mkdir -p "$TOOLS_DIR"

# ---- 1. 下载并解压 JDK ----
if [ ! -d "$JDK_DIR" ]; then
    echo -e "${YELLOW}[1/3] 下载 JDK 17...${NC}"
    curl -L --progress-bar -o /tmp/jdk17.tar.gz "$GITHUB_RELEASES_BASE/jdk17.tar.gz"
    echo "解压 JDK..."
    mkdir -p "$JDK_DIR"
    tar -xzf /tmp/jdk17.tar.gz -C "$JDK_DIR" --strip-components=1
    rm -f /tmp/jdk17.tar.gz
    echo -e "${GREEN}  ✓ JDK 17 安装完成${NC}"
else
    echo -e "${GREEN}[1/3] JDK 17 已存在，跳过下载${NC}"
fi

# ---- 2. 下载并解压 Android SDK（cmdline-tools）----
if [ ! -d "$ANDROID_SDK_ROOT/cmdline-tools" ]; then
    echo -e "${YELLOW}[2/3] 下载 Android SDK cmdline-tools...${NC}"
    curl -L --progress-bar -o /tmp/android-sdk.tar.gz "$GITHUB_RELEASES_BASE/android-cmdline-tools.tar.gz"
    echo "解压 Android SDK..."
    mkdir -p "$ANDROID_SDK_ROOT/cmdline-tools/latest"
    tar -xzf /tmp/android-sdk.tar.gz -C "$ANDROID_SDK_ROOT/cmdline-tools/latest" --strip-components=1
    rm -f /tmp/android-sdk.tar.gz
    echo -e "${GREEN}  ✓ Android SDK cmdline-tools 安装完成${NC}"
else
    echo -e "${GREEN}[2/3] Android SDK 已存在，跳过下载${NC}"
fi

# ---- 3. 设置环境变量 ----
export JAVA_HOME="$JDK_DIR"
export ANDROID_SDK_ROOT="$ANDROID_SDK_ROOT"
export PATH="$JAVA_HOME/bin:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools:$PATH"

echo -e "${YELLOW}[3/3] 安装 SDK 组件（platform-tools, build-tools, platforms）...${NC}"

# 接受许可协议
yes | sdkmanager --sdk_root="$ANDROID_SDK_ROOT" --licenses > /dev/null 2>&1 || true

# 安装必要组件（如需其他 API Level 请修改这里）
sdkmanager --sdk_root="$ANDROID_SDK_ROOT" \
    "platform-tools" \
    "build-tools;34.0.0" \
    "platforms;android-34" \
    2>&1 | tail -5

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  环境初始化完成！${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "使用方式："
echo "  source $HOME/.apk-tools/env.sh    # 加载环境变量（或重新打开终端）"
echo "  cd 你的项目目录"
echo "  ./gradlew assembleRelease          # 编译 APK"
echo ""

# ---- 生成环境变量文件 ----
cat > "$TOOLS_DIR/env.sh" << 'ENVEOF'
export JAVA_HOME="$HOME/.apk-tools/jdk-17"
export ANDROID_SDK_ROOT="$HOME/.apk-tools/android-sdk"
export PATH="$JAVA_HOME/bin:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools:$ANDROID_SDK_ROOT/build-tools/34.0.0:$PATH"
echo "✓ Android 编译环境已加载"
echo "  JAVA_HOME=$JAVA_HOME"
echo "  ANDROID_SDK_ROOT=$ANDROID_SDK_ROOT"
ENVEOF

echo "提示：下次新会话直接运行 source ~/.apk-tools/env.sh 即可加载环境"