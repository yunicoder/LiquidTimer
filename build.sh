#!/bin/bash
# LiquidTimer ビルドスクリプト
# Command Line Tools (xcode-select --install) が必要です

set -e

APP_NAME="LiquidTimer"
BUNDLE_ID="com.local.liquidtimer"
VERSION="1.0"
BUILD_DIR="build"
APP_DIR="${BUILD_DIR}/${APP_NAME}.app"
SRC_DIR="LiquidTimer"

# 色付き出力
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}▸ ${APP_NAME} をビルドします${NC}"

# Command Line Toolsの確認
if ! command -v swiftc &> /dev/null; then
    echo -e "${RED}エラー: swiftc が見つかりません${NC}"
    echo "以下のコマンドで Command Line Tools をインストールしてください:"
    echo "  xcode-select --install"
    exit 1
fi

# 既存のビルドを削除
rm -rf "${BUILD_DIR}"

# .app バンドルの構造を作成
echo -e "${BLUE}▸ バンドル構造を作成${NC}"
mkdir -p "${APP_DIR}/Contents/MacOS"
mkdir -p "${APP_DIR}/Contents/Resources"

# Info.plist をコピー（変数を実際の値に置換）
echo -e "${BLUE}▸ Info.plist を生成${NC}"
sed -e "s|\$(EXECUTABLE_NAME)|${APP_NAME}|g" \
    -e "s|\$(PRODUCT_BUNDLE_IDENTIFIER)|${BUNDLE_ID}|g" \
    -e "s|\$(PRODUCT_NAME)|${APP_NAME}|g" \
    "${SRC_DIR}/Info.plist" > "${APP_DIR}/Contents/Info.plist"

# アプリアイコン (.icns) を生成して埋め込む
ICONSET="icon/${APP_NAME}.iconset"
if command -v iconutil &> /dev/null && [ -d "${ICONSET}" ]; then
    echo -e "${BLUE}▸ アイコンを生成${NC}"
    iconutil -c icns "${ICONSET}" -o "${APP_DIR}/Contents/Resources/AppIcon.icns"
else
    echo -e "${RED}注意: アイコンをスキップしました（iconutil または ${ICONSET} が無い）${NC}"
fi

# Swiftソースをコンパイル（ユニバーサルバイナリ: Intel + Apple Silicon）
echo -e "${BLUE}▸ Swiftをコンパイル (ユニバーサルバイナリ)${NC}"
swiftc \
    -O \
    -target arm64-apple-macos13 \
    -o "${APP_DIR}/Contents/MacOS/${APP_NAME}_arm64" \
    "${SRC_DIR}/LiquidTimerApp.swift" \
    "${SRC_DIR}/ContentView.swift" \
    "${SRC_DIR}/TimerEngine.swift" \
    "${SRC_DIR}/GlassComponents.swift" \
    -framework SwiftUI -framework AppKit

swiftc \
    -O \
    -target x86_64-apple-macos13 \
    -o "${APP_DIR}/Contents/MacOS/${APP_NAME}_x86_64" \
    "${SRC_DIR}/LiquidTimerApp.swift" \
    "${SRC_DIR}/ContentView.swift" \
    "${SRC_DIR}/TimerEngine.swift" \
    "${SRC_DIR}/GlassComponents.swift" \
    -framework SwiftUI -framework AppKit

# 2つのアーキテクチャを統合
lipo -create \
    "${APP_DIR}/Contents/MacOS/${APP_NAME}_arm64" \
    "${APP_DIR}/Contents/MacOS/${APP_NAME}_x86_64" \
    -output "${APP_DIR}/Contents/MacOS/${APP_NAME}"

# 中間ファイルを削除
rm "${APP_DIR}/Contents/MacOS/${APP_NAME}_arm64"
rm "${APP_DIR}/Contents/MacOS/${APP_NAME}_x86_64"

# 実行権限を付与
chmod +x "${APP_DIR}/Contents/MacOS/${APP_NAME}"

# アドホック署名（自分のMac内で配布する分には十分）
echo -e "${BLUE}▸ アドホック署名${NC}"
codesign --force --deep --sign - "${APP_DIR}"

echo ""
echo -e "${GREEN}✓ ビルド成功！${NC}"
echo ""
echo "  生成物: ${APP_DIR}"
echo ""
echo "次のコマンドで起動できます:"
echo "  open ${APP_DIR}"
echo ""
echo "Applicationsフォルダに入れる場合:"
echo "  cp -r ${APP_DIR} /Applications/"
echo ""
