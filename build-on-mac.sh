#!/bin/bash
# 在 Mac 上一键编译 unsigned IPA（蜂窝直连版）。
# 用法：把整个源码目录拷到 Mac，终端里 cd 进去，运行  bash build-on-mac.sh
# 需要：Xcode（命令行工具）、python3。不需要开发者账号——编译产物 unsigned，签名你自己来。
set -euo pipefail
cd "$(dirname "$0")"

# 与原 IPA 保持一致，覆盖安装可保留数据。
export TDS_BUNDLE_IDENTIFIER=com.hanlinzhou.SameDeviceCarPlayPoC

echo "[1/3] 生成 Xcode 工程（含 MFi 身份）..."
python3 Tools/generate_project.py

echo "[2/3] 编译 unsigned app..."
xcodebuild -project TDSCarKit.xcodeproj \
  -scheme TDSCarKit \
  -configuration Release \
  -sdk iphoneos \
  CODE_SIGNING_ALLOWED=NO \
  -derivedDataPath build \
  clean build

echo "[3/3] 打包 IPA..."
APP="$(pwd)/build/Build/Products/Release-iphoneos/TDSCarKit.app"
test -d "$APP" || { echo "编译产物不存在: $APP" >&2; exit 1; }
rm -rf package && mkdir -p package/Payload
cp -R "$APP" package/Payload/
(cd package && zip -qry ../CarWithin-1.1.2-cellular-unsigned.ipa Payload)

echo ""
echo "完成：$(pwd)/CarWithin-1.1.2-cellular-unsigned.ipa"
echo "接下来用你自己的方式签名安装（TrollStore / 自签 / AltStore 等）。"
