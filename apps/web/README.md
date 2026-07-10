# NutriPaw Web / Capacitor

NutriPaw 的 React 前端，同时作为浏览器 Web 应用和 Capacitor Android 客户端的 WebView 内容源。

- [返回项目根 README](../../README.md)
- [项目仓库](https://github.com/iuikj/nutripaw)
- [问题反馈](https://github.com/iuikj/nutripaw/issues)

## 功能范围

- 用户注册、登录与受限内容预览
- 宠物建档、资料编辑、头像与体重趋势
- 饮食计划创建、AG-UI 详细生成过程和计划结果
- 今日餐食、日历、待办、食谱与食材管理
- Capacitor 相机、文件、日历、通知、后台任务等原生能力

## 技术栈

- React 19、React Router 7、Vite 7
- Tailwind CSS 4、Base UI、shadcn 风格组件
- Axios、CopilotKit、AG-UI、SSE
- Framer Motion、GSAP、Recharts
- Capacitor 8 / Android

## 环境配置

本地开发推荐复制机器级覆盖文件：

```powershell
Copy-Item apps/web/.env.development.local.example apps/web/.env.development.local
```

| 变量 | 用途 | 本地示例 |
| --- | --- | --- |
| `VITE_API_BASE_URL` | REST API 根路径，必须包含 `/api/v1` | `http://localhost:8000/api/v1` |
| `VITE_ENABLE_SSE` | 是否启用流式行为 | `true` |
| `VITE_RECONNECT_DELAY` | 重连等待毫秒数 | `3000` |
| `VITE_AGUI_BASE_URL` | AG-UI 主机根地址，不包含 `/api/v1` | `http://localhost:8000` |
| `VITE_AGUI_AGENT_NAME` | AG-UI Agent 名称 | `v2agent` |

浏览器本地开发可以使用 `localhost`。真实手机或局域网设备需要使用电脑 LAN IP，例如 `http://192.168.1.23:8000`。

Vite 会在构建时编译 `VITE_*` 值。修改环境变量后，需要重新构建 Web 或重新执行 Capacitor sync。

## 开发与构建

从 monorepo 根目录执行：

```powershell
npm ci
npm run web:dev
```

| 根命令 | 说明 |
| --- | --- |
| `npm run web:dev` | 启动开发服务器 |
| `npm run web:build` | 生产构建 |
| `npm run web:lint` | ESLint 检查 |
| `npm run web:preview` | 预览生产构建 |

也可在 `apps/web` 内执行原始脚本：

| 命令 | 说明 |
| --- | --- |
| `npm run dev` / `npm run dev:local` | Development mode |
| `npm run build` / `npm run build:prod` | Production mode 构建 |
| `npm run build:local` | 使用 development mode 与本地覆盖构建 |
| `npm run mobile:build` | 生产 Web 构建并执行 `cap sync` |
| `npm run mobile:build:local` | 本地 development 构建并执行 `cap sync` |
| `npm run cap:android` | 在 Android Studio 中打开项目 |

## Capacitor Android

Capacitor 客户端位于 `apps/web/android`，与 [Flutter Android 客户端](../mobile/README.md) 是两套独立实现。

### 本地 Debug APK

```powershell
npm --workspace apps/web run mobile:build:local
Set-Location apps/web/android
.\gradlew.bat assembleDebug
```

### Production-like APK

```powershell
npm --workspace apps/web run mobile:build
Set-Location apps/web/android
.\gradlew.bat assembleRelease
```

- Release application id：`com.nutripaw.app`
- Local debug application id：`com.nutripaw.app.dev`
- Debug launcher label：`宠膳师 Dev`

Debug 与 Release 可以并存安装。正式签名材料只应来自 GitHub Secrets，不得提交到仓库。

## 目录速查

| 路径 | 职责 |
| --- | --- |
| `src/pages` | 路由级页面 |
| `src/components` | 业务组件与共享 UI |
| `src/components/agui-plan` | AG-UI 生成过程组件 |
| `src/context` | 用户、宠物、餐食与计划状态 Provider |
| `src/hooks` | 数据、原生能力与 AG-UI hooks |
| `src/api` | REST API client 和类型 |
| `src/mock` | Mock 数据与处理器 |
| `src/utils` | 存储、事件展示、图标与导出工具 |
| `android` | Capacitor Android 工程 |

## CI / Release

- [Build Android APK](../../.github/workflows/build-android.yml)：构建 Capacitor Debug/Release APK。
- [CD Production](../../.github/workflows/cd-production.yml)：构建并发布 Web/API 容器镜像。

Hosted 构建会通过 GitHub Variables/Secrets 注入完整的 `VITE_*` 编译期变量。

## 质量检查

```powershell
npm run web:build
npm run web:lint
```

当前项目仍存在一组历史 ESLint 基线问题；README 或其他非源码任务不应把这些历史问题误报为新增回归。

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
