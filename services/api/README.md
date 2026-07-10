# 宠膳师 / NutriPaw API

基于 FastAPI 与 LangGraph 的 AI 宠物膳食规划服务，提供 REST API、AG-UI、多智能体计划生成、SSE 流式进度、认证和数据持久化能力。

[![Python](https://img.shields.io/badge/Python-3.12+-3776AB?logo=python&logoColor=white)](pyproject.toml)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-009688?logo=fastapi)](https://fastapi.tiangolo.com/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

- [返回项目根 README](../../README.md)
- [API 文档中心](docs/README.md)
- [项目仓库](https://github.com/iuikj/nutripaw)
- [问题反馈](https://github.com/iuikj/nutripaw/issues)

## 核心能力

- JWT Access/Refresh Token、邮箱验证码、用户资料与头像
- 宠物档案、健康信息、过敏原和体重记录
- LangGraph 多智能体膳食计划生成与任务管理
- REST `/api/v1`、SSE 流式计划和 AG-UI `/langgraph`
- 餐食、日历、待办、食材、计划和营养分析 API
- PostgreSQL 持久化、Redis 状态/缓存、MinIO 对象存储
- CORS、限流、结构化错误、日志与健康检查

## 技术栈

| 领域 | 技术 |
| --- | --- |
| Web API | FastAPI、Uvicorn、Pydantic |
| Persistence | SQLAlchemy Async、Alembic、PostgreSQL 17 |
| Cache / Task | Redis 7 |
| Object Storage | MinIO |
| Agent | LangGraph、LangChain、Deep Agents |
| Streaming | SSE、AG-UI、CopilotKit |
| RAG | Milvus integration |
| Tooling | uv、pytest、pytest-asyncio |

## 服务入口

本地默认端口为 `8000`：

| 地址 | 说明 |
| --- | --- |
| `http://localhost:8000/health` | 健康检查 |
| `http://localhost:8000/docs` | Swagger UI |
| `http://localhost:8000/redoc` | ReDoc |
| `http://localhost:8000/openapi.json` | OpenAPI Schema |
| `http://localhost:8000/api/v1` | REST API 前缀 |
| `http://localhost:8000/langgraph` | AG-UI / LangGraph 入口 |

## 快速开始

### 1. 启动 PostgreSQL 与 Redis

从 monorepo 根目录执行：

```powershell
npm run compose:dev
```

开发 Compose 创建：

- PostgreSQL：`localhost:5432`，用户 `nutripaw`，密码 `postgres`，数据库 `nutripaw`
- Redis：`localhost:6379`

### 2. 配置 API

```powershell
Copy-Item services/api/.env.example services/api/.env
```

使用开发 Compose 时，将 `.env` 中的数据库连接调整为：

```env
DATABASE_URL=postgresql+asyncpg://nutripaw:postgres@localhost:5432/nutripaw
```

常用环境变量：

| 变量 | 必需性 | 说明 |
| --- | --- | --- |
| `DASHSCOPE_API_KEY` | AI 规划必需 | 默认主模型凭证 |
| `TAVILIY_API_KEY` | 搜索功能必需 | Tavily 搜索凭证；变量名以代码中的拼写为准 |
| `DATABASE_URL` | 必需 | PostgreSQL asyncpg URL |
| `REDIS_URL` | 必需 | Redis URL |
| `JWT_SECRET_KEY` | 必需 | JWT 签名密钥，生产环境必须随机生成 |
| `SECRET_KEY` | 必需 | 应用安全密钥 |
| `SMTP_*` | 可选 | 邮箱验证码；未配置时按当前服务逻辑处理 |
| `DEEPSEEK_API_KEY` / `ZAI_API_KEY` / `SILICONFLOW_API_KEY` / `MOONSHOT_API_KEY` | 可选 | 备用模型提供商 |

完整模板见 [`.env.example`](.env.example)。不得提交真实 `.env` 或 API Key。

### 3. 安装、迁移与启动

```powershell
Set-Location services/api
uv sync
uv run alembic upgrade head
uv run python main.py
```

也可以直接启动 Uvicorn：

```powershell
uv run uvicorn src.api.main:app --reload --host 0.0.0.0 --port 8000
```

头像上传等对象存储功能还需要可用的 MinIO。生产 Compose 会启动 MinIO；纯开发 Compose 只包含 PostgreSQL 与 Redis。

## 项目结构

```text
services/api/
├── src/
│   ├── agent/              # LangGraph v0/v1/v2 与共享 Agent 逻辑
│   ├── api/                # FastAPI app、routes、services、middleware
│   ├── db/                 # SQLAlchemy、session 与 Redis
│   ├── rag/                # RAG / Milvus integration
│   └── utils/              # 通用工具
├── tests/                  # pytest 测试
├── docs/                   # 开发、架构与协议参考
├── alembic/                # 数据库迁移
├── scripts/                # 版本、导入与批处理脚本
├── pyproject.toml          # Python 依赖与项目元数据
├── uv.lock                 # uv 锁文件
├── langgraph.json          # LangGraph 图注册
└── main.py                 # API 启动入口
```

当前默认业务图为 V2，并以 Agent 名称 `v2agent` 暴露给 Web/Flutter AG-UI 客户端。

## 数据库迁移

```powershell
Set-Location services/api
$env:PYTHONUTF8='1'
uv run alembic current
uv run alembic upgrade head
```

生成新迁移：

```powershell
$env:PYTHONUTF8='1'
uv run alembic revision --autogenerate -m "describe_change"
```

提交前应人工检查生成的迁移文件。

## 测试

基础验证：

```powershell
Set-Location services/api
uv run python -m compileall -q src tests
uv run pytest --collect-only -q
uv run pytest tests/test_health.py -q
```

按领域运行：

```powershell
uv run pytest tests/test_auth.py -q
uv run pytest tests/test_pets.py -q
uv run pytest tests/test_meals.py -q
uv run pytest tests/test_plan_service_agent_selection.py -q
```

完整测试可能依赖 PostgreSQL、Redis、MinIO 与耗时 Agent 场景；只有实际运行完成后才能声明全量测试通过。

## 文档

| 文档 | 内容 |
| --- | --- |
| [文档中心](docs/README.md) | 后端文档导航 |
| [开发指南](docs/DEVELOPMENT.md) | 环境、测试、迁移和调试 |
| [系统架构](docs/architecture/README.md) | 分层架构与数据流 |
| [Agent 业务逻辑](docs/architecture/AGENT_BUSINESS_LOGIC.md) | 多智能体角色与状态 |
| [错误码](docs/reference/ERROR_CODES.md) | API 错误协议 |
| [SSE 事件](docs/reference/SSE_EVENTS.md) | 流式事件格式 |
| [混合架构](docs/reference/HYBRID_ARCHITECTURE.md) | SSE、数据库与重连 |
| [部署说明](../../deployment/README.md) | Compose、Nginx 与 CD |

## License

API 模块使用 MIT License，详见 [LICENSE](LICENSE)。更新记录见 [CHANGELOG.md](CHANGELOG.md)。

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
