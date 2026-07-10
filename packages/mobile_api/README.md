# NutriPaw mobile_api

NutriPaw Flutter 客户端的 API 访问包，封装 Dio、Retrofit、统一响应协议、业务模型、文件上传和计划 SSE 流。

- [返回项目根 README](../../README.md)
- [Flutter Mobile README](../../apps/mobile/README.md)
- [API README](../../services/api/README.md)

## 能力

- `DioFactory`：根据 `MobileEnvironment` 创建 Dio，并自动附加 Bearer Token。
- `NutriPawRestClient`：Retrofit 声明式 REST client。
- `NutriPawApiClient`：面向 Flutter 页面/ViewModel 的高层业务 API。
- `ApiEnvelope<T>`：解析后端统一响应结构和错误码。
- 业务模型：用户、宠物、餐食、日历、待办、计划、食材和体重记录。
- SSE：创建/恢复计划流并逐条解析 `data:` 事件。
- 文件上传：用户头像与宠物头像。
- AG-UI handoff DTO：Flutter 与 WebView 详细规划流程的数据载体。

## 依赖关系

```text
apps/mobile
    └── mobile_api
            └── mobile_core
```

该包是 monorepo 内部包，`publish_to: none`，通过 Flutter workspace 使用。

## 安装与代码生成

从仓库根目录执行：

```powershell
flutter pub get
Set-Location packages/mobile_api
dart run build_runner build
```

以下文件由生成器维护，不要手工编辑：

- `*.g.dart`
- `*.freezed.dart`

修改 Retrofit 接口、Freezed 模型或 JSON 字段后，应重新运行代码生成并检查 diff。

## 基本用法

```dart
import 'package:mobile_api/mobile_api.dart';
import 'package:mobile_core/mobile_core.dart';

Future<NutriPawApiClient> createApiClient() async {
  final environment = await MobileEnvironment.load();
  const tokenStore = SecureTokenStore();
  final dio = DioFactory(
    environment: environment,
    tokenStore: tokenStore,
  ).create();

  return NutriPawApiClient(
    NutriPawRestClient(dio),
    streamingDio: dio,
  );
}
```

调用业务 API：

```dart
final api = await createApiClient();
final pets = await api.listPets();

if (pets.isNotEmpty) {
  final meals = await api.getTodayMeals(pets.first.id);
  print(meals);
}
```

消费计划 SSE：

```dart
await for (final event in api.createPlanStream(payload)) {
  print(event);
}
```

## 公开入口

`lib/mobile_api.dart` 导出：

| API | 用途 |
| --- | --- |
| `ApiEnvelope` / `ApiEnvelopeException` | 统一响应与业务错误 |
| `DioFactory` | Dio 配置与鉴权拦截器 |
| `NutriPawRestClient` | Retrofit REST 定义 |
| `NutriPawApiClient` | 高层业务 client 与 SSE |
| `main_tab_models.dart` | 主页面业务模型 |
| `TaskStatusDto` | 计划任务状态 |
| `AguiPlanPayload` | AG-UI 计划 handoff 数据 |

## 测试

```powershell
flutter test packages/mobile_api
```

相关测试覆盖统一响应解析、食材模型和生成 DTO。更改 API 契约时，还应核对：

- [后端错误码](../../services/api/docs/reference/ERROR_CODES.md)
- [SSE 事件](../../services/api/docs/reference/SSE_EVENTS.md)
- [混合架构](../../services/api/docs/reference/HYBRID_ARCHITECTURE.md)

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
