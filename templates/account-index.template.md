---
date: 2026-01-01
updated: 2026-01-01
type: tool
aliases: [account-index, 口语找号表, API 密钥清单]
tags: [tool, account, security]
status: template
privacy: private
---

# API 密钥与账号清单（模板）

> 复制到你自己的**私有**笔记库后使用。**严禁记录任何密码、API 密钥、动态验证码、恢复密钥或备用码**。

## 密钥索引

| 服务 | 变量名 | 存放文件（权限 600） | 谁在用 | 归属账号 | 重新申请入口 |
|---|---|---|---|---|---|
| 示例模型 API | `EXAMPLE_API_KEY` | `~/.config/example-app/.env` | 本地工具 / 技能 | `owner@example.com` | https://example.com/api-keys |
| 加密备份主密码 | 主密码文件 | `~/.config/restic/pass` | 备份脚本 | `owner@example.com` | 系统「密码」App → `示例加密备份` |

## 口语找号表

| 口语关键词 | 账号（邮箱/用户名） | 核心等级 | 所在库与精确标题 | 用途与特征 | 安全/登录入口 |
|---|---|---|---|---|---|
| 主力账号、云盘、主力项目 | `owner@example.com` | 核心（L0） | 系统「密码」App → `Primary Email`（带通行密钥） | 管主云盘、开发者后台；平时不常驻 AI 浏览器 | https://example.com/security |
| 备用独立账号 | `secondary@example.com` | 核心（L0） | 系统「密码」App → `Secondary Email`（带通行密钥） | 与主号独立的备用账号，已归档备用码 | https://example.com/security |
| 苹果账号、密码库总入口 | `apple-owner@example.com` | 核心（L0） | 系统「密码」App → `Apple Account` | 已在受信任 Mac 上配置恢复联系人 | https://example.com/account |
| AI 专用邮箱、外围注册、收验证码 | `agent@example.agentmail.to` | 隔离（AI 专用） | 控制台密码存系统「密码」App；三家 AI 已通过免密钥 OAuth 连接 | 专门用于 AI 注册陌生工具、外围网站与接收邮箱验证码，与个人主号彻底隔离 | https://console.agentmail.to |

## 维护规则

- 密钥只放库外 `.env`（权限 `600`，不进 git）；核心密码只存系统「密码」App。
- 每次新注册、改密、轮换密钥、改邮箱名或停用后，只更新本表的 `updated` 与对应索引行。
- 泄露或停用的密钥立即在后台作废换新，确认新密钥可用后再删除旧密钥。
