---
date: 2026-01-01
updated: 2026-01-01
type: tool
aliases: [account-index, 账号与密钥索引, 口语找号表]
tags: [tool, account, security]
status: template
privacy: private
---

# 账号与密钥索引（模板）

> 复制到你自己的**私有**笔记库后使用。**严禁记录任何密码、API 密钥、动态验证码、恢复密钥或备用码**。

分级定义：
- **`L0 个人核心`**：人类独占（系统「密码」App），AI 不常驻、不擅自改密或删除。
- **`L1 个人工具`**：个人持有或库外 `.env` 密钥，AI 仅按需调用，不擅自改密或销毁。
- **`L2 AI 隔离`**：AI 专用邮箱及用它注册的新站点，AI 可直接注册、收一次性注册码和重建。

## 本机 API 密钥与口令文件

| 服务 | 变量名 | 存放文件（权限 600） | 谁在用 | 归属账号 | 重新申请入口 |
|---|---|---|---|---|---|
| 示例模型 API | `EXAMPLE_API_KEY` | `~/.config/example-app/.env` | 本地工具 / 技能 | `owner@example.com` | https://example.com/api-keys |
| 加密备份主密码 | 主密码文件 | `~/.config/restic/pass` | 备份脚本 | `owner@example.com` | 系统「密码」App → `示例加密备份` |

## 账号索引

| 口语关键词 | 账号（邮箱/用户名） | 分级 | 所在位置与精确标题 | 用途 | 安全/登录入口 |
|---|---|---|---|---|---|
| 主力账号、云盘、主力项目 | `owner@example.com` | L0 个人核心 | 系统「密码」App → `Primary Email`（通行密钥） | 管主云盘、开发者后台；平时不常驻 AI 浏览器 | https://example.com/security |
| 备用独立账号 | `secondary@example.com` | L0 个人核心 | 系统「密码」App → `Secondary Email`（通行密钥） | 与主号独立的备用账号，已归档备用码 | https://example.com/security |
| 苹果账号、密码库总入口 | `apple-owner@example.com` | L0 个人核心 | 系统「密码」App → `Apple Account` | 已在受信任 Mac 上配置恢复联系人 | https://example.com/account |
| 示例工具后台 | `owner-tool` | L1 个人工具 | 系统「密码」App → `Example Tool` | 预付余额制工具平台（按需调用） | https://example.com/keys |
| AI 专用邮箱、外围注册、收验证码 | `agent@example.agentmail.to` | L2 AI 隔离 | 控制台密码存系统「密码」App；三家 AI 已通过免密钥 OAuth 连接 | 注册试用/测试工具与收一次性验证码，与个人主号隔离 | https://console.agentmail.to |

## 维护规则

- 本机密钥只放库外 `.env`（权限 `600`，不进 git）；核心密码只存系统「密码」App。
- 每次新注册、改密、轮换密钥、改邮箱名或停用后，只更新本页 `updated` 与对应行。
- 历史变更过程放在日志和 Git 提交记录里，不在本索引表内堆积。
