# 清爽助手（AutoSkipAd iOS）

面向未越狱 iPhone 的合规广告辅助工具：**Safari 网页广告过滤扩展 + 分享链接追踪参数净化器**。

## 下载后怎么安装？（普通使用者先看这里）

> **重要：Releases 里下载到的 `AutoSkipAd-unsigned.ipa` 是未签名包，iOS 不能像安卓 APK 那样下载后直接安装。** 必须先经过签名才能装进 iPhone，这属于 iOS 系统限制，不是文件损坏。

### 方式 A：免费自签安装（无需付费账号，需要一台电脑）

1. 在 Windows 上下载并安装 [Sideloadly](https://sideloadly.io/)（同时安装 iTunes 或 Apple Devices 驱动），用数据线连接你的 iPhone。
2. 从本仓库 **Releases** 下载 `AutoSkipAd-unsigned.ipa`，拖入 Sideloadly，输入**你自己的 Apple ID**，点击 **Start**（按提示输入苹果双重认证验证码）。
3. 安装完成后，在 iPhone 上打开 **设置 → 通用 → VPN与设备管理**，点击你的 Apple ID 并选择**信任**。
4. 回到桌面打开「清爽助手」，按「网页过滤」页的提示前往 **设置 → Safari 浏览器 → 扩展**（iOS 18 在 **设置 → App → Safari 浏览器 → 扩展**）开启扩展并允许访问网站。

有效期与续签说明：

- 免费 Apple ID 签名的应用有效期只有 **7 天**。到期后 App 图标还在但打不开，本地配置不会丢失。
- 过期处理：把手机连电脑重新用 Sideloadly 覆盖签名一次即可；也可以改用 **AltStore / SideStore**，在电脑和手机处于同一 Wi-Fi 时自动后台续签，免去每周手动操作。
- 请勿使用他人提供的已签名 IPA（绑定别人的设备 UDID 和证书，既装不上也不安全）。

### 方式 B：TestFlight 链接直接安装（无需电脑，需作者支持）

TestFlight 是苹果官方的测试分发渠道，别人只需点击邀请链接、在 TestFlight 里安装即可，无需自己签名，单次有效期 **90 天**。但这需要发布者拥有 **苹果付费开发者账号（99 美元/年）** 并上传通过审核的构建。

- 如果本仓库说明里**没有提供 TestFlight 邀请链接**，请使用上方的方式 A 自己签名安装。
- 如果你想帮别人“点链接直接装”而提供 TestFlight，需要自行注册付费开发者账号操作。

## 功能与边界

本应用提供两个基于苹果官方公开接口实现的功能：

- **Safari 网页过滤**：内置 `Content Blocker` 扩展（`AdBlocker`），拦截 Safari 浏览器中的弹窗、悬浮横幅、贴片广告、常见广告脚本及第三方追踪 Cookie。规则全部为本地静态 JSON，不经过代理或 VPN。
- **链接净化**：自动识别剪贴板中的分享链接，剔除 `utm_*`、`spm`、`share_token`、渠道号等跟踪参数后再复制转发或用 Safari 打开。

> **能力边界说明（重要）**
>
> 在未越狱的 iOS 设备上，苹果沙盒禁止第三方 App 跨应用读取界面控件或模拟点击。因此本项目**无法跳过微信、淘宝、抖音等第三方 App 内部的开屏广告**，也不会用固定坐标盲点的连点器去干扰正常操作。

## 项目结构

```text
AutoSkipAd.xcodeproj/              Xcode 工程文件（SwiftUI，最低支持 iOS 15）
AutoSkipAd/                        主 App：链接净化、Safari 扩展状态检查与规则重载
AdBlockerExtension/                Safari Content Blocker 扩展与 blockerList.json 规则
.github/workflows/build-ipa.yml    GitHub Actions 云端无签名 IPA 自动构建配置
build-ipa.sh                       macOS 本地一键构建 IPA 脚本
```

工程不使用任何第三方 SPM / CocoaPods 依赖，也不需要 App Groups 等付费开发者权限，方便免费 Apple ID 签名。

## 方式一：无 Mac，使用 GitHub Actions 云端编译

1. 将本仓库所有文件（包含 `.github` 目录）上传到 GitHub 仓库根目录（仓库建议设为 **Public**，免费使用 Actions 的 macOS 编译机）。
2. 打开仓库 **Actions** 页面，首次进入若出现启用工作流提示，点击确认启用；左侧选择 **Build iOS IPA**，点击 **Run workflow** 手动运行。
3. 构建完成后，在该次运行记录底部的 **Artifacts** 区域下载 `AutoSkipAd-iOS-IPA`，解压得到 `AutoSkipAd-unsigned.ipa`。

## 发布正式版本到 Releases

如果希望访客直接在右侧 Releases 页面下载 IPA（而不是进 Actions 找临时附件），可以发布一个版本标签。仓库的工作流已配置好自动上传 IPA 到 Release。

**纯网页操作（无需安装 Git）**：

1. 打开仓库首页右侧 **Releases → Create a new release**（或 **Draft a new release**）。
2. 点击 **Choose a tag**，输入 `v1.0.0` 后点击下方的 **Create new tag: v1.0.0 on publish**。
3. 填写标题（如 `v1.0.0`），更新说明可以随意写几句（工作流跑完后会自动覆盖为内置的详细安装说明），点击 **Publish release**。
4. 稍等几分钟，Actions 会自动开始构建并把 `AutoSkipAd-unsigned.ipa` 作为附件补传到你刚创建的这个 Release 里。

**命令行方式（本地装有 Git）**：

```bash
git tag v1.0.0
git push origin v1.0.0
```

注意：上传到 Release 的 IPA 是**未签名包**，访客下载后仍需用自己的 Apple ID 通过 Sideloadly 等工具签名后才能安装。请勿把绑定了你个人证书和设备 UDID 的签名 IPA 公开发布。

## 方式二：在 macOS 本地编译

需要 macOS + Xcode 15 及以上版本：

```bash
chmod +x build-ipa.sh
./build-ipa.sh
```

或者直接用 `xcodebuild`：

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

## 安装到 iPhone（Windows + Sideloadly）

1. 在 Windows 上安装 **Sideloadly** 以及 iTunes（或 Apple Devices 驱动），用数据线连接 iPhone。
2. 将 `AutoSkipAd-unsigned.ipa` 拖入 Sideloadly，输入自己的 **Apple ID** 开始签名安装（按提示完成双重认证）。
3. 安装完成后在 iPhone 进入 **设置 → 通用 → VPN与设备管理**，信任对应的 Apple ID 开发者证书。
4. 打开「清爽助手」，按「网页过滤」页引导前往 **设置 → Safari 浏览器 → 扩展** 开启「清爽助手」的网页过滤扩展，并允许访问网站。

注意：使用免费 Apple ID 签名，应用有效期为 **7 天**。过期后 App 不会丢失本地配置，重新用 Sideloadly 签名覆盖安装（或配合 AltStore 自动续签）即可。

## 自定义规则

- 修改广告过滤规则：编辑 `AdBlockerExtension/blockerList.json`，注意 `if-domain` 只填写域名（如 `*.example.com`），不要包含路径。修改后重新构建安装，并在 App 内点击「重新加载拦截规则」。
- 修改追踪参数名单：编辑 `AutoSkipAd/URLCleaner.swift` 中的 `exactKeys` 和 `prefixKeys`。

## 隐私说明

代码不发起任何网络请求，不收集、不上传剪贴板或浏览数据。剪贴板读取仅在用户点击按钮或 App 在前台检测到链接时于本地完成。

## License

本项目基于 [MIT License](LICENSE) 开源。
