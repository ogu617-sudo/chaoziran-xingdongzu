#!/bin/bash
C=/home/user/.ioschain
mkdir -p $C
# 1) LLVM
if [ ! -x "$C/llvm/bin/clang" ]; then
  cd $C
  curl -sL -o llvm.tar.xz "https://github.com/llvm/llvm-project/releases/download/llvmorg-18.1.8/clang+llvm-18.1.8-x86_64-linux-gnu-ubuntu-18.04.tar.xz"
  mkdir -p llvmtmp && tar xf llvm.tar.xz -C llvmtmp --strip-components=1
  mv llvmtmp llvm && rm -f llvm.tar.xz
fi
touch $C/llvm.done
# 2) SDK
if [ ! -d "$C/sdk/iPhoneOS16.5.sdk" ]; then
  cd $C
  rm -rf sdkclone
  git clone --depth 1 --filter=blob:none --no-checkout https://github.com/theos/sdks sdkclone
  cd sdkclone
  git sparse-checkout init --cone
  git sparse-checkout set iPhoneOS16.5.sdk
  git checkout
  mkdir -p $C/sdk && mv iPhoneOS16.5.sdk $C/sdk/
  cd $C && rm -rf sdkclone
fi
touch $C/sdk.done
# 3) rcodesign
if [ ! -x "$C/rcodesign" ]; then
  cd $C
  curl -sL -o rc.tar.gz "https://github.com/indygreg/apple-platform-rs/releases/download/apple-codesign%2F0.29.0/apple-codesign-0.29.0-x86_64-unknown-linux-musl.tar.gz"
  mkdir -p rctmp && tar xzf rc.tar.gz -C rctmp
  find rctmp -name rcodesign -type f -exec cp {} $C/rcodesign \;
  chmod +x $C/rcodesign && rm -rf rctmp rc.tar.gz
fi
touch $C/rc.done
