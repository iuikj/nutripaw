# NutriPaw Mobile Design System

NutriPaw Flutter Android 客户端的共享设计系统，集中维护颜色、主题、交互原语、加载状态和业务级组件。

- [返回项目根 README](../../README.md)
- [Flutter Mobile README](../../apps/mobile/README.md)
- [项目仓库](https://github.com/iuikj/nutripaw)

## 设计目标

- 为 Flutter 页面提供统一的 Material 3 主题和产品设计令牌。
- 复用表单、弹层、菜单、Toast、Picker、Skeleton 等高频交互。
- 通过组件目录记录 Web 视觉来源、Flutter 实现状态和有意差异。
- 同时支持运行时 `/design-system` 页面与 Flutter Widget Previewer。

## 组件类别

### 基础与主题

- `NutriPawTheme`、`NutriPawColors`
- `NutriButton`、`NutriCard`
- `NutriMarkdown`

### Overlay 与反馈

- `NutriSheet` / `showNutriSheet`
- `NutriToastHost` / `NutriToast`
- `NutriConfirmDialog`
- `NutriActionMenuButton` / `NutriActionList`

### 表单与选择

- `NutriField`、`NutriTextField`、`NutriTextarea`
- `NutriSelect`、`NutriOtpField`
- `showNutriDatePicker`、`showNutriNumberPicker`、`showNutriWeightPicker`
- `NutriTagSelect`、`NutriChipInput`

### 状态与布局

- `NutriSkeleton`、`NutriSkeletonText`、`NutriAvatarRowSkeleton`
- `NutriLoadingSpinner`
- `NutriMetricCard`、`NutriProgressBar`、`NutriProgressRing`
- `NutriListRow`、`NutriInlineAlert`、`NutriStepIndicator`
- `NutriDisclosure`

### 产品组件

- `NutriPetAvatar`、`NutriPetCard`、`showNutriPetSelectorSheet`
- `NutriMealCard`
- `NutriIngredientCard`、`NutriIngredientFilterBar`
- `showNutriWeightRecordSheet`
- `showNutriPlanMealDetailSheet`

完整公开入口见 [`lib/mobile_design_system.dart`](lib/mobile_design_system.dart)。组件来源和实现状态记录在 `NutriPrimitiveCatalog` 与 `NutriSharedComponentCatalog` 中。

## 使用方式

该包通过 Flutter workspace 被 `apps/mobile` 引用：

```dart
import 'package:mobile_design_system/mobile_design_system.dart';

MaterialApp(
  theme: NutriPawTheme.light(),
  darkTheme: NutriPawTheme.dark(),
  builder: (context, child) {
    return NutriToastHost(
      child: child ?? const SizedBox.shrink(),
    );
  },
  home: Builder(
    builder: (context) {
      return NutriButton(
        onPressed: () {
          NutriToast.show(
            context,
            '保存成功',
            variant: NutriToastVariant.success,
          );
        },
        child: const Text('保存'),
      );
    },
  ),
);
```

生产应用会在 App 层向 `NutriPawTheme` 传入 CJK 字体，以保证 Android 中文渲染一致。

## Widget Preview

```powershell
Set-Location packages/mobile_design_system
flutter widget-preview start
```

Preview target 应通过 `NutriPreviewApp`、`nutriPreviewWrapper` 和 `nutriPreviewTheme` 获取 NutriPaw 主题与稳定移动端宽度。

不要在 Widget Previewer 中直接运行依赖原生插件、WebView、安全存储或真实网络的组件。

## 检查

从仓库根目录执行：

```powershell
flutter analyze
flutter test packages/mobile_design_system
```

新增或修改共享组件时，应添加/更新 Widget Test，并在 Preview 或 `/design-system` 页面中人工复核主要状态。

## License

详见 [LICENSE](LICENSE)。更新记录见 [CHANGELOG.md](CHANGELOG.md)。

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
