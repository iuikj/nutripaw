# 完善项目 README 文档：设计

## 1. 文档边界

本任务统一维护以下第一方入口文档：

- `README.md`
- `apps/web/README.md`
- `apps/mobile/README.md`
- `services/api/README.md`
- `deployment/README.md`
- `packages/mobile_api/README.md`
- `packages/mobile_core/README.md`
- `packages/mobile_design_system/README.md`

字体许可说明、图标生成器说明、AG-UI WebView 专题说明、后端架构参考和部署运维手册保持原样，由上述 README 提供导航。

这些文件共享同一套项目事实和验收流程，因此不拆分子任务。

## 2. 信息架构

### 根 README

根 README 是新开发者和项目访问者的首要入口，按以下顺序组织：

1. 项目名称、定位、仓库/Issues/维护者入口
2. 核心能力
3. 系统架构图
4. 技术栈
5. Monorepo 目录结构与子文档链接
6. 环境要求
7. 快速开始：基础设施、API、Web、Flutter Mobile
8. 常用命令
9. 环境变量与安全提示
10. 测试、构建、部署和 CI/CD 入口
11. 文档导航、贡献与联系方式

### 子项目 README

每份子 README 采用紧凑结构：模块职责 → 功能/边界 → 环境或依赖 → 常用命令 → 关键目录/公开 API → 相关文档 → 返回根目录与联系方式。

- Web：React/Vite/Capacitor、环境变量、浏览器与 Capacitor Android 命令、主要功能目录。
- Flutter Mobile：Android 客户端、Dart define、工作区包、路由/状态/设计系统、分析测试与 APK 构建。
- API：FastAPI/LangGraph、REST 与 AG-UI 入口、依赖服务、安装迁移启动、测试、专题文档。
- Deployment：开发与生产 Compose、服务/端口、环境文件、GHCR/CD、运维与排障链接。
- mobile_api：Dio/Retrofit、统一响应、DTO/SSE、代码生成、使用示例。
- mobile_core：环境配置、Secure Storage、SharedPreferences、使用示例和安全边界。
- mobile_design_system：保留组件目录和 Preview 内容，补充工作区命令、导航与维护信息。

## 3. 事实来源

- 根脚本与工作区：`package.json`、`pubspec.yaml`
- Web：`apps/web/package.json`、Vite env examples、`src/App.jsx`、Web Trellis spec
- Mobile：`apps/mobile/pubspec.yaml`、`.env.local.example`、`lib/main.dart`、Mobile Trellis spec
- Shared Dart packages：各包 `pubspec.yaml`、公开 barrel exports 与核心实现
- API：`services/api/pyproject.toml`、`.env.example`、路由/文档、API Trellis spec
- Deployment：Compose 文件、生产 env example、部署脚本和 GitHub Actions workflows

README 不声明未由这些来源确认的兼容性、测试通过状态或生产可用性。

## 4. 架构图

使用 Mermaid flowchart 表达：

- React Web / Capacitor Android 与 Flutter Android 客户端
- Nginx 对外入口和 Web 静态资源
- FastAPI REST `/api/v1` 与 AG-UI `/langgraph`
- LangGraph 多智能体
- PostgreSQL、Redis、MinIO
- LLM 与搜索服务

图源保存为 `docs/architecture/nutripaw-overview.mmd`，导出为 `docs/architecture/nutripaw-overview.svg`，根 README 引用 SVG，并提供源文件链接。导出前必须通过 Mermaid 验证。

## 5. 一致性与兼容性

- 相对链接从各 README 所在目录计算，禁止使用本地绝对路径。
- 项目仓库统一为 `https://github.com/iuikj/nutripaw`。
- Issues 统一为 `https://github.com/iuikj/nutripaw/issues`。
- 维护者邮箱统一为 `2234514566@qq.com`。
- 维护者个人主页统一为 `https://github.com/2234514566`。
- 示例环境变量只使用仓库已提交的 `.example` 文件，不复制真实 `.env`。
- 对已知验证限制使用中性表述，不把未运行的全量测试写成已通过。

## 6. 风险与回滚

- 风险：README 命令与配置漂移。缓解：所有命令逐项反查脚本和配置。
- 风险：相对链接失效。缓解：自动扫描 Markdown 链接并检查目标存在。
- 风险：架构图语法或渲染失败。缓解：使用 Mermaid CLI，缺失时使用 Kroki 验证和导出。
- 风险：覆盖专题文档的细节并产生重复。缓解：README 只给概要和导航。
- 回滚：变更仅涉及 Markdown 和架构图资源，可按文件恢复，不涉及运行时迁移。
