# 完善项目 README 文档

## Goal

完善 monorepo 根目录 README，使新开发者能够快速理解项目定位、仓库结构、技术栈、环境要求、启动方式、部署入口和维护者联系方式，并确保文档内容与仓库当前实现一致。

## Confirmed Facts

- 仓库包含 Web、Flutter Mobile、API、共享移动端包和部署配置。
- 当前根 README 及多个子项目 README 可作为信息来源。
- 用户提供的联系邮箱为 `2234514566@qq.com`。
- 用户表示 GitHub 账号也是 `2234514566`。
- 当前 Git remote 为 `https://github.com/iuikj/nutripaw.git`；用户确认 README 中项目仓库链接使用该地址，维护者个人主页使用 `https://github.com/2234514566`。
- `apps/web`、`apps/mobile`、`services/api`、`deployment` 和 `packages/mobile_design_system` 已有项目说明，但完整度与语言风格不一致。
- `packages/mobile_api/README.md` 与 `packages/mobile_core/README.md` 仍为默认模板，包含大量 `TODO` 占位内容。

## Requirements

- 以仓库中的代码、配置、脚本和现有文档为准，避免编造安装或运行命令。
- 文档以简体中文为主，保留框架名、命令、环境变量和 API 路径等英文技术标识。
- 改写根目录 `README.md`，覆盖项目介绍、核心能力、技术栈、目录结构、环境准备、开发启动、部署/文档入口和联系方式。
- 完善第一方子项目 README：`apps/web`、`apps/mobile`、`services/api`、`deployment`、`packages/mobile_api`、`packages/mobile_core`、`packages/mobile_design_system`。
- 清除第一方 README 中的模板 `TODO` 和明显过时的迁移快照表述。
- 统一各 README 的导航、命令风格、项目仓库、Issues、维护者邮箱和个人主页信息，同时避免机械复制不适用于该子项目的章节。
- 根 README 提供一张可在 GitHub 中稳定展示的系统架构图，图中只表达仓库已确认的组件和连接关系。
- 在 README 中加入邮箱与 GitHub 联系方式。
- 保持 Markdown 链接和命令可用、结构清晰，适合 GitHub 展示。

## Acceptance Criteria

- [x] 根 README 准确描述当前 monorepo 的主要组成和用途。
- [x] Web、Mobile、API 的安装/启动说明可从仓库配置中验证。
- [x] 项目结构、技术栈、常用命令和部署入口完整且无明显过期信息。
- [x] 所有仓库内相对链接均指向存在的文件或目录。
- [x] README 包含用户提供的邮箱和确认后的 GitHub 链接。
- [x] `packages/mobile_api` 与 `packages/mobile_core` 不再包含默认模板或 `TODO` 占位内容。
- [x] 第一方 README 的项目命名、仓库链接、子文档入口和维护者信息保持一致。
- [x] 架构图源文件通过 Mermaid 语法验证，导出资源可正常显示。
- [x] 文档通过 Markdown 基础检查，并复核敏感信息与占位内容。

## Out of Scope

- 不修改应用功能、依赖或部署行为。
- 不重写第三方资源自带的 README。
- 不改写字体、图标生成器等第三方资源随附的 README/README.txt。
- 不修改后端架构参考文档、部署运维手册等专题文档正文；仅在 README 中提供导航。

## Open Questions

- 无。

## Notes

- Keep `prd.md` focused on requirements, constraints, and acceptance criteria.
- Lightweight tasks can remain PRD-only.
- For complex tasks, add `design.md` for technical design and `implement.md` for execution planning before `task.py start`.
