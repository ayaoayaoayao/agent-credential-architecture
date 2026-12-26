# 验收与回归测试清单

每次调整架构、封装脚本、技能或准备推送前，按本清单逐项验证。

## 1. 隐私与密钥脱敏检查

- [ ] 运行 `python3 scripts/check_sanitized.py` 返回退出码 `0`（零密钥、零非示例邮箱、零真实本机路径）。
- [ ] 检查 Git 提交作者邮箱为 GitHub `noreply` 地址：
  ```bash
  git config user.email
  ```

## 2. 浏览器隔离回归

- [ ] **内置浏览器退出主号**：打开主力邮箱或云盘网址（如 Gmail / Google Drive），确认跳转登录页且未自动登录。
- [ ] **独立 `AI` 档案零登录态**：不设环境变量运行封装脚本打开主力邮箱或云盘，确认落入 `AI` 档案且要求登录。
  ```bash
  ./scripts/browser-profile-wrapper.sh diagnose
  ```
- [ ] **非法档案拦截**：运行下面命令，确认直接返回退出码 `69` 且绝不回退到 `Default`：
  ```bash
  AI_BROWSER_PROFILE=NonExistent ./scripts/browser-profile-wrapper.sh diagnose
  ```
- [ ] **显式参数优先级**：设置 `TABBIT_PLAYWRIGHT_INSTANCE=0123456789ABCDEF@Default` 后加 `--profile AI` 运行，确认实际路由目标仍是 `AI` 而非 `Default`。
- [ ] **`--help` 不误触发**：运行 `./scripts/browser-profile-wrapper.sh --help` 直接打印用法并退出 `0`。
- [ ] **个人 Chrome 主档案边界**：确认自动化工具配置未指向装有「密码」扩展的个人主档案。

## 3. 本机密钥与索引核查

- [ ] 库外 `.env` 与密钥文件权限均为 `600`：
  - macOS：`stat -f '%Lp' ~/.config/<project>/.env`
  - Linux：`stat -c '%a' ~/.config/<project>/.env`
- [ ] 私有 `account-index.md` 零密码、零密钥、零验证码、零备用码，且分级严格使用 `L0 / L1 / L2`。
- [ ] 系统「密码」App 无重复使用密码警告，且主力账号已配置恢复联系人。

## 4. 三家 AI 连通性核查

- [ ] 三家 AI 的 AI 邮箱远程连接均走 OAuth（本机无长效 `am_` 明文密钥）。
- [ ] 在真实对话中执行一次只读 `list_inboxes`，确认只看到预期隔离邮箱（排查提示见 [../templates/mcp-agentmail-setup.md](../templates/mcp-agentmail-setup.md)）。
- [ ] 确认 `account-ops` 软链接在三家工具技能目录（如 `~/.agents/skills/`、`~/.claude/skills/`、`~/.gemini/config/skills/`）均指向有效的 `SKILL.md`。
