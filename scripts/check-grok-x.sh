#!/usr/bin/env bash
# 只读自检脚本 / Read-only diagnostic helper for Grok Build CLI X Search.
# 检查 CLI 安装、1.x 版本兼容性、登录态，以及可选的 x_search 账号探针。
# Security guarantee: never reads, prints, or transmits ~/.grok/auth.json or API key values.

set -euo pipefail

RUN_PROBE=0
LANG_MODE="zh"

usage() {
  if [ "$LANG_MODE" = "en" ]; then
    cat <<'EOF'
Usage:
  bash scripts/check-grok-x.sh --lang en           # Free check (0 quota): CLI install, 1.x version, login state
  bash scripts/check-grok-x.sh --lang en --probe   # Full probe (1 low-effort query): verify hosted x_search access
  bash scripts/check-grok-x.sh --lang en --help    # Show this help message

Options:
  --probe              Run a 1-query read-only x_search availability probe
  --lang <zh|en>       Output language (default: zh)
  --en                 Shorthand for --lang en
  -h, --help           Show help

Exit codes:
  0  Ready
  1  grok CLI not found
  2  Unsupported Grok Build 2.x / unified build detected
  3  Not signed in or session expired (run: grok login --device-code)
  4  Hosted x_search unavailable for this account (NO_X_SEARCH_TOOL) or probe failed
EOF
  else
    cat <<'EOF'
用法：
  bash scripts/check-grok-x.sh                     # 基础检查（0 额度消耗）：查安装、1.x 版本与登录态
  bash scripts/check-grok-x.sh --probe             # 完整检查（消耗 1 次低强度查询）：额外验证账号是否放行托管 x_search
  bash scripts/check-grok-x.sh --lang en [--probe] # 切换英文输出（也可用 --en 简写）
  bash scripts/check-grok-x.sh --help              # 显示本帮助信息

退出码说明：
  0  检查通过，环境可用
  1  未检测到 grok CLI
  2  检测到不兼容的 Grok Build 2.x（unified 合并版）
  3  未登录或会话已过期（需重新 grok login --device-code）
  4  账号侧未开放托管 x_search（NO_X_SEARCH_TOOL）或探针验证未通过
EOF
  fi
}

SHOW_HELP=0
while [ $# -gt 0 ]; do
  case "$1" in
    --probe)
      RUN_PROBE=1
      shift
      ;;
    --en)
      LANG_MODE="en"
      shift
      ;;
    --lang)
      if [ $# -lt 2 ]; then
        echo "Missing value for --lang (expected zh or en)" >&2
        exit 64
      fi
      case "$2" in
        zh|en) LANG_MODE="$2" ;;
        *)
          echo "Unsupported --lang value: ${2} (expected zh or en)" >&2
          exit 64
          ;;
      esac
      shift 2
      ;;
    --lang=zh)
      LANG_MODE="zh"
      shift
      ;;
    --lang=en)
      LANG_MODE="en"
      shift
      ;;
    -h|--help)
      SHOW_HELP=1
      shift
      ;;
    *)
      echo "Unknown option: ${1}" >&2
      usage >&2
      exit 64
      ;;
  esac
done

if [ "$SHOW_HELP" -eq 1 ]; then
  usage
  exit 0
fi

msg() {
  if [ "$LANG_MODE" = "en" ]; then
    printf '%s\n' "$2"
  else
    printf '%s\n' "$1"
  fi
}

# 自动补齐默认安装目录，同时保留调用方已有 PATH 优先级（方便测试或自定义路径）
if [ -d "$HOME/.grok/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.grok/bin:"*) ;;
    *) export PATH="$PATH:$HOME/.grok/bin" ;;
  esac
fi

