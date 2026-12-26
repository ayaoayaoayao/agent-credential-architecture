#!/bin/bash
# browser-profile-wrapper.sh
# 通用脱敏模板：将自动化浏览器 CLI 调用默认锁死到独立的 "AI" 档案（fail-closed）。
# 若目标档案不存在或校验不匹配，直接非零退出（69），绝不静默回退到 "Default" 主号档案。
#
# 用法：
#   ./browser-profile-wrapper.sh [--profile NAME] <cli-args...>
# 示例：
#   ./browser-profile-wrapper.sh --task demo --group --js 'return await page.title()'
#   ./browser-profile-wrapper.sh --profile Default diagnose
#
# 可选环境变量：
#   BROWSER_CLI              浏览器控制 CLI 路径（默认：$HOME/.local/bin/tabbit-cli）
#   AI_BROWSER_PROFILE       默认目标档案名（默认：AI）
#   TABBIT_PLAYWRIGHT_INSTANCE  如已包含 "@<profile>"，保持调用方显式指定值不变

set -euo pipefail

CLI="${BROWSER_CLI:-$HOME/.local/bin/tabbit-cli}"
TARGET_PROFILE="${AI_BROWSER_PROFILE:-AI}"

if [ "${1:-}" = "--profile" ]; then
  if [ $# -lt 3 ]; then
    echo "usage: $0 [--profile NAME] <cli-args...>" >&2
    exit 2
  fi
  TARGET_PROFILE="$2"
  shift 2
fi

if [ $# -lt 1 ]; then
  echo "usage: $0 [--profile NAME] <cli-args...>" >&2
  exit 2
fi

if [ -z "${TABBIT_PLAYWRIGHT_INSTANCE:-}" ] || [[ "${TABBIT_PLAYWRIGHT_INSTANCE:-}" != *@* ]]; then
  DIAG_JSON="$("$CLI" diagnose 2>/dev/null || true)"
  RESOLVED="$(printf '%s' "$DIAG_JSON" | python3 -c '
import json, sys
target = sys.argv[1]
preset_base = sys.argv[2]
raw = sys.stdin.read().strip()
if not raw:
    sys.exit(10)
try:
    data = json.loads(raw)
except Exception:
    sys.exit(11)
base = preset_base or str(data.get("selector", "")).split("@", 1)[0]
profiles = data.get("profiles") or []
if not base:
    sys.exit(12)
if target not in profiles:
    sys.stderr.write("[wrapper] profile not found: " + target + " (available: " + ", ".join(profiles) + "); refusing fallback to Default.\n")
    sys.exit(69)
print(base + "@" + target)
' "$TARGET_PROFILE" "${TABBIT_PLAYWRIGHT_INSTANCE:-}")" || {
    rc=$?
    [ "$rc" -eq 69 ] || echo "[wrapper] browser CLI unreachable or failed to resolve profile." >&2
    exit 69
  }
  export TABBIT_PLAYWRIGHT_INSTANCE="$RESOLVED"
fi

# 二次核对当前路由到的档案确实等于期望值（fail-closed）
EXPECTED_PROFILE="${TABBIT_PLAYWRIGHT_INSTANCE#*@}"
ACTUAL_PROFILE="$("$CLI" diagnose 2>/dev/null | python3 -c 'import json, sys; print(json.load(sys.stdin).get("profile", ""))' 2>/dev/null || true)"
if [ "$ACTUAL_PROFILE" != "$EXPECTED_PROFILE" ]; then
  echo "[wrapper] profile verification failed (expected: $EXPECTED_PROFILE, got: ${ACTUAL_PROFILE:-none}); aborting." >&2
  exit 69
fi

exec "$CLI" "$@"
