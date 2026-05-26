# 无 Mac 生成 iPhone 安装包指南

你没有 Mac，但有 Apple Developer 账号，可以用 GitHub Actions 的云端 macOS 机器编译并导出 `.ipa`。

## 你需要准备

- GitHub 账号
- Apple Developer 账号
- 本项目源码
- 一个 iPhone 设备 UDID（如果使用 `ad-hoc` 安装）

## 推荐打包方式

### Ad Hoc

适合直接安装到指定 iPhone。需要把 iPhone UDID 加到 Apple Developer 后台，并生成 Ad Hoc provisioning profile。

### App Store / TestFlight

适合上传到 App Store Connect，再通过 TestFlight 安装。需要 App Store provisioning profile，并继续配置上传步骤。当前工作流先生成 `.ipa`，上传 TestFlight 可以后续加。

## Apple Developer 里要生成的文件

1. 创建 App ID
   - Bundle ID 建议改成你自己的，例如 `com.yourname.MinnieSpaceIOS`
   - 当前项目默认是 `com.example.MinnieSpaceIOS`，正式打包前建议在 Xcode 或 `project.pbxproj` 里改掉。

2. 生成证书
   - Ad Hoc：使用 Apple Distribution 证书
   - Development：使用 Apple Development 证书

3. 下载 `.cer` 后，在 macOS 钥匙串里导出 `.p12`
   - 如果你完全没有 Mac，可以用云 Mac、朋友的 Mac，或 Apple CI 服务生成签名资产。
   - GitHub Actions 不能凭空创建你的私钥；必须上传带私钥的 `.p12`。

4. 生成 provisioning profile
   - Ad Hoc：选择 App ID、证书、设备 UDID
   - 下载 `.mobileprovision`

## 转成 GitHub Secrets

在本地或云 Mac 终端执行：

```bash
base64 -i certificate.p12 | pbcopy
```

把复制结果填到 GitHub Secret：

```text
APPLE_CERTIFICATE_BASE64
```

再执行：

```bash
base64 -i profile.mobileprovision | pbcopy
```

把复制结果填到：

```text
APPLE_PROVISION_PROFILE_BASE64
```

还需要添加：

```text
APPLE_CERTIFICATE_PASSWORD = 导出 p12 时设置的密码
KEYCHAIN_PASSWORD = 任意强密码，例如临时生成的一串字符
```

GitHub 路径：

```text
Repository -> Settings -> Secrets and variables -> Actions -> New repository secret
```

## 运行 GitHub Actions

1. 把项目上传到 GitHub 仓库。
2. 打开仓库的 `Actions` 页面。
3. 选择 `Build Minnie iOS IPA`。
4. 点击 `Run workflow`。
5. `export_method`：
   - 直接安装到登记设备：`ad-hoc`
   - 本机开发签名：`development`
   - App Store/TestFlight：`app-store`
6. 等构建完成。
7. 在 workflow run 的 Artifacts 下载：

```text
minnie-ios-ipa
```

下载后里面就是 `.ipa`。

## 如何安装到 iPhone

### Ad Hoc `.ipa`

需要设备 UDID 已经包含在 provisioning profile 里。安装方式可用：

- Apple Configurator
- Diawi
- 蒲公英
- TestFlight 替代方案

### TestFlight

需要把 `.ipa` 上传到 App Store Connect。当前工作流还没有自动上传 TestFlight，如果你要走这个方式，可以继续加 App Store Connect API Key 自动上传。

## 重要限制

- Windows 不能安装 `xcodebuild`。
- `xcodebuild` 只能在 macOS/Xcode 环境运行。
- 没有 `.p12` 私钥和 `.mobileprovision`，云端也不能签名生成可安装包。
- 免费 Apple ID 不能稳定做云端签名分发；你已有 Apple Developer 账号，这是正确前提。