msg "==> [1/3] 检查 Grok Build CLI 是否已安装..." "==> [1/3] Checking Grok Build CLI installation..."
GROK_PATH="$(command -v grok 2>/dev/null || true)"
if [ -z "$GROK_PATH" ]; then
  msg "❌ 未找到 grok 命令。" "❌ grok CLI not found."
  msg "   请确认是否已安装 Grok Build CLI（1.x 独立版），或在执行前运行：" "   Install standalone 1.x Grok Build CLI or ensure PATH includes:"
  echo '   export PATH="$HOME/.grok/bin:$PATH"'
  exit 1
fi
msg "✅ 已找到 CLI：${GROK_PATH}" "✅ Found CLI: ${GROK_PATH}"

msg "==> [2/3] 检查 CLI 版本（必须为 1.x 独立版，禁 2.x unified）..." "==> [2/3] Checking CLI version (standalone 1.x required; 2.x unified unsupported)..."
VER_OUT="$("$GROK_PATH" --version 2>&1 || true)"
VER_FIRST_LINE="$(printf '%s\n' "$VER_OUT" | head -n 1 | tr -d '\r')"
msg "   版本输出：${VER_FIRST_LINE:-（无输出）}" "   Version output: ${VER_FIRST_LINE:-(empty)}"

SEMVER="$(printf '%s\n' "$VER_OUT" | grep -Eo '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n 1 || true)"
MAJOR_VER=""
if [ -n "$SEMVER" ]; then
  MAJOR_VER="${SEMVER%%.*}"
fi

if printf '%s\n' "$VER_OUT" | grep -Eqi 'unified|cursor'; then
  msg "❌ 检测到 Grok Build unified / Cursor 合并版（${VER_FIRST_LINE}）。" "❌ Detected Grok Build unified / Cursor merged build (${VER_FIRST_LINE})."
  msg "   2.x 合并版不支持本技能的 X 搜索，请切回 1.x 独立版 CLI（如 1.0.97）。" "   Unified 2.x builds do not support X search. Stay on standalone 1.x CLI (e.g. 1.0.97)."
  exit 2
fi

if [ -n "$MAJOR_VER" ] && [ "$MAJOR_VER" -ge 2 ] 2>/dev/null; then
  msg "❌ 检测到 Grok Build ${SEMVER}（2.x 及以上版本）。" "❌ Detected Grok Build ${SEMVER} (2.x+)."
  msg "   实测 2.x unified 渠道会报 \"X search is not available for this account.\"。" "   2.x unified builds fail with \"X search is not available for this account.\"."
  msg "   请改用 1.x 独立版 CLI（如 1.0.97），勿迁移到 unified 渠道。" "   Switch back to standalone 1.x CLI (e.g. 1.0.97) and avoid migrating to unified."
  exit 2
fi

if [ "$MAJOR_VER" = "1" ]; then
  msg "✅ 版本兼容：1.x 独立版（${SEMVER}）" "✅ Version compatible: standalone 1.x (${SEMVER})"
else
  msg "⚠️  未能解析明确主版本号，将继续检查登录状态（请人工确认非 2.x unified 版）。" "⚠️  Could not parse semver major version; continuing (please verify this is standalone 1.x)."
fi

msg "==> [3/3] 检查 Grok Build 登录态（grok models）..." "==> [3/3] Checking Grok Build authentication (grok models)..."
set +e
MODELS_OUT="$("$GROK_PATH" models 2>&1)"
MODELS_RC=$?
set -e

if printf '%s\n' "$MODELS_OUT" | grep -Eqi 'you are not authenticated|not signed in|unauthenticated|login required'; then
  msg "❌ 当前未登录或会话已过期。" "❌ Not signed in or session expired."
  msg "   请在本人方便操作浏览器时运行：grok login --device-code" "   Run 'grok login --device-code' while present to re-authorize on your device."
  msg "   完成设备码授权后再重新执行本脚本。" "   Re-run this script after sign-in completes."
  exit 3
fi

if [ "$MODELS_RC" -ne 0 ]; then
  msg "❌ grok models 执行失败（退出码 ${MODELS_RC}）：" "❌ grok models failed (exit code ${MODELS_RC}):"
  printf '%s\n' "$MODELS_OUT" | head -n 10
  exit 3
