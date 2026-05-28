# NAS 墨水屏相框交互原型

这是根据需求文档和线框图实现的 Flutter 可交互 App 原型。原型包含 NAS 首页、相册套件、智能家居套件，以及一个可供其他 NAS 应用复用的“发送到相框”应用级模块。

## 已覆盖流程

- NAS 首页进入“相册”和“智能家居”两个套件
- 智能家居中添加绿联相框、查看相框设备、进入相框主页与设备设置
- 相册中查看照片、相册，打开 Action Sheet 并选择“发送到相框”
- 发送设置页选择目标相框、播放方式、播放设置、墨水屏效果预览并确认发送
- `lib/frame_send_module.dart` 提供 `FrameSendModule.open(...)`，其他套件传入 `FrameSendRequest` 即可复用发送设置页

## 运行

```bash
flutter pub get
flutter run
```

## iOS 安装与打包

iOS 真机安装、`.ipa` 导出和 TestFlight 分发必须在 macOS 上完成，并需要 Xcode 与 Apple 开发者签名配置。

在 MacBook 上拉取并运行：

```bash
git clone https://github.com/chenwxiong/frame.git
cd frame
flutter doctor
flutter pub get
flutter run
```

如果要指定 iOS 模拟器或真机：

```bash
flutter devices
flutter run -d <device-id>
```

也可以用 Xcode 打开：

```bash
flutter pub get
open ios/Runner.xcworkspace
```

在 Xcode 中选择 `Runner` target，配置 `Signing & Capabilities` 的 Team 和唯一 Bundle Identifier，然后选择真机运行。

也可以在 macOS 终端执行：

```bash
flutter run -d <ios-device-id>
```

生成 iOS 构建产物：

```bash
flutter build ios --release
```

如果只想生成未签名构建用于交给有签名环境的人继续处理：

```bash
flutter build ios --release --no-codesign
```

本工程已包含 `ios/` 平台目录，App 在 iOS 主屏显示名称为 `NAS相框`。

## 验证

```bash
flutter analyze
flutter test
```
