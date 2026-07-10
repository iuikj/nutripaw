# 宠膳师 / NutriPaw

> 基于 LangGraph 多智能体的 AI 宠物膳食规划助手，覆盖宠物档案、营养计划生成、每日餐食执行、日历待办、体重趋势和食材管理。

[![React](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)](apps/web/README.md)
[![Flutter](https://img.shields.io/badge/Flutter-Android-02569B?logo=flutter)](apps/mobile/README.md)
[![FastAPI](https://img.shields.io/badge/FastAPI-Python%203.12+-009688?logo=fastapi)](services/api/README.md)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](deployment/README.md)

- 项目仓库：[github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 问题反馈：[GitHub Issues](https://github.com/iuikj/nutripaw/issues)
- 维护者：[github.com/2234514566](https://github.com/2234514566)
- 联系邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)

## 项目能力

- 宠物与用户：注册登录、邮箱验证码、宠物档案、头像、健康信息与过敏原。
- AI 膳食规划：通过 LangGraph、AG-UI 和 SSE 生成并实时展示个性化饮食计划。
- 日常执行：今日餐食、完成状态、日历、待办、计划应用与历史查询。
- 健康管理：体重记录、趋势分析、营养分析和食材筛选维护。
- 多端客户端：React Web/Capacitor Android 与 Flutter Android 客户端共享同一套 API。
- 可部署后端：FastAPI、PostgreSQL、Redis、MinIO、Nginx 与 Docker Compose。

## 系统架构

![NutriPaw 系统架构](docs/architecture/nutripaw-overview.svg)

架构图源文件：[docs/architecture/nutripaw-overview.mmd](docs/architecture/nutripaw-overview.mmd)

## 技术栈

| 层级 | 主要技术 |
| --- | --- |
| Web / Capacitor | React 19、Vite 7、React Router 7、Tailwind CSS 4、Capacitor 8、CopilotKit |
| Flutter Mobile | Flutter、Dart、Riverpod、go_router、Dio/Retrofit、Material 3 |
| API | Python 3.12+、FastAPI、SQLAlchemy Async、Alembic、Pydantic |
| AI / Streaming | LangGraph、LangChain、AG-UI、SSE、CopilotKit |
| Data | PostgreSQL 17、Redis 7、MinIO，RAG 模块可连接 Milvus |
| Delivery | Docker Compose、Nginx、GHCR、GitHub Actions |

## Monorepo 结构

| 路径 | 说明 | 文档 |
| --- | --- | --- |
| `apps/web` | React Web 与 Capacitor Android 客户端 | [Web README](apps/web/README.md) |
| `apps/mobile` | Flutter Android 客户端 | [Mobile README](apps/mobile/README.md) |
| `services/api` | FastAPI、LangGraph 与数据服务 | [API README](services/api/README.md) |
| `packages/mobile_api` | Flutter REST/SSE 客户端与 DTO | [mobile_api README](packages/mobile_api/README.md) |
| `packages/mobile_core` | Flutter 环境配置与本地存储 | [mobile_core README](packages/mobile_core/README.md) |
| `packages/mobile_design_system` | Flutter 主题、设计令牌与通用组件 | [Design System README](packages/mobile_design_system/README.md) |
| `deployment` | Compose、Nginx、部署与回滚脚本 | [Deployment README](deployment/README.md) |
| `.github/workflows` | Web/API CD、Capacitor APK、Flutter APK 工作流 | [Workflows](.github/workflows) |
| `.trellis` | 项目规范、任务和开发工作流 | [AGENTS.md](AGENTS.md) |

## 环境要求

按需要安装以下工具：

| 工具 | 建议/最低要求 | 用途 |
| --- | --- | --- |
| Node.js + npm | Node.js 24（与 Capacitor CI 一致） | Web 开发和根脚本 |
| Python + uv | Python 3.12+ | API 开发与测试 |
| Flutter + Dart | Flutter 3.44.2+、Dart 3.12.2+ | Flutter Android 客户端 |
| Java + Android SDK | Java 21 | Android APK 构建 |
| Docker Desktop / Docker Engine | 支持 Compose v2 | PostgreSQL、Redis 与全栈部署 |

只开发某一端时，无需安装其余端的完整工具链。

## 快速开始

### 1. 安装 Web 依赖

```powershell
npm ci
```

### 2. 启动本地基础设施

开发 Compose 默认启动 PostgreSQL 和 Redis：

```powershell
npm run compose:dev
```

开发 Compose 中 PostgreSQL 用户为 `nutripaw`、密码为 `postgres`。如果从 API 示例文件复制配置，请将本地 `DATABASE_URL` 对应调整为：

```env
DATABASE_URL=postgresql+asyncpg://nutripaw:postgres@localhost:5432/nutripaw
```

### 3. 启动 API

```powershell
Copy-Item services/api/.env.example services/api/.env
Set-Location services/api
uv sync
uv run alembic upgrade head
uv run python main.py
```

API 启动后可访问：

- 健康检查：`http://localhost:8000/health`
- Swagger UI：`http://localhost:8000/docs`
- REST API：`http://localhost:8000/api/v1`
- AG-UI：`http://localhost:8000/langgraph`

开始完整 AI 规划前，需要在 `services/api/.env` 中配置至少一个可用的 LLM Key，并按功能需要配置 Tavily、SMTP 或对象存储。

### 4. 启动 Web

在另一个 PowerShell 窗口中执行：

```powershell
Copy-Item apps/web/.env.development.local.example apps/web/.env.development.local
npm run web:dev
```

默认访问：`http://localhost:5173`。真实手机访问本机服务时，应将 API/AG-UI 地址改为电脑局域网 IP，不能使用手机自身的 `localhost`。

### 5. 启动 Flutter Android

```powershell
flutter pub get
Set-Location packages/mobile_api
dart run build_runner build
Set-Location ../../apps/mobile
Copy-Item .env.local.example .env.local
flutter run --dart-define-from-file=.env.local
```

Android Emulator 通过 `10.0.2.2` 访问宿主机，示例配置已经使用该地址。

## 常用命令

### 根目录脚本

| 命令 | 说明 |
| --- | --- |
| `npm run web:dev` | 启动 Vite 开发服务器 |
| `npm run web:build` | 构建生产 Web 静态资源 |
| `npm run web:lint` | 运行 Web ESLint；当前仓库仍有已知历史 lint 基线 |
| `npm run web:preview` | 预览 Web 生产构建 |
| `npm run api:dev` | 使用 uv 启动 API |
| `npm run api:test` | 运行 API pytest 测试 |
| `npm run api:health-test` | 运行 API 健康检查测试 |
| `npm run compose:dev` | 启动开发 PostgreSQL 与 Redis |
| `npm run compose:config` | 校验生产 Compose 配置 |
| `npm run compose:prod` | 从本地源码构建并启动生产全栈 |

### Flutter 检查

Flutter 命令在 Windows 上应串行运行：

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

## 环境变量与安全

请从已提交的模板创建本地配置，不要提交真实 `.env`、密钥、SMTP 授权码、Android keystore 或生产密码。

| 模块 | 模板 |
| --- | --- |
| Web | [`apps/web/.env.development.local.example`](apps/web/.env.development.local.example) |
| Flutter Mobile | [`apps/mobile/.env.local.example`](apps/mobile/.env.local.example) |
| API | [`services/api/.env.example`](services/api/.env.example) |
| Production | [`deployment/.env.prod.example`](deployment/.env.prod.example) |

Vite 的 `VITE_*` 变量在构建时写入静态资源；修改变量后必须重新执行 Web/Capacitor 构建。Flutter 发布值通过 `--dart-define` 或 `--dart-define-from-file` 注入。

## 测试与构建

### Web

```powershell
npm run web:build
npm run web:lint
```

### API

```powershell
Set-Location services/api
uv run python -m compileall -q src tests
uv run pytest --collect-only -q
uv run pytest tests/test_health.py -q
```

完整 API 测试可能依赖本地 PostgreSQL、Redis、MinIO 和较长的 Agent 执行时间，请根据测试范围准备对应服务。

### Android

- Capacitor Android：[apps/web/README.md](apps/web/README.md#capacitor-android)
- Flutter Android：[apps/mobile/README.md](apps/mobile/README.md#构建-apk)
- CI workflow：[`.github/workflows`](.github/workflows)

## 部署

生产 Compose 包含 Nginx、Web、API、PostgreSQL、Redis 和 MinIO：

```powershell
Copy-Item deployment/.env.prod.example deployment/.env.prod
npm run compose:config
npm run compose:prod
```

执行前必须修改 `deployment/.env.prod` 中所有 `CHANGE_ME` 和示例 Key。服务器部署、GHCR、运维与回滚流程详见 [deployment/README.md](deployment/README.md)。

## 文档导航

- [API 文档中心](services/api/docs/README.md)
- [API 开发指南](services/api/docs/DEVELOPMENT.md)
- [系统架构与 Agent 逻辑](services/api/docs/architecture/README.md)
- [SSE 事件参考](services/api/docs/reference/SSE_EVENTS.md)
- [部署运维指南](deployment/docs/OPERATIONS_GUIDE.md)
- [故障排查](deployment/docs/TROUBLESHOOTING.md)
- [APK 构建指南](deployment/docs/APK_BUILD_GUIDE.md)

## 贡献

欢迎通过 [Issues](https://github.com/iuikj/nutripaw/issues) 反馈问题或提交 Pull Request。修改代码前请阅读 [AGENTS.md](AGENTS.md) 和对应包的 `.trellis/spec/` 规范。

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者 GitHub：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
