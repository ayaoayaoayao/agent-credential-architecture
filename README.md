# Agent Credential & Isolation Architecture

一套面向个人多 AI 编程助手（Antigravity / Claude Code / Codex）的**彻底脱敏**凭据分级、浏览器物理隔离与专用 AI 邮箱协作模板。

> 本仓库只包含通用架构说明、脱敏模板、封装脚本和自动脱敏检查，不含任何真实账号、邮箱、手机号、密钥或本机私有路径。

## 解决什么问题

当你同时使用多个能操作终端和浏览器的 AI 助手时，最容易同时踩中三件事：
1. AI 浏览器常驻个人主号，逛陌生网页时存在越权风险。
2. 密码、API 密钥和备用码散落在文本、聊天记录或云盘同步目录里。
3. 注册外围网站或找账号时，频繁需要人类翻邮箱抄验证码、手动找号。

这套架构的核心原则是：**默认隔离 + 真人放行关卡 + 零明文账本 + 免密钥 OAuth AI 邮箱**。

## 四层架构总览

```mermaid
flowchart TD
    L0["L0 人类独占层：Apple 密码 App + 恢复联系人 + 通行密钥"]
    L1["L1 受控密钥层：库外 .env（权限 600，不进 git）+ 加密备份"]
    IDX["零密码找号表：account-index.md（只记归属、位置与标题）"]
    L2["L2 AI 隔离层：独立浏览器 AI 档案（fail-closed）+ 免密钥 AI 邮箱"]
    A1["Antigravity（内置浏览器退出主号）"]
    A2["Claude Code（终端 / OAuth 连接 AI 邮箱）"]
    A3["Codex（Tabbit AI 档案 / OAuth 连接 AI 邮箱）"]
    L0 --> IDX
    L1 --> IDX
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
| [docs/architecture.md](docs/architecture.md) | 完整架构设计：分级模型、隔离边界与防死锁恢复链 |
| [docs/verification-checklist.md](docs/verification-checklist.md) | 每次调整架构后可复用的验收与回归测试清单 |
| [templates/account-index.template.md](templates/account-index.template.md) | 零密码「口语找号表 + API 密钥索引」通用模板 |
| [templates/mcp-agentmail-setup.md](templates/mcp-agentmail-setup.md) | 三家 AI 通过免密钥 OAuth 接入远程 AI 邮箱的配置模板 |
| [skills/account-ops/SKILL.md](skills/account-ops/SKILL.md) | 三家共用的「账号与隔离协作」轻量技能模板 |
| [scripts/browser-profile-wrapper.sh](scripts/browser-profile-wrapper.sh) | Chromium / Tabbit 独立 `AI` 档案 fail-closed 封装脚本模板 |
| [scripts/check_sanitized.py](scripts/check_sanitized.py) | 通用隐私与密钥脱敏门禁脚本（CI 自动运行） |
| [.github/workflows/verify.yml](.github/workflows/verify.yml) | 每次推送和 PR 自动运行脱敏扫描与脚本语法检查 |

## 快速上手与后续推送测试

1. 复制 [templates/account-index.template.md](templates/account-index.template.md) 到你自己的私有笔记库，填入个人账本（**不要提交到本公开仓库**）。
2. 按 [docs/architecture.md](docs/architecture.md) 完成浏览器隔离和独立 AI 邮箱配置。
3. 把 [skills/account-ops/SKILL.md](skills/account-ops/SKILL.md) 填入你的占位路径后分发给各家 AI 工具。
4. 每次修改本仓库架构并准备推送前，先在本地跑一次门禁检查：

```bash
python3 scripts/check_sanitized.py
bash -n scripts/browser-profile-wrapper.sh
```

推送后，GitHub Actions 会自动再次执行同一套校验。

## 许可

基于 [MIT License](LICENSE) 开源。