fi

if printf '%s\n' "$MODELS_OUT" | grep -qi 'logged in with grok\.com'; then
  msg "✅ 已通过 grok.com 登录，会话有效。" "✅ Signed in with grok.com; session active."
elif [ -n "${XAI_API_KEY:-}" ]; then
  msg "✅ 检测到已配置 XAI_API_KEY（已隐去原文），grok models 响应正常。" "✅ XAI_API_KEY is set (value redacted); grok models succeeded."
else
  msg "✅ grok models 响应正常。" "✅ grok models succeeded."
fi

if [ "$RUN_PROBE" -eq 0 ]; then
  echo ""
  msg "🎉 基础自检全部通过（本次未消耗任何搜索额度）。" "🎉 Basic checks passed (0 search quota consumed)."
  msg "   如需进一步验证当前账号是否获服务端放行托管 x_search，请运行：" "   To verify whether hosted x_search is exposed to your account, run:"
  if [ "$LANG_MODE" = "en" ]; then
    echo "   bash scripts/check-grok-x.sh --lang en --probe"
  else
    echo "   bash scripts/check-grok-x.sh --probe"
  fi
  exit 0
fi

echo ""
msg "==> [附加探针] 正在实测当前账号是否开放托管 x_search（消耗 1 次低强度查询）..." "==> [Probe] Testing whether hosted x_search is exposed to this account (uses 1 low-effort query)..."
PROBE_PROMPT='Use your built-in x_search tool to find 1 recent public post on X about xAI and include its direct https://x.com/ URL. Read-only only, no write actions. If you do not have a built-in X search tool available, reply with exactly: NO_X_SEARCH_TOOL'

set +e
PROBE_OUT="$("$GROK_PATH" --no-subagents --max-turns 3 --reasoning-effort low -p "$PROBE_PROMPT" 2>&1)"
PROBE_RC=$?
set -e

if printf '%s\n' "$PROBE_OUT" | grep -Eqi 'NO_X_SEARCH_TOOL|not a valid MCP tool name|X search is not available for this account'; then
  msg "❌ 探针结果：当前账号未获服务端开放托管 x_search。" "❌ Probe failed: hosted x_search is not exposed to this account."
  msg "   这是已知的账号/套餐维度服务端限制（免费档通常不含此工具；部分订阅账号也可能受影响）。" "   This is a known server-side account/plan limitation (free tier likely excluded; some paid accounts also affected)."
  msg "   请勿继续折腾本地配置或反复换提示词重试，可在仓库 Issues 记录你的 CLI 版本/模型/套餐：" "   Do not debug local config or retry prompts. You can log your CLI version/model/plan at:"
  echo "   https://github.com/0xkaka/Muse-x-search/issues"
  msg "   备选方案：改用 XAI_API_KEY 直连 xAI Responses API 的 x_search，或切换其他已验证账号。" "   Fallback: use a paid XAI_API_KEY with xAI's Responses API x_search, or switch to another verified account."
  exit 4
fi

if [ "$PROBE_RC" -ne 0 ]; then
  msg "❌ 探针执行出错（退出码 ${PROBE_RC}）：" "❌ Probe command failed (exit code ${PROBE_RC}):"
  printf '%s\n' "$PROBE_OUT" | head -n 15
  exit 4
fi

if printf '%s\n' "$PROBE_OUT" | grep -Eq 'https?://(www\.)?(x\.com|twitter\.com)/'; then
  msg "✅ 探针通过！当前账号已确认可正常调用托管 x_search 并返回原帖链接。" "✅ Probe passed! Hosted x_search returned a real x.com URL."
  exit 0
fi

msg "⚠️  探针返回了结果，但未包含明确的 x.com 原帖链接，无法确认是否真实调用了 x_search：" "⚠️  Probe returned output without a direct x.com URL; could not confirm x_search ran:"
printf '%s\n' "$PROBE_OUT" | head -n 15
exit 4
