<div align="center">

# 清爽助手（AutoSkipAd iOS）

**给未越狱 iPhone 的清爽小工具：拦截 Safari 网页广告，洗掉分享链接里的追踪尾巴。**

[![最新版本](https://img.shields.io/github/v/release/look-book777/AutoSkipAdIOS?label=%E6%9C%80%E6%96%B0%E7%89%88%E6%9C%AC&color=2F6BFF)](https://github.com/look-book777/AutoSkipAdIOS/releases/latest)
[![iOS 版本](https://img.shields.io/badge/iOS-15.0%2B-blue)](https://github.com/look-book777/AutoSkipAdIOS/releases)
[![技术栈](https://img.shields.io/badge/Swift-SwiftUI-orange)](https://github.com/look-book777/AutoSkipAdIOS)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

[**下载最新未签名 IPA**](https://github.com/look-book777/AutoSkipAdIOS/releases/latest/download/AutoSkipAd-unsigned.ipa) · [安装指南](#下载后怎么安装普通使用者先看这里) · [GitHub 云端编译](#方式一无-mac使用-github-actions-云端编译)

</div>

> 苹果禁止普通 App 跨应用点击按钮，所以我们不做一个“假装能跳广告”的盲点点炮器。  
> **清爽助手**把力气花在你每天真正能用上的两件事上：**干净地浏览 Safari 网页**、**干净地转发和打开链接**。

## 两个实用功能，零第三方依赖

### 1. Safari 网页广告过滤
内置苹果原生 `Content Blocker` 扩展（`AdBlocker`），无需常驻代理、不用装描述文件：
- 拦截常见网页弹窗、悬浮横幅、贴片广告容器。
- 屏蔽 Google DoubleClick、百度联盟等常见广告域名与第三方追踪 Cookie。
- 规则全部是本地静态 JSON（[blockerList.json](AdBlockerExtension/blockerList.json)），代码透明可审计。

### 2. 分享链接净化器
从微信、微博、抖音、淘宝分享出来的链接，往往拖着一长串 `utm_*`、`spm`、`share_token` 等跟踪参数：
- 一键读取剪贴板，自动提取网址并洗掉几十个常见追踪参数。
- 支持一键复制净化后的干净链接，或直接交给 Safari 打开。
- **全程本机处理，代码里没有任何网络请求**，剪贴板内容不会离开你的手机。

### 姊妹项目（安卓用户直达）
安卓平台允许无障碍服务跨应用操作，如果你想要真正的“自动跳过 App 开屏广告”，请使用我做的安卓版：**[look-book777/AutoSkipAd](https://github.com/look-book777/AutoSkipAd)**（仅 37 KB，APK 直接安装）。

## 界面预览

<div align="center">
<table>
  <tr>
    <td align="center"><img src="docs/images/tab-cleaner.png" width="320" alt="链接净化界面预览"><br><b>Tab 1：链接净化</b>（预览图）</td>
    <td align="center"><img src="docs/images/tab-safari.png" width="320" alt="网页过滤界面预览"><br><b>Tab 2：网页过滤</b>（预览图）</td>
  </tr>
</table>
</div>

> **能力边界（实话实说）**：在未越狱设备上，苹果沙盒禁止第三方 App 跨应用读取界面或模拟点击。因此本工具**只能过滤 Safari 浏览器里的网页广告，不能跳过微信、淘宝、抖音等第三方 App 内部的开屏广告**。如果你看到的是宣称“未越狱免签名自动跳过所有 App 开屏广告”的普通 IPA，请提高警惕。

## 下载后怎么安装？（普通使用者先看这里）

> **重要：Releases 里下载到的 `AutoSkipAd-unsigned.ipa` 是未签名包，iOS 不能像安卓 APK 那样下载后直接安装。** 必须先经过签名才能装进 iPhone，这属于 iOS 系统限制，不是文件损坏。

### 方式 A：免费自签安装（无需付费账号，需要一台电脑）

1. 在 Windows 上下载并安装 [Sideloadly](https://sideloadly.io/)（同时安装 iTunes 或 Apple Devices 驱动），用数据线连接你的 iPhone。
2. 下载 Releases 里的 `AutoSkipAd-unsigned.ipa`，拖入 Sideloadly，输入**你自己的 Apple ID**，点击 **Start**（按提示输入苹果双重认证验证码）。
3. 安装完成后，在 iPhone 上打开 **设置 → 通用 → VPN与设备管理**，点击你的 Apple ID 并选择**信任**。
4. 回到桌面打开「清爽助手」，按「网页过滤」页的提示前往 **设置 → Safari 浏览器 → 扩展**（iOS 18 在 **设置 → App → Safari 浏览器 → 扩展**）开启扩展并允许访问网站。

**有效期与续签说明**：
- 免费 Apple ID 签名的应用有效期只有 **7 天**。到期后 App 图标还在但打不开，本地配置不会丢失。
- 过期后把手机连电脑重新用 Sideloadly 覆盖签名一次即可；也可以改用 **AltStore / SideStore**，在电脑和手机处于同一 Wi-Fi 时自动后台续签。
- 请勿安装他人提供、绑定了别人设备 UDID 的已签名 IPA。

### 方式 B：TestFlight 链接直接安装（无需电脑，需作者支持）

TestFlight 是苹果官方测试渠道，点击邀请链接即可安装（90 天有效、无需自签），但需要发布者拥有 **苹果付费开发者账号（99 美元/年）** 并通过审核。本仓库目前未提供 TestFlight 链接，请使用上方的自签方式。

## 开发者指南：构建与发布

本项目工程不依赖任何第三方 SPM / CocoaPods 包，也不需要付费开发者权限的 App Groups 能力。最低支持 iOS 15，使用 SwiftUI 开发。

### 方式一：无 Mac，使用 GitHub Actions 云端编译

本仓库已内置 [build-ipa.yml](.github/workflows/build-ipa.yml)，fork 或上传到你自己的公开仓库即可免费使用 GitHub 的 macOS 编译机：

1. 确保 `.github/workflows/build-ipa.yml` 位于仓库根目录，仓库可见性设为 **Public**（macOS runner 免费不限时长）。
2. 打开仓库 **Actions** 页面，确认已启用工作流，选择 **Build iOS IPA** 手动点 **Run workflow**。
3. 构建完成后，在该次运行的 **Artifacts** 中下载 `AutoSkipAd-iOS-IPA`，解压即得 `AutoSkipAd-unsigned.ipa`。

### 发布正式版本到 Releases（自动挂 IPA 附件）

1. 在网页打开 **Releases → Create a new release**，创建一个新标签如 `v1.0.0` 并点击 **Publish release**（本地有 Git 也可执行 `git tag v1.0.0 && git push origin v1.0.0`）。
2. 工作流跑完后会自动把未签名 IPA 挂到该 Release 附件中，并附上简短的安装说明。

### 方式二：在 macOS 本地编译

需要 macOS + Xcode 15 及以上：

```bash
chmod +x build-ipa.sh
./build-ipa.sh
```

或直接运行 `xcodebuild`：

```bash
xcodebuild \
  -project AutoSkipAd.xcodeproj \
  -scheme AutoSkipAd \
  -configuration Release \
  -sdk iphoneos \
  -destination "generic/platform=iOS" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  DEVELOPMENT_TEAM="" \
  build
```

### 自定义规则与参数

- **广告过滤规则**：编辑 [AdBlockerExtension/blockerList.json](AdBlockerExtension/blockerList.json)。注意 `if-domain` 只写域名（如 `*.example.com`），不要包含路径。改完重装后，在 App 内点一下「重新加载拦截规则」即可生效。
- **链接追踪参数名单**：编辑 [AutoSkipAd/URLCleaner.swift](AutoSkipAd/URLCleaner.swift) 中的 `exactKeys` 和 `prefixKeys`。

## 项目结构

```text
AutoSkipAd.xcodeproj/              Xcode 工程文件（SwiftUI，最低 iOS 15）
AutoSkipAd/                        主 App：链接净化、Safari 扩展状态检查与规则重载
AdBlockerExtension/                Safari Content Blocker 扩展与 blockerList.json
.github/workflows/build-ipa.yml    GitHub Actions 云端构建与自动发布 Release 配置
docs/images/                       README 预览图
build-ipa.sh                       macOS 本地一键构建 IPA 脚本
```

## 隐私说明

代码不发起任何网络请求，不收集、不上传剪贴板或浏览数据。剪贴板读取仅在用户点击按钮或 App 在前台检测到链接时于本地完成。

## License

基于 [MIT License](LICENSE) 开源。觉得有用的话，欢迎点个 Star 支持一下。
