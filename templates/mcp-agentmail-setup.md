# 多 AI 工具免密钥接入 AgentMail（通用模板）

使用官方 Streamable HTTP 端点 **`https://mcp.agentmail.to/mcp`**，通过标准 OAuth 授权登录，**无需在本机生成、复制或保存长效 API 密钥**。

> 注意：在浏览器完成注册与授权时，不要点击「Continue with Google」以免把个人主号重新登回 AI 隔离浏览器。请使用邮箱 + 独立强密码注册，并在授权页点 `Allow`（授权范围仅限专用 AI 收件箱组织，不包含个人邮箱）。

## 1. Antigravity

在 `~/.gemini/config/mcp_config.json` 中添加（保留已有其他条目）：

```json
{
  "mcpServers": {
    "agentmail": {
      "url": "https://mcp.agentmail.to/mcp"
    }
  }
}
```

然后在界面中打开 **Plugins → Installed → MCP Servers**，点击 `agentmail` 旁的 **Authenticate** 完成一次浏览器授权即可。

## 2. Claude Code（终端）

```bash
claude mcp add --transport http --scope user agentmail https://mcp.agentmail.to/mcp
```

之后在终端 Claude 会话中输入 `/mcp`，选择 `agentmail` 完成一次浏览器授权。

> 排查提示：在跨海网络环境下，`claude mcp get agentmail` 可能因短超时报告 `tools fetch failed / Request timed out`，但真实对话里调用工具仍可能完全正常。请优先用一次只读 `list_inboxes` 实测确认。

## 3. Codex

```bash
codex mcp add agentmail --url https://mcp.agentmail.to/mcp
codex mcp login agentmail
```

浏览器弹出授权页后点一次 `Allow`，返回终端看到登录成功提示即完成。可用 `codex mcp list` 确认状态为 `enabled` / `OAuth`。

## 实测验证

接入完成后，在各家工具里让 AI 执行一次只读查询：

- 调用 `list_inboxes`，确认只看到你创建的专用隔离邮箱（例如 `agent@example.agentmail.to`）。
- 确认本机配置目录中没有写入任何 `am_` 开头的明文密钥。
