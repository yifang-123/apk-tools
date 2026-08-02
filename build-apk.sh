#!/bin/bash
# ============================================================
# APK 编译脚本
# 自动加载环境、检查依赖、执行 Gradle 编译
# ============================================================
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ---- 自动加载环境 ----
if [ -f "$HOME/.apk-tools/env.sh" ]; then
    source "$HOME/.apk-tools/env.sh"
else
    echo -e "${RED}错误: 未找到环境配置，请先运行 setup-env.sh${NC}"
    exit 1
fi

# ---- 检查必要工具 ----
check_tool() {
    if ! command -v "$1" &> /dev/null; then
        echo -e "${RED}错误: $1 未找到，请先运行 setup-env.sh${NC}"
        exit 1
    fi
}

check_tool java
check_tool sdkmanager

echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  APK 编译${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""

# ---- 检查项目目录 ----
PROJECT_DIR="${1:-.}"
if [ ! -f "$PROJECT_DIR/gradlew" ]; then
    echo -e "${YELLOW}未找到 gradlew，正在生成 Gradle Wrapper...${NC}"
    if command -v gradle &> /dev/null; then
        gradle wrapper --gradle-version 8.7
    else
        echo -e "${RED}错误: 未找到 gradle 且项目无 gradlew，请确保在 Android 项目根目录运行${NC}"
        exit 1
    fi
fi

# ---- 设置 local.properties ----
cat > "$PROJECT_DIR/local.properties" << EOF
sdk.dir=$ANDROID_SDK_ROOT
EOF

# ---- 编译 ----
echo -e "${YELLOW}开始编译...${NC}"
echo ""

BUILD_TYPE="${2:-debug}"
cd "$PROJECT_DIR"

if [ -f "./gradlew" ]; then
    chmod +x ./gradlew
    ./gradlew "assemble${BUILD_TYPE^}"
else
    echo -e "${RED}错误: gradlew 不存在${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  编译完成！${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""

# ---- 查找生成的 APK ----
APK_DIR="$PROJECT_DIR/app/build/outputs/apk"
if [ -d "$APK_DIR" ]; then
    echo "生成的 APK 文件："
    find "$APK_DIR" -name "*.apk" -exec ls -lh {} \;
fi