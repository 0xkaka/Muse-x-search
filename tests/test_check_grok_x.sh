#!/usr/bin/env bash
# 自动化测试套件：使用本地 mock grok 脚本验证 scripts/check-grok-x.sh 的全部退出分支，不触碰真实网络或 auth.json。

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$REPO_ROOT/scripts/check-grok-x.sh"
TMPDIR_TEST="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_TEST"' EXIT

PASS=0
FAIL=0

assert_exit() {
  local name="$1"
  local expected_rc="$2"
  local expected_substr="$3"
  shift 3

  set +e
  local out
  out="$("$@" 2>&1)"
  local rc=$?
  set -e

  if [ "$rc" -ne "$expected_rc" ]; then
    echo "FAIL [$name]: expected exit $expected_rc, got $rc"
    echo "Output:"
    echo "$out"
    FAIL=$((FAIL + 1))
    return
  fi

  if [ -n "$expected_substr" ] && ! printf '%s\n' "$out" | grep -Fq "$expected_substr"; then
    echo "FAIL [$name]: expected output to contain '$expected_substr'"
    echo "Output:"
    echo "$out"
    FAIL=$((FAIL + 1))
    return
  fi

  echo "PASS [$name]"
  PASS=$((PASS + 1))
}

make_mock_grok() {
  local dir="$1"
  local ver="$2"
  local models_out="$3"
  local models_rc="$4"
  local probe_out="${5:-}"
  local probe_rc="${6:-0}"

  mkdir -p "$dir"
  cat > "$dir/grok" <<EOF
#!/usr/bin/env bash
if [ "\${1:-}" = "--version" ]; then
  printf '%s\n' "$ver"
  exit 0
fi
if [ "\${1:-}" = "models" ]; then
  printf '%s\n' "$models_out"
  exit $models_rc
fi
printf '%s\n' "$probe_out"
exit $probe_rc
EOF
  chmod +x "$dir/grok"
}

# 0. Help flag
assert_exit "help flag" 0 "退出码说明" bash "$SCRIPT" --help

# 1. Missing CLI (isolated HOME & minimal PATH without grok)
EMPTY_HOME="$TMPDIR_TEST/empty_home"
mkdir -p "$EMPTY_HOME"
assert_exit "missing grok CLI" 1 "未找到 grok 命令" env HOME="$EMPTY_HOME" PATH="/usr/bin:/bin" bash "$SCRIPT"

# 2. Unsupported 2.x unified CLI
MOCK_2X="$TMPDIR_TEST/mock_2x"
make_mock_grok "$MOCK_2X" "grok 2.0.5 (unified)" "You are logged in with cursor.com" 0
assert_exit "reject 2.x unified" 2 "合并版" env HOME="$EMPTY_HOME" PATH="$MOCK_2X:/usr/bin:/bin" bash "$SCRIPT"

# 3. Unsupported 2.1.0 semver without 'unified' word
MOCK_2X_NUM="$TMPDIR_TEST/mock_2x_num"
make_mock_grok "$MOCK_2X_NUM" "grok version 2.1.0" "You are logged in" 0
assert_exit "reject 2.x semver" 2 "2.x 及以上版本" env HOME="$EMPTY_HOME" PATH="$MOCK_2X_NUM:/usr/bin:/bin" bash "$SCRIPT"

# 4. 1.x CLI not authenticated
MOCK_OUT="$TMPDIR_TEST/mock_logged_out"
make_mock_grok "$MOCK_OUT" "grok 1.0.97" "You are not authenticated" 1
assert_exit "detect unauthenticated" 3 "未登录或会话已过期" env HOME="$EMPTY_HOME" PATH="$MOCK_OUT:/usr/bin:/bin" bash "$SCRIPT"

# 5. 1.x CLI authenticated (no probe)
MOCK_OK="$TMPDIR_TEST/mock_ok"
make_mock_grok "$MOCK_OK" "grok 1.0.97" "You are logged in with grok.com
Available models: grok-4.7" 0
assert_exit "1.x authenticated basic check" 0 "基础自检全部通过" env HOME="$EMPTY_HOME" PATH="$MOCK_OK:/usr/bin:/bin" bash "$SCRIPT"

# 6. 1.x CLI --probe returns NO_X_SEARCH_TOOL
MOCK_NO_TOOL="$TMPDIR_TEST/mock_no_tool"
make_mock_grok "$MOCK_NO_TOOL" "grok 1.0.97" "You are logged in with grok.com" 0 "NO_X_SEARCH_TOOL" 0
assert_exit "probe detects NO_X_SEARCH_TOOL" 4 "未获服务端开放托管 x_search" env HOME="$EMPTY_HOME" PATH="$MOCK_NO_TOOL:/usr/bin:/bin" bash "$SCRIPT" --probe

# 7. 1.x CLI --probe returns valid x.com post
MOCK_PROBE_OK="$TMPDIR_TEST/mock_probe_ok"
make_mock_grok "$MOCK_PROBE_OK" "grok 1.0.97" "You are logged in with grok.com" 0 "2026-12-30 @xai https://x.com/xai/status/1234567890" 0
assert_exit "probe succeeds with x.com URL" 0 "探针通过" env HOME="$EMPTY_HOME" PATH="$MOCK_PROBE_OK:/usr/bin:/bin" bash "$SCRIPT" --probe

# 8. 1.x CLI --probe returns text without URL (anti-false-positive)
MOCK_PROBE_NOURL="$TMPDIR_TEST/mock_probe_nourl"
make_mock_grok "$MOCK_PROBE_NOURL" "grok 1.0.97" "You are logged in with grok.com" 0 "People are talking about xAI." 0
assert_exit "probe rejects output without x.com URL" 4 "未包含明确的 x.com 原帖链接" env HOME="$EMPTY_HOME" PATH="$MOCK_PROBE_NOURL:/usr/bin:/bin" bash "$SCRIPT" --probe

# 9. English mode (--lang en & --en)
assert_exit "english help flag" 0 "Exit codes:" bash "$SCRIPT" --lang en --help
assert_exit "english basic check" 0 "Basic checks passed" env HOME="$EMPTY_HOME" PATH="$MOCK_OK:/usr/bin:/bin" bash "$SCRIPT" --en
assert_exit "english reject 2.x unified" 2 "Unified 2.x builds do not support X search" env HOME="$EMPTY_HOME" PATH="$MOCK_2X:/usr/bin:/bin" bash "$SCRIPT" --lang en
assert_exit "english probe NO_X_SEARCH_TOOL" 4 "hosted x_search is not exposed" env HOME="$EMPTY_HOME" PATH="$MOCK_NO_TOOL:/usr/bin:/bin" bash "$SCRIPT" --lang en --probe

# 10. Verify script never accesses ~/.grok/auth.json
if grep -Eq 'cat .*auth\.json|source .*auth\.json|<.*auth\.json' "$SCRIPT"; then
  echo "FAIL [security]: script appears to read auth.json"
  FAIL=$((FAIL + 1))
else
  echo "PASS [security: script never reads auth.json]"
  PASS=$((PASS + 1))
fi

echo ""
echo "Summary: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
