# 开发指南

> 宠膳师 / NutriPaw 后端 — 开发环境搭建、测试、数据库迁移与编码规范

---

## 目录

1. [环境搭建](#环境搭建)
2. [项目结构](#项目结构)
3. [日常开发](#日常开发)
4. [测试](#测试)
5. [数据库迁移](#数据库迁移)
6. [编码规范](#编码规范)
7. [调试技巧](#调试技巧)
8. [常见问题](#常见问题)

---

## 环境搭建

### 前置条件

| 依赖 | 版本 | 说明 |
|------|------|------|
| Python | 3.12+ | 项目指定最低版本 |
| PostgreSQL | 17 | 数据库 |
| Redis | 7+ | 缓存 / 验证码存储 |
| Docker | 24+ | 可选，用于本地基础设施 |

### 1. 克隆并安装依赖

```bash
cd services/api

# 创建虚拟环境（推荐 uv）
uv venv
source .venv/bin/activate  # Linux/Mac
# .venv\Scripts\activate   # Windows

# 安装依赖
uv pip install -e .
```

### 2. 配置环境变量

```bash
cp .env.example .env
```

必填项：

| 变量 | 用途 | 获取方式 |
|------|------|----------|
| `DASHSCOPE_API_KEY` | 主 LLM（阿里云 DashScope） | [DashScope 控制台](https://dashscope.console.aliyun.com/) |
| `TAVILIY_API_KEY` | 互联网搜索 | [Tavily](https://tavily.com/) |
| `DATABASE_URL` | PostgreSQL 连接 | `postgresql+asyncpg://nutripaw:nutripaw@localhost:5432/nutripaw` |
| `REDIS_URL` | Redis 连接 | `redis://localhost:6379/0` |
| `JWT_SECRET_KEY` | JWT 签名 | `python -c "import secrets; print(secrets.token_urlsafe(32))"` |

可选 LLM 提供商：`DEEPSEEK_API_KEY`、`ZAI_API_KEY`、`MOONSHOT_API_KEY`、`SILICONFLOW_API_KEY`

### 3. 启动基础设施

```bash
# 从 monorepo 根目录启动 PostgreSQL + Redis
cd ../..
npm run compose:dev
cd services/api

# 运行数据库迁移
alembic upgrade head
```

### 4. 启动开发服务器

```bash
python main.py
# 或
uvicorn src.api.main:app --reload --host 0.0.0.0 --port 8000
```

访问：
- API 文档：http://localhost:8000/docs
- ReDoc：http://localhost:8000/redoc
- 健康检查：http://localhost:8000/health

---

## 项目结构

```
services/api/
├── src/
│   ├── agent/                    # LangGraph 多智能体核心
│   │   ├── common/               #   v0/v1/v2 共享层
│   │   ├── v0/                   #   V0 串行架构（备用）
│   │   ├── v1/                   #   V1 Map-Reduce 并行架构（参考 / 回退）
│   │   └── v2/                   #   V2 CopilotKit/AG-UI 集成（当前默认）
│   ├── api/                      # FastAPI 应用层
│   │   ├── routes/               #   路由（auth/plans/tasks/pets/meals/calendar/analysis）
│   │   ├── services/             #   业务服务
│   │   ├── middleware/           #   中间件（auth/logging/rate_limit/exception）
│   │   ├── domain/               #   领域层
│   │   └── infrastructure/       #   基础设施层
│   ├── db/                       # 数据库模型 + 会话管理
│   ├── rag/                      # RAG 知识库检索
│   └── utils/                    # 通用工具
├── tests/                        # 测试（pytest + pytest-asyncio）
├── alembic/                      # 数据库迁移
│   └── versions/                 #   迁移文件
├── scripts/                      # 数据导入 / 批处理脚本
├── pyproject.toml                # 项目元数据与依赖
├── langgraph.json                # LangGraph 图注册
└── main.py                       # 项目入口
```

**关键文件速查：**

| 要做什么 | 改哪里 |
|----------|--------|
| 改 Agent 图拓扑 | `src/agent/v1/graph.py` |
| 改 Agent 节点逻辑 | `src/agent/v1/node.py` |
| 改数据模型 | `src/agent/v1/models.py` 或 `src/agent/common/utils/struct.py` |
| 改提示词 | `src/agent/v1/prompts/prompt.py` |
| 改周计划子代理 | `src/agent/v1/week_agent/` |
| 加 API 端点 | `src/api/routes/` + `src/api/services/` |
| 改数据库模型 | `src/db/models.py` → 生成 alembic 迁移 |
| 改认证逻辑 | `src/api/services/auth_service.py` |

---

## 日常开发

### 典型开发循环

```bash
# 1. 从 monorepo 根目录启动基础设施
cd ../..
npm run compose:dev
cd services/api

# 2. 确保数据库处于最新版本
alembic upgrade head

# 3. 启动开发服务器（热重载）
uvicorn src.api.main:app --reload --host 0.0.0.0 --port 8000

# 4. 编写/修改代码...

# 5. 运行测试
pytest

# 6. 如果改了数据库模型，生成迁移
alembic revision --autogenerate -m "描述变更"
```

### 使用 LangGraph Studio（可视化调试）

```bash
langgraph dev
```

本项目的 `langgraph.json` 注册了多个图：
- `nutripaw_v0`：v0 串行架构（参考）
- `nutripaw_v1`：v1 Map-Reduce 并行架构（参考 / 回退）
- `nutripaw_v2`：v2 当前默认业务图
- `week_agent` / `plan_agent`：v2 子图调试入口

当前 FastAPI 运行时会把 V2 图以 `v2agent` 暴露到 `/langgraph`，前端 AG-UI 默认也连接 `v2agent`。

### 模型配置

v1 默认使用 DashScope：
- **规划 / 周计划 / 报告**：`dashscope:qwen3.5-plus`（强推理）
- **写入 / 摘要**：`dashscope:qwen-flash`（快速格式化）

修改模型在 `src/agent/v1/utils/context.py` 的 `ContextV1` 中配置。

---

## 测试

### 运行测试

```bash
# 全部测试（含覆盖率）
pytest

# 仅运行，不生成覆盖率
pytest --no-cov

# 单个测试文件
pytest tests/test_auth.py -v

# 按标记筛选
pytest -m unit              # 仅单元测试
pytest -m "not slow"        # 跳过慢速测试
pytest -m integration       # 仅集成测试

# 覆盖率 HTML 报告
pytest --cov=src/api --cov=src/db --cov-report=html
```

### 测试标记

| 标记 | 用途 | 示例 |
|------|------|------|
| `@pytest.mark.asyncio` | 异步测试 | 所有 API + DB 测试 |
| `@pytest.mark.slow` | 耗时测试 | Agent 图执行测试 |
| `@pytest.mark.integration` | 集成测试 | 端到端流程测试 |
| `@pytest.mark.unit` | 单元测试 | 纯函数测试 |

### 测试文件组织

```
tests/
├── conftest.py                         # 共享 fixtures（DB、client、auth headers）
├── test_auth.py                        # 注册 / 登录 / Token 刷新
├── test_health.py                      # 健康检查端点
├── test_pets.py                        # 宠物 CRUD
├── test_meals.py                       # 餐食记录
├── test_tasks.py                       # 任务管理
├── test_services.py                    # 业务服务层
├── test_weights.py                     # 体重记录
├── test_plan_service_agent_selection.py # Agent 版本选择
├── test_agui_agent.py                  # AG-UI 适配层
├── test_ingredient_filters.py          # 食材筛选
└── test_progress_middleware.py         # 进度中间件
```

**覆盖率要求**：`src/api` 和 `src/db` ≥ 80%（配置于 `pytest.ini`）

---

## 数据库迁移

### 迁移工作流

```bash
# 1. 修改 SQLAlchemy 模型（src/db/models.py）

# 2. 生成迁移脚本
# Windows PowerShell:
$env:PYTHONUTF8='1'; uv run alembic revision --autogenerate -m "描述变更"
# Linux/Mac:
uv run alembic revision --autogenerate -m "描述变更"

# 3. 检查生成的迁移文件（alembic/versions/xxxx_描述变更.py）

# 4. 应用迁移
uv run alembic upgrade head

# 5. 如需回滚
uv run alembic downgrade -1
```

### 注意事项

- **Windows 编码**：必须设置 `PYTHONUTF8=1`，否则中文注释可能导致迁移生成失败
- **外键表顺序**：创建涉及外键的迁移时，被引用表必须先行创建
- **约束名**：不要硬编码 FK 约束名，使用 `inspect` 按字段反查（幂等迁移）
- **迁移文件命名**：Alembic 自动以时间戳前缀命名（`YYYYMMDD_HHMM_rev_slug`）

### 当前迁移版本

| 版本 | 内容 |
|------|------|
| `001_initial` | users, tasks, diet_plans, refresh_tokens |
| `002_add_pets_and_meals` | pets, meal_records, 用户扩展字段 |

---

## 编码规范

### Python 风格

- 遵循 PEP 8，使用 `uv run ruff` 进行检查（如有配置）
- 优先使用 `async/await`（项目全面异步化）
- Pydantic 模型用于数据结构，SQLAlchemy 模型用于持久化
- 类型注解：关键函数签名使用 type hints

### 命名约定

| 类型 | 规范 | 示例 |
|------|------|------|
| 文件名 | 小写下划线 | `plan_service.py` |
| 类名 | PascalCase | `PlanService`, `PetInformation` |
| 函数/变量 | 小写下划线 | `get_pet_by_id`, `user_email` |
| 常量 | 大写下划线 | `JWT_ALGORITHM` |

### Agent 开发规范

1. **流式模式**：`astream` 完成后**绝对不能**再调用 `ainvoke`，否则图被执行两次
2. **进度事件**：async graph node 使用 `await aemit_*`，sync node 使用 `emit_*`
3. **子图 custom 事件**：自动冒泡到顶层 `astream` 消费者，无需手动转发
4. **新增 Agent 版本**：在 `langgraph.json` 中注册新图名
5. **共享代码**：优先放入 `src/agent/common/`，避免 v0/v1/v2 间复制粘贴

### 注意事项

- `structrue_agent/` 目录名有拼写错误（少了个 c），**不要重命名**
- `strtuct.py` 在 `src/utils/` 下有拼写错误，**不要重命名**
- Windows 下路径使用正斜杠 `/` 或转义反斜杠

---

## 调试技巧

### API 调试

```bash
# 使用 Swagger UI 交互式调试
# http://localhost:8000/docs

# 使用 curl 测试端点
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username": "test", "password": "test123"}'

# 查看 OpenAPI Schema
curl http://localhost:8000/openapi.json | python -m json.tool
```

### Agent 调试

```bash
# LangGraph Studio 可视化调试（推荐）
langgraph dev

# 查看图结构
python -c "
from src.agent.v1.graph import graph
print(graph.get_graph().draw_ascii())
"
```

### 数据库调试

```bash
# 连接开发数据库
psql -h localhost -U nutripaw -d nutripaw

# 查看当前迁移版本
alembic current

# 查看迁移历史
alembic history
```

---

## 常见问题

### Q1: Windows 下运行 alembic 报编码错误

```powershell
$env:PYTHONUTF8='1'; uv run alembic upgrade head
```

### Q2: `langgraph dev` 启动失败

检查 `langgraph.json` 中的依赖路径是否正确，确保 `.venv` 已激活。

### Q3: 测试数据库连接失败

`conftest.py` 默认使用 SQLite 内存数据库进行测试，不依赖外部 PostgreSQL。如果特定测试需要真实 PG，检查 `DATABASE_URL` 环境变量。

### Q4: SSE 流式输出无响应

检查：
1. Nginx 是否配置了 `proxy_buffering off;`
2. 前端 EventSource 是否正确处理了重连
3. 任务状态是否在数据库中正常更新

### Q5: Agent 生成结果不符合预期

检查顺序：
1. 提示词（`src/agent/v1/prompts/prompt.py`）是否清晰
2. `CoordinationGuide` 的 4 周分配是否合理
3. `week_agent` 的搜索和生成日志
4. 结构化解析是否有重试记录

---

## 相关资源

- [系统架构](architecture/README.md)
- [Agent 业务逻辑](architecture/AGENT_BUSINESS_LOGIC.md)
- [部署文档](../../../deployment/README.md)
- [根级 AGENTS.md](../../../AGENTS.md) 与 [后端 Trellis spec](../../../.trellis/spec/api/backend/index.md)
