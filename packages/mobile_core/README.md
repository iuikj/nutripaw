# NutriPaw mobile_core

NutriPaw Flutter 客户端的共享核心包，负责运行环境、敏感 Token 存储和非敏感本地偏好。

- [返回项目根 README](../../README.md)
- [Flutter Mobile README](../../apps/mobile/README.md)
- [mobile_api README](../mobile_api/README.md)

## 模块

| 类型 | API | 存储/来源 |
| --- | --- | --- |
| 环境配置 | `MobileEnvironment` | `--dart-define` / `--dart-define-from-file` |
| 鉴权 Token | `SecureTokenStore`、`AuthTokens` | `flutter_secure_storage` |
| 普通偏好 | `AppPreferences` | `shared_preferences` |

该包是 monorepo 内部包，`publish_to: none`，由 `apps/mobile` 和 `mobile_api` 共同依赖。

## 环境配置

`MobileEnvironment.load()` 读取以下编译期值：

| 变量 | 说明 | 默认值 |
| --- | --- | --- |
| `NUTRIPAW_API_BASE_URL` | REST API，包含 `/api/v1` | `http://10.0.2.2:8000/api/v1` |
| `NUTRIPAW_AGUI_BASE_URL` | AG-UI/Web host，不包含 `/api/v1` | `http://10.0.2.2:8000` |
| `NUTRIPAW_AGUI_AGENT_NAME` | AG-UI Agent id | `v2agent` |
| `NUTRIPAW_ALLOW_LOCAL_HTTP` | 是否允许本地 HTTP | `true` |

本地模板位于 [`apps/mobile/.env.local.example`](../../apps/mobile/.env.local.example)：

```powershell
Set-Location apps/mobile
Copy-Item .env.local.example .env.local
flutter run --dart-define-from-file=.env.local
```

## 使用示例

### 加载环境

```dart
import 'package:mobile_core/mobile_core.dart';

final environment = await MobileEnvironment.load();
print(environment.apiBaseUrl);
print(environment.detailedPlanningUri);
```

### 保存鉴权 Token

```dart
const tokenStore = SecureTokenStore();

await tokenStore.write(
  const AuthTokens(
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
  ),
);

final tokens = await tokenStore.read();
await tokenStore.clear();
```

### 保存普通偏好

```dart
final preferences = await AppPreferences.create();

await preferences.setOnboardingComplete(true);
await preferences.setSelectedPetId('pet-id');
await preferences.setPendingPlanTask(
  taskId: 'task-id',
  startedAt: DateTime.now().millisecondsSinceEpoch,
);
```

## 存储边界

- Access/Refresh Token 等敏感数据只能使用 `SecureTokenStore`。
- Onboarding 状态、所选宠物和待恢复计划任务等非敏感值可使用 `AppPreferences`。
- 不要把真实密钥、生产 URL 或用户敏感资料写入源码默认值。
- Release/CI 配置应通过 `--dart-define` 和 GitHub Variables/Secrets 注入。
- 当前包不提供离线数据库或通用缓存层；新增持久化机制需要单独设计生命周期与清理策略。

## 测试

```powershell
flutter test packages/mobile_core
```

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
