# 宠膳师 / NutriPaw API

> 基于 LangGraph 多智能体架构的 AI 宠物膳食规划服务，提供 RESTful API 和流式输出支持。

[![Python](https://img.shields.io/badge/python-3.12-blue.svg)](https://www.python.org/downloads/release/python-3120/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-green.svg)](https://fastapi.tiangolo.com/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

---

## version : 0.0.1

## ✨ 功能特性

### 核心功能
- 🐾 **Map-Reduce 并行智能体**: 基于 LangGraph Send API 的多智能体并行架构（研究 → 四周并行生成 → 结构化汇总）
- 📊 **异步任务处理**: 支持长时间运行的饮食计划生成任务
- 📡 **流式输出**: SSE 实时推送智能体执行过程（19 种进度事件）
- 🔄 **断线重连**: SSE + 数据库混合架构，连接断开自动恢复
- 🔐 **JWT 认证**: 完整的用户注册、登录、Token 刷新、邮箱验证码机制
- 📈 **任务管理**: 任务状态跟踪、进度查询、取消任务
- 📝 **数据持久化**: PostgreSQL + Redis + MinIO（文件存储）
- 🛡️ **安全防护**: 速率限制、CORS、GZip 压缩

### API 功能
- ✅ 用户注册/登录（含邮箱验证码）
- ✅ 宠物管理（CRUD、头像上传）
- ✅ 饮食计划 SSE 流式生成
- ✅ 计划列表/详情/删除
- ✅ 任务状态/结果/取消
- ✅ 餐食记录（今日、完成标记、历史）
- ✅ 日历视图（月度/周度）
- ✅ 营养分析

---

## 🚀 快速开始

### 环境要求

- Python 3.12+
- PostgreSQL 17
- Redis 7+
- Docker & Docker Compose（可选）

### 安装依赖

```bash
# 使用 uv 安装依赖（推荐）
uv pip install -e .

# 或使用 pip
pip install -e .
```

### 环境变量配置

```bash
# 复制环境变量模板
cp .env.example .env

# 编辑 .env，必填项：
#   DASHSCOPE_API_KEY  - LLM API 密钥
#   TAVILIY_API_KEY    - 搜索 API 密钥
#   DATABASE_URL       - PostgreSQL 连接（asyncpg）
#   REDIS_URL          - Redis 连接
#   JWT_SECRET_KEY     - JWT 签名密钥
```

### 启动开发环境

```bash
# 启动 PostgreSQL 和 Redis
cd ../..
npm run compose:dev
cd services/api

# 运行数据库迁移
alembic upgrade head

# 启动 FastAPI 服务
python main.py
# 或: uvicorn src.api.main:app --reload --host 0.0.0.0 --port 8000

# 访问 API 文档
# http://localhost:8000/docs
```

---

## 📁 项目结构

```
services/api/
├── src/
│   ├── agent/                          # LangGraph 多智能体系统
│   │   ├── common/                     # ★ 共享层（v0/v1 共用）
│   │   │   ├── entity/                 #   笔记、计划等实体
│   │   │   ├── sub_agent/             #   子智能体子图
│   │   │   ├── write_agent/           #   写入智能体子图
│   │   │   ├── structrue_agent/       #   结构化智能体子图（注意拼写）
│   │   │   ├── prompts/               #   共享提示词
│   │   │   ├── stream_events.py       #   进度事件系统
│   │   │   └── tools.py               #   共享工具
│   │   ├── v0/                        # V0 串行架构（备用）
│   │   ├── v1/                        # V1 Map-Reduce 并行架构（参考 / 回退）
│   │   │   ├── graph.py               #   主图拓扑（Send API fan-out）
│   │   │   ├── node.py                #   节点逻辑
│   │   │   ├── models.py              #   CoordinationGuide 模型
│   │   │   └── week_agent/            #   周计划子图
│   │   └── v2/                        # V2 CopilotKit/AG-UI 集成架构（当前默认）
│   ├── api/                            # FastAPI 应用层
│   │   ├── main.py                     # 应用入口
│   │   ├── config.py                   # 配置管理
│   │   ├── dependencies.py             # 依赖注入
│   │   ├── middleware/                 # 中间件（auth/logging/rate_limit/exception）
│   │   ├── routes/                     # API 路由（auth/plans/tasks/pets/meals/calendar/analysis）
│   │   ├── services/                   # 业务服务层
│   │   ├── domain/                     # 领域层
│   │   ├── infrastructure/             # 基础设施层
│   │   └── utils/                      # 安全/流式/错误工具
│   ├── db/                             # 数据库层（SQLAlchemy async + Redis）
│   ├── rag/                            # RAG 模块（Milvus 混合检索）
│   └── utils/                          # 通用工具（strtuct.py 数据结构）
├── tests/                              # 测试（pytest + pytest-asyncio）
├── docs/                               # 项目文档
│   ├── architecture/                   #   系统架构 + Agent 业务逻辑
│   └── reference/                      #   错误码 + SSE 事件 + 混合架构
├── alembic/                            # 数据库迁移
│   └── versions/                       #   迁移版本文件
├── scripts/                            # 工具脚本
├── pyproject.toml                      # 项目依赖（uv 包管理器）
├── main.py                             # 项目入口
├── langgraph.json                      # LangGraph 图注册
└── README.md
```

---

## 🔌 API 文档

### 基础信息

| 项目 | 值 |
|------|-----|
| Base URL | `http://localhost:8000/api/v1` |
| API 文档 | `http://localhost:8000/docs` |
| ReDoc 文档 | `http://localhost:8000/redoc` |
| OpenAPI Schema | `http://localhost:8000/openapi.json` |

### 项目文档

| 文档 | 说明 |
|------|------|
| [开发指南](docs/DEVELOPMENT.md) | 环境搭建、测试、数据库迁移、编码规范 |
| [系统架构](docs/architecture/README.md) | 整体架构、多智能体设计、数据流转 |
| [Agent 业务逻辑](docs/architecture/AGENT_BUSINESS_LOGIC.md) | 多智能体角色分工、数据转化、状态管理 |
| [错误码说明](docs/reference/ERROR_CODES.md) | API 错误码及处理建议 |
| [SSE 事件说明](docs/reference/SSE_EVENTS.md) | 流式事件类型与格式 |
| [混合架构设计](docs/reference/HYBRID_ARCHITECTURE.md) | SSE + 数据库混合架构、断线重连 |
| 部署文档 | monorepo 根目录的 `deployment/README.md` |

---

## 🧪 测试

### 运行测试

```bash
# 运行所有测试
pytest

# 运行测试并显示输出
pytest -v

# 运行测试并生成覆盖率报告
pytest --cov=src/api --cov-report=html

# 运行特定测试文件
pytest tests/test_auth.py
```

---

## 📦 Docker 部署

```bash
# 开发环境（仅 PG + Redis）
cd ../..
npm run compose:dev

# 生产/本机全栈（PG + Redis + MinIO + API + Nginx）
npm run compose:prod
```

部署入口位于 monorepo 根目录的 `deployment/`。

---

## 🔐 安全

- ✅ 密码使用 bcrypt 哈希
- ✅ JWT Token 认证
- ✅ 速率限制（防 DDoS）
- ✅ CORS 配置
- ✅ GZip 压缩
- ✅ SQL 注入防护（使用 SQLAlchemy ORM）
- ✅ XSS 防护

---

## 📝 更新日志

详见 [CHANGELOG.md](CHANGELOG.md)。

---

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

---

## 👥 贡献

欢迎提交 Issue 和 Pull Request！

---

## 📧 联系方式

- 项目地址: [https://github.com/iuikj/nutripaw-monorepo](https://github.com/iuikj/nutripaw-monorepo)
- 问题反馈: [Issues](https://github.com/iuikj/nutripaw-monorepo/issues)
