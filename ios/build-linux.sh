#!/usr/bin/env bash
# 在 Linux 上交叉编译 iOS App 并打出 ipa（不需要 Mac，不需要 Xcode）
# 依赖：clang(LLVM) + iPhoneOS SDK + rcodesign，见 prepare-toolchain.sh
set -euo pipefail
cd "$(dirname "$0")"

C=${IOSCHAIN:-$HOME/.ioschain}
SDK=$C/sdk/iPhoneOS16.5.sdk
BIN=$C/llvm/bin
APP_NAME=CWXD
BUNDLE_ID=com.cwxd.game
TARGET=arm64-apple-ios15.0

export PATH=$BIN:$PATH
export LD_LIBRARY_PATH=$C/shim${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}

OUT=build
APP=$OUT/Payload/$APP_NAME.app
rm -rf $OUT
mkdir -p $APP

echo "==> 编译 main.m"
clang -target $TARGET -isysroot "$SDK" -fobjc-arc -O2 -Wall \
  -c $APP_NAME/main.m -o $OUT/main.o

echo "==> 链接"
clang -target $TARGET -isysroot "$SDK" -fuse-ld=lld -fobjc-arc -O2 \
  $OUT/main.o \
  -framework UIKit -framework WebKit -framework Foundation -framework CoreGraphics \
  -o $APP/$APP_NAME
llvm-strip -x $APP/$APP_NAME 2>/dev/null || true
chmod 755 $APP/$APP_NAME

echo "==> 组装 .app"
# Xcode 里 Info.plist 用 $(VAR) 占位，命令行构建要换成实际值
sed -e "s/\$(EXECUTABLE_NAME)/$APP_NAME/g" \
    -e "s/\$(PRODUCT_BUNDLE_IDENTIFIER)/$BUNDLE_ID/g" \
    -e "s/\$(PRODUCT_NAME)/$APP_NAME/g" \
    -e "s/\$(MARKETING_VERSION)/2.0/g" \
    -e "s/\$(CURRENT_PROJECT_VERSION)/2/g" \
    $APP_NAME/Info.plist > $APP/Info.plist
printf 'APPL????' > $APP/PkgInfo
cp -R $APP_NAME/Game $APP/Game

echo "==> 签名（ad-hoc / 免证书，TrollStore 可直装）"
"$C/rcodesign" sign --binary-identifier $BUNDLE_ID $APP || echo "!! 跳过签名，TrollStore 安装时会自行签名"
"$C/rcodesign" print-signature-info $APP/$APP_NAME >/dev/null 2>&1 \
  && echo "    签名校验通过" || echo "    （未带签名，安装时由 TrollStore 现签）"

echo "==> 打包 ipa"
( cd $OUT && zip -qry $APP_NAME-unsigned.ipa Payload )

ls -lh $OUT/$APP_NAME-unsigned.ipa
echo ""
echo "✅ $(pwd)/$OUT/$APP_NAME-unsigned.ipa"
echo "   TrollStore：直接安装这个 ipa（会自动 ldid 签名）"
echo "   有证书：用 Sideloadly / AltStore 重签安装"