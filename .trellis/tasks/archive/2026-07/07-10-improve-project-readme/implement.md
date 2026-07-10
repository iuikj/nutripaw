# 完善项目 README 文档：实施计划

## 实施步骤

1. 再次核对目标 README、根脚本、环境模板、工作区配置、Compose 服务和 CI workflow。
2. 创建 NutriPaw 系统架构 Mermaid 源文件，验证后导出 SVG。
3. 重写根 `README.md`，建立项目总览、架构、快速开始、命令、部署和文档导航。
4. 完善 `apps/web/README.md`，覆盖 Web/Capacitor 的配置、开发、构建和 Android 共存说明。
5. 完善 `apps/mobile/README.md`，覆盖 Flutter Android、本地环境、工作区包、检查与 APK 构建。
6. 精简并校准 `services/api/README.md`，保留核心能力，统一 uv、迁移、启动、测试和专题文档入口。
7. 完善 `deployment/README.md`，说明 Compose 服务、端口、环境文件、生产/CD/回滚入口。
8. 重写 `packages/mobile_api/README.md` 与 `packages/mobile_core/README.md`，删除模板 TODO，增加真实 API 和示例。
9. 校准 `packages/mobile_design_system/README.md` 的工作区命令、导航和维护信息。
10. 统一所有目标 README 的仓库、Issues、邮箱、个人主页和返回根目录链接。

## 验证清单

1. Markdown 与内容检查：

   ```powershell
   git diff --check
   rg -n "TODO|TBD|snapshot migration|old frontend|old backend" -g "README.md" -g "!**/assets/**"
   ```

2. 使用脚本扫描目标 README 中的相对 Markdown 链接，确认本地文件/目录均存在。
3. 验证 Mermaid 并导出 SVG：优先 `mmdc`，不可用时使用 Kroki。
4. 核对仓库脚本和 Compose 配置：

   ```powershell
   npm run compose:config
   npm run web:build
   ```

5. 核对工具链与文档命令来源：

   ```powershell
   node --version
   npm --version
   uv --version
   flutter --version
   docker compose version
   ```

6. 检查未误改第三方 README、专题文档或应用代码：

   ```powershell
   git status --short
   git diff --stat
   ```

## 风险文件与回滚点

- `services/api/README.md` 内容较长，修改前后重点检查现有专题文档链接未丢失。
- `apps/web/README.md` 同时包含浏览器和 Capacitor Android 流程，避免混淆两套 Flutter/Capacitor APK workflow。
- 架构图资源若无法稳定导出，则回滚为已验证的内嵌 Mermaid 代码块，不阻塞 README 主体交付。

## 启动前审核门

- PRD 无开放问题。
- 用户确认完整 README 范围和 GitHub 链接策略。
- `prd.md`、`design.md`、`implement.md` 均已完成并由用户批准后，才能执行 `task.py start`。

## 验证结果

- Mermaid：Kroki 验证成功，已生成 `docs/architecture/nutripaw-overview.svg`。
- Markdown：目标 README 相对链接全部存在；未发现 `TODO`、`TBD` 或迁移快照残留。
- `git diff --check`：通过；仅提示一个与本任务无关的既有 Trellis task 文件换行警告。
- `npm run web:build`：通过；保留 Vite 的浏览器兼容和大 chunk 警告。
- `npm run compose:config`：通过。
- API：compileall 通过，收集 147 个测试，`tests/test_health.py` 10 个测试通过。
- Flutter：`flutter analyze` 通过；Mobile 24 个、mobile_api 6 个、mobile_core 1 个、mobile_design_system 20 个测试通过。
- `npm run web:lint`：仍有 55 个规范已记录的历史源码错误；本任务未修改这些源码，不作为 README 任务新增回归。
- Spec sync：本任务未新增或修改 API、命令、环境变量或基础设施契约；现有 Web/Mobile/API spec 已覆盖引用的约束，因此不修改 `.trellis/spec/`。
- 工作区存在其他 Trellis 任务和既有 task 文件改动，提交时必须使用显式路径排除。
