# 清爽助手 · AutoSkipAd for iOS

在 iPhone 上过滤 Safari 网页广告和部分第三方追踪请求，转发分享链接前去掉常见追踪参数。适用于 iOS 15 及以上。

[下载正式版 IPA](https://github.com/look-book777/AutoSkipAdIOS/releases/latest) · [安装与开启](#安装与开启) · [问题反馈](#问题反馈) · [English](#english) · [Android 版](https://github.com/look-book777/AutoSkipAd)

<p>
  <img src="docs/images/tab-cleaner.png" width="260" alt="链接净化界面预览">
  <img src="docs/images/tab-safari.png" width="260" alt="Safari 网页过滤界面预览">
</p>

## 安装与开启

1. 在 Releases 的附件中下载 `AutoSkipAd-unsigned.ipa`。这是未签名的 IPA，安装前需要在电脑上用自己的 Apple ID 签名。可使用 [Sideloadly](https://sideloadly.io/)，按该工具和 iPhone 的提示完成安装与信任。免费签名需要定期续签。
2. 打开 iPhone「设置 → Safari 浏览器 → 扩展」。iOS 18 及以上从「设置 → App → Safari 浏览器 → 扩展」进入。开启清爽助手的内容拦截器。
3. 回到清爽助手的「网页过滤」页查看状态，再在 Safari 打开网页测试。

当前发行渠道为 GitHub Releases。Safari 过滤只作用于网页，第三方 App 内的开屏广告需要由对应平台处理。

## 使用方式

- **链接净化**。把分享文字粘贴到输入框，或点击「读取剪贴板」，再复制或打开结果。新版保留参数顺序、编码和片段，对含常见认证或签名参数的链接保留原样。
- **网页过滤**。规则由 Safari 执行，覆盖常见第三方广告请求和部分广告容器。若某个网站显示异常，可通过 Safari 网页菜单为该网站关闭内容拦截器。
- **本地处理**。链接净化只在手机上运行。新版仅在点击读取按钮时由应用访问剪贴板。

## 问题反馈

有漏拦、误拦或链接净化问题时，请在 [Issues](https://github.com/look-book777/AutoSkipAdIOS/issues/new) 提供 iOS 版本、应用版本和复现步骤。链接示例请使用公开网页，并删除个人标识和访问令牌。正式下载包的更新以 Releases 为准。

## English

AutoSkipAd for iOS blocks common third-party ad requests in Safari and removes known tracking parameters from shared links on-device. It supports iOS 15+. The [Releases](https://github.com/look-book777/AutoSkipAdIOS/releases/latest) IPA is unsigned and requires signing before installation. After installing it, enable the content blocker under Safari Extensions in Settings.

## 开发者指南：构建与发布

本项目工程不依赖任何第三方 SPM / CocoaPods 包，也不需要付费开发者权限的 App Groups 能力。最低支持 iOS 15，使用 SwiftUI 开发。

### 方式一：无 Mac，使用 GitHub Actions 云端编译

本仓库已内置 [build-ipa.yml](.github/workflows/build-ipa.yml)，fork 或上传到你自己的公开仓库即可免费使用 GitHub 的 macOS 编译机：

1. 确保 `.github/workflows/build-ipa.yml` 位于仓库根目录，仓库可见性设为 **Public**。
2. 打开仓库 **Actions** 页面，确认已启用工作流，选择 **Build iOS IPA** 手动点 **Run workflow**。
3. 构建完成后，在该次运行的 **Artifacts** 中下载 `AutoSkipAd-iOS-IPA`，解压即得 `AutoSkipAd-unsigned.ipa`。

### 发布正式版本到 Releases（自动挂 IPA 附件）

1. 在网页打开 **Releases → Create a new release**，创建一个新标签如 `v1.0.0` 并点击 **Publish release**（本地有 Git 也可执行 `git tag v1.0.0 && git push origin v1.0.0`）。
2. 工作流跑完后会自动把未签名 IPA 挂到该 Release 附件中，并保留你填写的版本说明。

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

- **广告过滤规则**：编辑 [AdBlockerExtension/blockerList.json](AdBlockerExtension/blockerList.json)。第三方广告请求按资源 URL 匹配，CSS 选择器写在 action 中。改完构建安装后，在 App 内重新加载规则。
- **链接追踪参数名单**：编辑 [AutoSkipAd/URLCleaner.swift](AutoSkipAd/URLCleaner.swift) 中的 `exactKeys` 和键名前缀判断。

## 项目结构

```text
AutoSkipAd.xcodeproj/              Xcode 工程文件（SwiftUI，最低 iOS 15）
AutoSkipAd/                        主 App：链接净化、Safari 扩展状态检查与规则重载
AdBlockerExtension/                Safari Content Blocker 扩展与 blockerList.json
.github/workflows/build-ipa.yml    GitHub Actions 云端构建与自动发布 Release 配置
docs/images/                       README 预览图
build-ipa.sh                       macOS 本地一键构建 IPA 脚本
```



## License

基于 [MIT License](LICENSE) 开源。
