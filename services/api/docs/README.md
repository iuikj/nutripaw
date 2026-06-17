# 宠膳师 / NutriPaw - 文档中心

> 后端 API 文档导航

---

## 快速导航

| 角色 | 推荐文档 |
|------|----------|
| **新加入的开发者** | [开发指南](DEVELOPMENT.md) → [系统架构](architecture/README.md) |
| **后端开发** | [系统架构](architecture/README.md) → [Agent 业务逻辑](architecture/AGENT_BUSINESS_LOGIC.md) |
| **前端对接** | [错误码说明](reference/ERROR_CODES.md) → [SSE 事件说明](reference/SSE_EVENTS.md) |
| **系统部署** | [部署文档](../../../deployment/README.md) |
| **问题排查** | [错误码说明](reference/ERROR_CODES.md) → [故障排查](../../../deployment/docs/TROUBLESHOOTING.md) |

---

## 文档目录

### 📖 架构与设计

| 文档 | 说明 |
|------|------|
| [系统架构](architecture/README.md) | 整体分层架构、数据流转、数据库设计 |
| [Agent 业务逻辑](architecture/AGENT_BUSINESS_LOGIC.md) | 多智能体角色分工、数据转化链路、状态管理、工具体系 |

### 📋 API 参考

| 文档 | 说明 |
|------|------|
| [错误码说明](reference/ERROR_CODES.md) | 所有 API 错误码及处理建议 |
| [SSE 事件说明](reference/SSE_EVENTS.md) | Server-Sent Events 事件类型及格式 |
| [混合架构设计](reference/HYBRID_ARCHITECTURE.md) | SSE + 数据库混合架构，断线重连机制 |

### 🛠️ 开发与部署

| 文档 | 说明 |
|------|------|
| [开发指南](DEVELOPMENT.md) | 环境搭建、测试策略、数据库迁移、编码规范 |
| [部署文档](../../../deployment/README.md) | Docker 部署、GitHub Actions CD、运维手册、故障排查 |

---

## 项目概述

宠膳师 / NutriPaw 是一个基于 **LangGraph 多智能体** 的系统，为宠物（猫、狗等）生成定制化的月度营养饮食计划。

### 核心功能

- 🔐 **JWT 认证** — Access Token + Refresh Token 双 Token 机制，邮箱验证码
- 🤖 **多智能体** — Map-Reduce 并行架构：研究 → 四周并行生成 → 结构化汇总
- 📡 **SSE 流式** — 19 种进度事件实时推送 Agent 执行过程
- 🔄 **断线重连** — SSE + 数据库混合架构，连接断开后自动恢复
- 📊 **任务管理** — 任务状态跟踪、进度查询、历史记录

### 技术栈

```
后端:   FastAPI + SQLAlchemy + PostgreSQL + Redis
Agent:  LangGraph (Send API Map-Reduce) + LangChain
RAG:    Milvus 混合检索 (dense + sparse + BM25)
部署:   Docker Compose + GitHub Actions CD
```

---

## 版本信息

- **项目版本**: 0.0.1
- **最后更新**: 2026-05
- **API 版本**: v1

---

## AI 开发上下文

本 monorepo 使用根目录 `AGENTS.md` 与 Trellis spec 作为 AI 辅助开发上下文：

| 入口 | 路径 |
|------|------|
| 根级协作规则 | [AGENTS.md](../../../AGENTS.md) |
| 后端 Trellis spec | [.trellis/spec/api/backend](../../../.trellis/spec/api/backend/index.md) |
| 前端 Trellis spec | [.trellis/spec/web-app/frontend](../../../.trellis/spec/web-app/frontend/index.md) |
| 共享思考指南 | [.trellis/spec/guides](../../../.trellis/spec/guides/index.md) |
