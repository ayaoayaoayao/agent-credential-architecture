# Agent Credential & Isolation Architecture

一套面向个人多 AI 编程助手（Antigravity / Claude Code / Codex）的**彻底脱敏**凭据分级、浏览器隔离与专用 AI 邮箱协作模板。

> 本仓库只包含通用架构说明、模板、封装脚本和自动脱敏检查，不含任何真实账号、邮箱、手机号、密钥或本机私有路径。

## 架构总览（三层隔离 + 统一账号索引）

```mermaid
flowchart TD
    L0["L0 个人核心：系统密码 App + 恢复联系人 + 通行密钥"]
    L1["L1 个人工具与本机密钥：库外 .env（权限 600）与个人工具账号"]
    L2["L2 AI 隔离：专用 AI 邮箱（免密钥 OAuth）+ 干净 AI 浏览器档案"]
    IDX["账号与密钥索引：account-index.md（零密码）"]
    A1["Antigravity"]
    A2["Claude Code"]
    A3["Codex"]
    L0 --> IDX
    L1 --> IDX
    L2 --> IDX
    IDX --> A1
    IDX --> A2
    IDX --> A3
    L2 --> A1
    L2 --> A2
    L2 --> A3
```

## 目录结构

| 路径 | 作用 |
|---|---|
| [docs/architecture.md](docs/architecture.md) | 架构设计与边界定义（L0 / L1 / L2、浏览器隔离、恢复链） |
| [docs/verification-checklist.md](docs/verification-checklist.md) | 可直接执行的验收与回归测试清单 |
| [templates/account-index.template.md](templates/account-index.template.md) | 零密码「账号与密钥索引」模板 |
| [templates/mcp-agentmail-setup.md](templates/mcp-agentmail-setup.md) | 三家 AI 通过免密钥 OAuth 接入远程 AI 邮箱的配置模板 |
| [skills/account-ops/SKILL.md](skills/account-ops/SKILL.md) | 三家共用的「账号与隔离协作」轻量技能模板 |
| [scripts/browser-profile-wrapper.sh](scripts/browser-profile-wrapper.sh) | 受控浏览器独立 `AI` 档案封装脚本（找不到直接报错退出） |
| [scripts/check_sanitized.py](scripts/check_sanitized.py) | 通用隐私与密钥脱敏检查脚本（CI 自动运行） |
| [.github/workflows/verify.yml](.github/workflows/verify.yml) | 自动运行脱敏扫描、语法检查与封装脚本拦截测试 |

## 快速上手

1. 复制 [templates/account-index.template.md](templates/account-index.template.md) 到你自己的**私有**笔记库，填入个人索引（不要提交到公开仓库）。
2. 按 [docs/architecture.md](docs/architecture.md) 和 [templates/mcp-agentmail-setup.md](templates/mcp-agentmail-setup.md) 配好浏览器隔离与免密钥 AI 邮箱。
3. 把 [skills/account-ops/SKILL.md](skills/account-ops/SKILL.md) 中的占位路径改为你的私有索引路径，软链到各家工具的技能目录（如 `~/.agents/skills/`、`~/.claude/skills/`、`~/.gemini/config/skills/`）。

## 本地脱敏校验

修改本仓库后、推送前先运行：

```bash
python3 scripts/check_sanitized.py
bash -n scripts/browser-profile-wrapper.sh
```

推送后，GitHub Actions 会自动再次执行脱敏检查和脚本拦截测试。

## 许可

基于 [MIT License](LICENSE) 开源。
