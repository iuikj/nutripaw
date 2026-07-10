# NutriPaw Deployment

NutriPaw monorepo 的 Docker Compose、Nginx、服务器部署、GHCR 发布与回滚入口。

- [返回项目根 README](../README.md)
- [项目仓库](https://github.com/iuikj/nutripaw)
- [问题反馈](https://github.com/iuikj/nutripaw/issues)

## 文件说明

| 文件 | 用途 |
| --- | --- |
| `docker-compose.dev.yml` | 本地 PostgreSQL、Redis 和可选管理工具 |
| `docker-compose.prod.yml` | Nginx、Web、API、PostgreSQL、Redis、MinIO 全栈 |
| `docker-compose.cd.yml` | 使用预构建 GHCR 镜像的 CD override |
| `.env.prod.example` | 生产/本机全栈环境变量模板 |
| `nginx/nginx.conf` | 对外反向代理、API、AG-UI 和静态资源路由 |
| `deploy-ghcr.sh` | 拉取 GHCR 镜像并部署指定版本 |
| `rollback-ghcr.sh` | 回滚到指定镜像版本 |
| `deploy.ps1` / `deploy.sh` | 本地或服务器辅助部署脚本 |
| `server-setup.sh` | Linux 服务器准备脚本 |

## 开发环境

从 monorepo 根目录启动：

```powershell
npm run compose:dev
```

| 服务 | 地址 | 备注 |
| --- | --- | --- |
| PostgreSQL 17 | `localhost:5432` | 用户 `nutripaw`，密码 `postgres`，数据库 `nutripaw` |
| Redis 7 | `localhost:6379` | 本地开发默认无密码 |

可选管理工具使用 `admin` profile：

```powershell
docker compose -f deployment/docker-compose.dev.yml --profile admin up -d
```

| 工具 | 地址 |
| --- | --- |
| pgAdmin | `http://localhost:5050` |
| Redis Commander | `http://localhost:8081` |

停止开发服务：

```powershell
docker compose -f deployment/docker-compose.dev.yml down
```

## 本机生产全栈

### 1. 创建配置

```powershell
Copy-Item deployment/.env.prod.example deployment/.env.prod
```

必须修改：

- `JWT_SECRET_KEY`、`SECRET_KEY`
- `POSTGRES_PASSWORD`、`REDIS_PASSWORD`
- `MINIO_ROOT_USER`、`MINIO_ROOT_PASSWORD`
- `DASHSCOPE_API_KEY`、`TAVILIY_API_KEY`
- 对外 `VITE_API_BASE_URL`、`VITE_AGUI_BASE_URL`

按需要配置备用模型、SMTP、域名、CORS 和 MinIO 公网地址。不得提交 `.env.prod`。

### 2. 校验 Compose

```powershell
npm run compose:config
```

该命令使用 `.env.prod.example` 展开并校验生产 Compose 配置，不会启动服务。

### 3. 构建并启动

```powershell
npm run compose:prod
```

生产 Compose 的主要服务：

| 服务 | 暴露方式 |
| --- | --- |
| Nginx | `http://localhost:80`；TLS 配置后可开放 `443` |
| Web | 由 Nginx 提供静态资源 |
| API | 由 Nginx 代理 `/api/v1`、`/health`、`/docs`、`/langgraph` |
| PostgreSQL | Docker 内部网络 |
| Redis | Docker 内部网络，启用密码 |
| MinIO S3 | `127.0.0.1:9000`，生产建议通过代理/防火墙控制 |
| MinIO Console | `127.0.0.1:9001` |

查看状态与日志：

```powershell
docker compose --project-directory . -f deployment/docker-compose.prod.yml --env-file deployment/.env.prod ps
docker compose --project-directory . -f deployment/docker-compose.prod.yml --env-file deployment/.env.prod logs -f
```

## GHCR 与服务器部署

CD 使用以下镜像名：

- `ghcr.io/iuikj/nutripaw-api:<tag>`
- `ghcr.io/iuikj/nutripaw-web:<tag>`

[CD Production](../.github/workflows/cd-production.yml) 当前通过 `workflow_dispatch` 接收 `image_tag`，完成 Compose 校验、镜像构建推送和 SSH 服务器部署。

服务器部署脚本：

```bash
./deployment/deploy-ghcr.sh v0.0.1
```

回滚：

```bash
./deployment/rollback-ghcr.sh v0.0.1
```

GHCR 凭证、SSH Key、生产环境文件和 Android 签名材料必须保存在 GitHub Environment `nutripaw-production` 的 Variables/Secrets 中。

## Android 工作流

| Workflow | 用途 |
| --- | --- |
| [Build Android APK](../.github/workflows/build-android.yml) | React Web + Capacitor Android APK |
| [Flutter Android Debug APK](../.github/workflows/flutter-android-debug.yml) | Flutter Android Debug APK |

两套 APK 来自不同客户端工程，构建参数和 application id 不相同。

## 构建上下文

Compose 以 monorepo 根目录作为 project directory：

- API build context：`./services/api`
- Web build context：`./apps/web`

除非计划同步修改 Compose、Dockerfile 和 CI，否则不要移动这些目录。

## 运维文档

- [运维指南](docs/OPERATIONS_GUIDE.md)
- [故障排查](docs/TROUBLESHOOTING.md)
- [APK 构建指南](docs/APK_BUILD_GUIDE.md)
- [TLS 证书说明](nginx/ssl/README.md)

## 安全提示

- 不要提交 `.env.prod`、真实 API Key、数据库密码、SMTP 授权码或 SSH/签名材料。
- 生产环境必须替换模板中的 `CHANGE_ME` 和默认 MinIO 凭证。
- Vite 环境变量在镜像构建时写入静态资源，修改后必须重新构建 Web 镜像。
- 对公网开放 MinIO、数据库或 Redis 前，应配置代理、认证和防火墙策略。

## 联系方式

- 项目仓库：[https://github.com/iuikj/nutripaw](https://github.com/iuikj/nutripaw)
- 维护者：[https://github.com/2234514566](https://github.com/2234514566)
- 邮箱：[2234514566@qq.com](mailto:2234514566@qq.com)
