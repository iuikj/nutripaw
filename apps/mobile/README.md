# NutriPaw Flutter Mobile

NutriPaw 的 Android-only Flutter 客户端。它使用 Flutter 原生页面承载主要业务，并通过受控 WebView 接入现有 AG-UI 详细规划流程。

- [返回项目根 README](../../README.md)
- [项目仓库](https://github.com/iuikj/nutripaw)
- [问题反馈](https://github.com/iuikj/nutripaw/issues)

## 当前能力

- 登录、鉴权预览与安全 Token 存储
- 主页、日历、计划、食谱、个人中心五个主导航分支
- 宠物建档、资料编辑、体重趋势与每日看板
- 计划创建、生成进度、结果摘要与 AG-UI WebView 桥接
- 本地通知、相册/相机、日历写入等 Android 能力
- Web UI 到 Flutter 的视觉复刻与共享设计系统

## 技术栈

- Flutter 3.44.2+ / Dart 3.12.2+
- Riverpod、go_router、Material 3
- Dio、Retrofit、Freezed、json_serializable
- flutter_secure_storage、shared_preferences
- webview_flutter、image_picker、flutter_local_notifications

## 工作区包

| 包 | 职责 | 文档 |
| --- | --- | --- |
| `mobile_api` | REST/SSE client、DTO 与响应封装 | [README](../../packages/mobile_api/README.md) |
| `mobile_core` | 环境配置、Token 和偏好存储 | [README](../../packages/mobile_core/README.md) |
| `mobile_design_system` | 主题、设计令牌、基础与业务组件 | [README](../../packages/mobile_design_system/README.md) |

## 本地配置

复制配置模板：

```powershell
Copy-Item apps/mobile/.env.local.example apps/mobile/.env.local
```

| 变量 | 说明 | Emulator 默认值 |
| --- | --- | --- |
| `NUTRIPAW_API_BASE_URL` | REST API，包含 `/api/v1` | `http://10.0.2.2:8000/api/v1` |
| `NUTRIPAW_AGUI_BASE_URL` | AG-UI/Web 主机根地址 | `http://10.0.2.2:8000` |
| `NUTRIPAW_AGUI_AGENT_NAME` | Agent 名称 | `v2agent` |
| `NUTRIPAW_ALLOW_LOCAL_HTTP` | 是否允许本地 HTTP | `true` |

Android Emulator 使用 `10.0.2.2` 访问宿主机。真实设备需要改为电脑局域网 IP 或可访问的服务器地址。

Release 与 CI 应使用显式 `--dart-define`，不要提交本地 `.env.local`。

## 安装与运行

从仓库根目录执行：

```powershell
flutter pub get
Set-Location packages/mobile_api
dart run build_runner build
Set-Location ../../apps/mobile
flutter run --dart-define-from-file=.env.local
```

应用 ID：

- Release：`com.nutripaw.mobile`
- Debug：`com.nutripaw.mobile.dev`

## 目录速查

| 路径 | 职责 |
| --- | --- |
| `lib/main.dart` | 应用入口、主题和路由 |
| `lib/features` | 按业务功能组织的页面与状态 |
| `lib/auth` | 登录、鉴权 Gate 与抽屉 |
| `lib/shared` | Shell 与共享应用组件 |
| `lib/features/agui_webview` | AG-UI WebView 和 JS bridge |
| `test` | App、路由、组件和桥接测试 |
| `android` | Flutter Android 工程 |

## 质量检查

Windows 下请串行执行 Flutter 命令，避免多个进程争用 native assets：

```powershell
flutter pub get
Set-Location packages/mobile_api
dart run build_runner build
Set-Location ../..
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
```

## 构建 APK

### 本地 Debug APK

```powershell
Set-Location apps/mobile
flutter build apk --debug --dart-define-from-file=.env.local
```

输出位置：`apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`

### GitHub Actions

[Flutter Android Debug APK](../../.github/workflows/flutter-android-debug.yml) 会执行依赖安装、代码生成、分析、测试和 Debug APK 构建，并上传构建产物。

## Widget Preview

纯设计系统组件可使用 Flutter Widget Previewer：

```powershell
Set-Location packages/mobile_design_system
flutter widget-preview start
```

运行时设计系统总览页面位于应用路由 `/design-system`。

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
