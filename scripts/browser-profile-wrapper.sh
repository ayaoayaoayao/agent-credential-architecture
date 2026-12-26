#!/bin/bash
# browser-profile-wrapper.sh
# 通用脱敏模板：将自动化浏览器 CLI 调用默认锁死到独立的 "AI" 档案。
# 找不到目标档案、返回 ok!=true 或校验不匹配时直接退出（69），绝不静默回退到 "Default" 主档案。
#
# 用法：
#   ./browser-profile-wrapper.sh [--profile NAME] <tabbit-cli args...>
#   ./browser-profile-wrapper.sh -h | --help
# 示例：
#   ./browser-profile-wrapper.sh diagnose
#   printf 'return await page.title();\n' | ./browser-profile-wrapper.sh nodejs --task demo --group
#   ./browser-profile-wrapper.sh --profile Default diagnose
#
# 可选环境变量：
#   BROWSER_CLI                 浏览器控制 CLI 路径（默认：$HOME/.local/bin/tabbit-cli）
#   AI_BROWSER_PROFILE          默认目标档案名（默认：AI；显式 --profile 优先级最高）
#   TABBIT_PLAYWRIGHT_INSTANCE  仅复用其 "@" 前的 16 位实例号，不信任其 "@profile" 后缀

set -euo pipefail

usage() {
  cat <<'EOF'
usage: browser-profile-wrapper.sh [--profile NAME] <cli-args...>
       browser-profile-wrapper.sh -h | --help
EOF
}

CLI="${BROWSER_CLI:-$HOME/.local/bin/tabbit-cli}"
TARGET_PROFILE="${AI_BROWSER_PROFILE:-AI}"

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --profile)
      if [ $# -lt 3 ]; then
        usage >&2
        exit 2
      fi
      TARGET_PROFILE="$2"
      shift 2
      ;;
    --)
      shift
      break
      ;;
    *)
      break
      ;;
  esac
done

if [ $# -lt 1 ] || [ -z "$TARGET_PROFILE" ]; then
  usage >&2
  exit 2
fi

PRESET_BASE=""
if [ -n "${TABBIT_PLAYWRIGHT_INSTANCE:-}" ]; then
  CANDIDATE_BASE="${TABBIT_PLAYWRIGHT_INSTANCE%%@*}"
  if [[ "$CANDIDATE_BASE" =~ ^[0-9A-F]{16}$ ]]; then
    PRESET_BASE="$CANDIDATE_BASE"
  fi
fi

# 第一步：不带预置环境变量查询实例，严格校验 ok===true 且目标档案存在。
DIAG_JSON="$(env -u TABBIT_PLAYWRIGHT_INSTANCE "$CLI" diagnose 2>/dev/null || true)"
BASE="$(printf '%s' "$DIAG_JSON" | python3 -c '
import json, re, sys
target = sys.argv[1]
preset_base = sys.argv[2]
raw = sys.stdin.read().strip()
if not raw:
    sys.stderr.write("[wrapper] browser CLI returned empty diagnose output.\n")
    sys.exit(69)
try:
    data = json.loads(raw)
except Exception:
    sys.stderr.write("[wrapper] browser CLI returned invalid JSON.\n")
    sys.exit(69)
if data.get("ok") is not True:
    err = (data.get("error") or {}).get("message") or "diagnose ok!=true"
    sys.stderr.write("[wrapper] diagnose failed: " + str(err) + "\n")
    sys.exit(69)
profiles = data.get("profiles") or []
if target not in profiles:
    sys.stderr.write("[wrapper] profile not found: " + target + " (available: " + ", ".join(map(str, profiles)) + "); refusing fallback to Default.\n")
    sys.exit(69)
base = preset_base or str(data.get("selector", "")).split("@", 1)[0]
if not re.fullmatch(r"[0-9A-F]{16}", base):
    sys.stderr.write("[wrapper] invalid instance ID: " + base + "\n")
    sys.exit(69)
print(base)
' "$TARGET_PROFILE" "$PRESET_BASE")" || exit 69

SELECTOR="${BASE}@${TARGET_PROFILE}"

# 第二步：用精确选择器二次核对，必须同时满足 ok===true 与 profile===target。
VERIFY_JSON="$(TABBIT_PLAYWRIGHT_INSTANCE="$SELECTOR" "$CLI" diagnose 2>/dev/null || true)"
printf '%s' "$VERIFY_JSON" | python3 -c '
import json, sys
target = sys.argv[1]
raw = sys.stdin.read().strip()
if not raw:
    sys.stderr.write("[wrapper] verification diagnose returned empty output.\n")
    sys.exit(69)
try:
    data = json.loads(raw)
except Exception:
    sys.stderr.write("[wrapper] verification diagnose returned invalid JSON.\n")
    sys.exit(69)
if data.get("ok") is not True or data.get("profile") != target:
    ok = data.get("ok")
    actual = data.get("profile")
    sys.stderr.write(f"[wrapper] verification failed (expected ok=true, profile={target}; got ok={ok}, profile={actual}); aborting.\n")
    sys.exit(69)
' "$TARGET_PROFILE" || exit 69

export TABBIT_PLAYWRIGHT_INSTANCE="$SELECTOR"
exec "$CLI" "$@"
