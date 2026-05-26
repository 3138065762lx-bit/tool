# 米妮专属空间 iOS 原生版

这是一个 SwiftUI 原生 iOS 项目源码包。它不是网页封装，目标是在 Xcode 中作为真正 iOS App 构建、运行和发布。

## 如何打开

1. 在 Mac 上安装 Xcode。
2. 打开 `MinnieSpaceIOS.xcodeproj`。
3. 选择 iPhone 模拟器或已连接的 iPhone。
4. 设置自己的 Team 和 Bundle Identifier。
5. 点击 Run。

## 安装到 iPhone

- 本机调试：需要 Mac、Xcode、Apple ID 和数据线或无线调试。
- TestFlight 或 App Store：需要 Apple Developer Program 账号。

Windows 电脑不能直接编译、签名或生成可安装的 iOS `.ipa`。

## DeepSeek 后端说明

DeepSeek API Key 不能放在 iOS App 源码里。正式使用时，请让 App 调用你自己的后端接口，再由后端调用 DeepSeek。

当前项目包含 mock 服务：

- 鼓励语生成
- 天气建议
- 经期护理指南
- 图片打卡判断

这样可以先在 Xcode 里跑通完整界面，再逐步接入真实后端。

## 需要的 iOS 能力

- CoreLocation：天气定位
- PhotosUI：上传打卡照片
- UserNotifications：经期和待办提醒

第一次正式接入真机时，需要在 Xcode 的 Info 配置中补充对应权限说明。

