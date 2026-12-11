# iOS / iPadOS 打包说明

App 本体就是一个 `WKWebView` 壳，加载 `CWXD/Game/index.html`（与仓库根目录的网页版同一个文件）。
源码是 **Objective-C**（`CWXD/main.m`，约 70 行），刻意不用 Swift —— 这样在 Linux 上也能直接交叉编译。

- 部署目标 15.0，arm64，iPhone + iPad 通用（`TARGETED_DEVICE_FAMILY = 1,2`）
- 全屏、隐藏状态栏、禁滚动回弹与缩放、播放时不自动锁屏

## 路线 A：Linux 交叉编译（不需要 Mac）

```bash
bash prepare-toolchain.sh    # 首次：拉 clang + iPhoneOS16.5.sdk + rcodesign（约 7G，一次性）
bash build-linux.sh
# → build/CWXD-unsigned.ipa
```

原理：clang `-target arm64-apple-ios15.0 -isysroot iPhoneOS.sdk` 直接产出 Mach-O，
`ld64.lld` 链接 UIKit / WebKit，`rcodesign` 做 ad-hoc 签名，最后组装成 `Payload/*.app` 压成 ipa。
已实测通过，产物约 46KB。

## 路线 B：Mac / Xcode

```bash
bash build.sh
# → build/CWXD-unsigned.ipa
```

或用 Xcode 打开 `CWXD.xcodeproj` → 选团队、改 Bundle ID → `Cmd+R` / Archive。

## 路线 C：GitHub Actions（云端 Mac，仓库已配好）

仓库里 `ios/ci/ios-ipa.yml`（复制到 `.github/workflows/ios-ipa.yml` 即可启用），手动触发（Actions → Build iOS IPA → Run workflow），
在 `macos-14` runner 上用 xcodebuild 打包，产物传成 Actions artifact 并附到 Release。
不用自己有 Mac。

## 安装

| 场景 | 做法 |
| --- | --- |
| 已装 TrollStore（iPhone 7 / iPad 等） | 直接把 ipa 传进设备，用 TrollStore 打开安装，永久有效 |
| 未越狱 | Sideloadly / AltStore 用自己 Apple ID 重签（7 天），或用 Xcode 直连跑 |
| 有开发者证书 | 改 `PRODUCT_BUNDLE_IDENTIFIER` 后 Archive → Ad Hoc/Development 导出 |

> ipa 内的二进制是 ad-hoc 签名（无证书）。TrollStore 安装时会自行重新签名，不影响使用。

## 改游戏内容

改 `CWXD/Game/index.html`（或根目录 `index.html`，两者保持一致），重新跑构建脚本即可。
存档写在 WebView 的 localStorage 里，换 Bundle ID 会清空存档。