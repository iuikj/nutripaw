# Changelog

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/) 格式。

## [0.0.1] — 2026-06

### 新增
- 首个 NutriPaw monorepo 产品化版本，统一 `宠膳师 / NutriPaw` 命名。
- Tag 驱动的 Docker CD 与 Android APK 构建流程。

### 变更
- 前后端包名、部署镜像、Android 包名、MinIO bucket 和发布文档迁移到 `nutripaw` 命名。
- 版本基线重置为 `0.0.1`，后续发布从 `v0.0.1` 开始。

## [0.2.4] — 2026-05

### 新增
- AG-UI 适配层（`src/agent/v2/`），支持通过 CopilotKit 协议暴露 LangGraph agent
- AG-UI 流式端点 `/langgraph`，经 Nginx 反向代理
- `temp_plan` 持久化至 Redis，支持确认流程（confirm flow）
- PostgreSQL checkpoint 持久化支持（`langgraph-checkpoint-postgres`）

### 变更
- 版本号统一从 `pyproject.toml` 读取（`src/__version__.py`）
- AG-UI wrapper 精简：~230 行 → ~110 行（基于 `ag_ui_langgraph` + LangGraph 1.x 源码深挖）
- `ContextV2` 改为 Pydantic `BaseModel(extra='ignore')`，自动吞 `thread_id` 等系统字段
- 进度事件系统拆为 sync + async 双 API（`emit_*` / `aemit_*`）

### 修复
- `ag_ui_langgraph` 的 `inspect.signature` bug（override `get_stream_kwargs`）
- `graph.with_config()` 不继承 `recursion_limit` 的问题
- `OnToolEnd received non-ToolMessage` 假警报（模块级 logging filter）

## [0.2.3] — 2026-04

### 新增
- Docker 全栈本机部署（PG 17 + Redis + MinIO + API + Nginx）
- 部署脚本：`deploy.ps1` / `deploy.sh` + 数据迁移脚本 `migrate.ps1`
- GitHub Actions CD 工作流（tag 触发自动部署）
- Android APK 自动构建流程
- `BackgroundRunner` 依赖复制步骤
- 版本同步检查清单

### 变更
- PG 16 → 17（与本机版本对齐，避免 `pg_dump` 跨版本兼容问题）
- Dockerfile entrypoint 自动执行 alembic 迁移
- 部署文档重构，使用中文命名
- 模型提供商注册机制重构，优化导入性能
- Prompt 结构重排以提升缓存命中率
- 周计划生成流程重构，移除废弃工具

### 修复
- Dockerfile `--no-deps` 依赖安装 bug
- Alembic 迁移 FK 约束名硬编码（改用 `inspect` 按字段反查，幂等）
- Nginx location 优先级（`/api/` 加 `^~`，防止被静态资源正则劫持）
- 生产环境构建配置和数据库并发初始化
- 镜像拉取失败时的回退机制
- 体重记录唯一性约束移除
- 异步路径中的事件循环阻塞调用

## [0.2.2] — 2026-03

### 新增
- Agent v1：基于 LangGraph Send API 的 Map-Reduce 并行编排
- `CoordinationGuide` 模型（4 周差异化分配策略）
- `week_agent` 独立子图（4 个 week_agent 并行执行）
- `common/` 共享层，消除 v1 对 v0 的强耦合
- 进度事件体系：`stream_events.py`（19 种事件类型覆盖全生命周期）
- 流式进度中间件（多阶段进度跟踪）

### 变更
- API 流式输出改为 `astream(stream_mode=["custom", "updates"])`
- v0 原文件改为桥接 re-export（向后兼容）
- 餐食服务中的营养数据处理和餐名显示优化

### 修复
- 流式模式下 `astream` 后二次调用 `ainvoke` 导致图执行两次的 bug
- 流式响应中的 Pydantic 模型序列化问题

## [0.2.1] — 2026-02

### 新增
- FastAPI RESTful API 层（auth、verification、pets、plans、tasks、meals、calendar、analysis）
- JWT 双 Token 认证（Access 30min + Refresh 7d）
- 邮箱验证码系统（Redis 存储，6 位数字，可配置有效期/冷却/限制）
- PostgreSQL + Redis 数据库层
- Alembic 数据库迁移
- CORS、速率限制、GZip 压缩中间件
- MinIO 文件存储（宠物/用户头像）

## [0.2.0] — 2025-09 ~ 2026-01

### 新增
- LangGraph 多智能体系统初版（v0 串行架构）
- 4 智能体角色：主智能体、子智能体、写入智能体、结构化智能体
- 笔记系统（共享记忆机制）
- 工具集：`tavily_search`、`query_note`、`write_note`、`update_note`
- RAG 模块：Milvus 混合检索（dense + sparse + BM25）+ DashScope Rerank
- LangGraph Studio 调试支持
- 项目初始化，uv 包管理器，pyproject.toml

---

## 版本说明

版本号遵循 [Semantic Versioning](https://semver.org/lang/zh-CN/)：`MAJOR.MINOR.PATCH`

- **MAJOR (0.x)**: 毕业设计阶段，API 尚未稳定
- **MINOR**: 架构级变更（v0 → v1 并行架构、v2 AG-UI 集成）
- **PATCH**: 功能增量、bug 修复、文档更新
