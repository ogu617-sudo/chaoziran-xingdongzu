#!/usr/bin/env bash
# 一键打包（需要 macOS + Xcode 15 或更新）
# 用法：双击或在终端执行  bash build.sh
set -euo pipefail
cd "$(dirname "$0")"

rm -rf build

echo "==> 归档（未签名，适合 TrollStore / 自签工具）"
xcodebuild -project CWXD.xcodeproj -scheme CWXD -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' \
  -archivePath build/CWXD.xcarchive archive \
  CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO \
  ENABLE_BITCODE=NO | tail -n 20

echo "==> 打包 Payload"
mkdir -p build/Payload
cp -R build/CWXD.xcarchive/Products/Applications/CWXD.app build/Payload/
( cd build && zip -qry CWXD-unsigned.ipa Payload )

echo ""
echo "✅ 完成：$(pwd)/build/CWXD-unsigned.ipa"
echo "   TrollStore 直接安装；或 AltStore / Sideloadly 用你自己的证书重签。"
echo ""
echo "如需签名版（有开发者账号）："
echo "  1. 打开 CWXD.xcodeproj，在 Signing & Capabilities 里选团队、改 Bundle ID"
echo "  2. Xcode → Product → Archive → Distribute App → Ad Hoc/Development → Export"