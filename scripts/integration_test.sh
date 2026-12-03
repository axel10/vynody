#!/usr/bin/env bash
#
# ==============================================================================
# Vynody 集成测试一键运行
#
# 单元测试跑在 VM + 假后端上，验证不了「真实平台通道 + 真实租约 + 真实文件系统」。
# 这个脚本负责那一层：自动找设备、清代理、逐个测试文件跑、最后汇总。
#
# 用法：
#   ./scripts/integration_test.sh ios
#   ./scripts/integration_test.sh android
#   ./scripts/integration_test.sh all
#   ./scripts/integration_test.sh macos
#   ./scripts/integration_test.sh list                     # 只列设备和可跑的用例
#
# 常用选项：
#   --device <id>    指定设备（默认自动挑：真机优先于模拟器）
#   --file <name>    只跑指定测试文件，可重复；名字可省略 _test.dart
#   --plugin         额外跑 scoped_file_access/example 的插件集成测试
#   --keep-going     某个文件失败后继续跑其余的（默认也是继续，末尾统一汇总）
#   --no-pub         跳过 pub get（依赖没变时可省十几秒）
#   --uninstall      跑完卸载 app（默认**不**卸载，见下方说明）
#   -h, --help       帮助
#
# 默认带 --no-uninstall：卸载会连同 app 数据一起清掉，手动添加的根目录、
# SAF 授权、书签全部丢失，下一次想接着手动验证就得从头再来。保留安装后，
# 数据跨多次测试累积，只有想从干净状态开始时才加 --uninstall。
#
# 退出码：全部通过为 0，有任一失败为 1。
# ==============================================================================

set -eo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"
cd "$PROJECT_ROOT"

LOG_DIR="$PROJECT_ROOT/build/integration_test_logs"
mkdir -p "$LOG_DIR"

# --- 参数默认值 --------------------------------------------------------------
TARGET=""
DEVICE_OVERRIDE=""
FILES=()
WITH_PLUGIN=false
SKIP_PUB=false
KEEP_GOING=true
KEEP_INSTALLED=true

# --- 输出辅助 ----------------------------------------------------------------
BOLD=$'\033[1m'; DIM=$'\033[2m'; RED=$'\033[31m'; GREEN=$'\033[32m'
YELLOW=$'\033[33m'; CYAN=$'\033[36m'; RESET=$'\033[0m'

say()  { echo "${CYAN}${BOLD}▸${RESET} $*"; }
ok()   { echo "${GREEN}✅${RESET} $*"; }
warn() { echo "${YELLOW}⚠️ ${RESET} $*"; }
fail() { echo "${RED}❌${RESET} $*"; }

usage() {
  sed -n '3,30p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit 0
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage ;;
    --device) DEVICE_OVERRIDE="$2"; shift 2 ;;
    --file) FILES+=("$2"); shift 2 ;;
    --plugin) WITH_PLUGIN=true; shift ;;
    --no-pub) SKIP_PUB=true; shift ;;
    --uninstall) KEEP_INSTALLED=false; shift ;;
    --keep-going) KEEP_GOING=true; shift ;;
    list|ios|android|macos|all)
      TARGET="$1"; shift ;;
    *)
      fail "未知参数：$1"
      echo "试试 ./scripts/integration_test.sh --help"
      exit 2 ;;
  esac
done

# --- 环境准备 ----------------------------------------------------------------

# flutter 不在 PATH 时自动补上（这台机器装在 ~/flutter）
if ! command -v flutter >/dev/null 2>&1; then
  if [[ -x "$HOME/flutter/bin/flutter" ]]; then
    export PATH="$HOME/flutter/bin:$PATH"
  else
    fail "找不到 flutter，也没有 \$HOME/flutter/bin/flutter"
    exit 1
  fi
fi

# 集成测试要经由本地回环的 WebSocket 连 debug 服务，代理会把这条连接拦掉，
# 表现成「Unable to start the app / log reader stopped unexpectedly」，看着像构建失败。
unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy ALL_PROXY all_proxy no_proxy NO_PROXY 2>/dev/null || true

# --no-uninstall 是较新的 flutter test 选项，老版本没有。探测一次，没有就退回
# 老行为并提示（那种情况下 app 数据留不住，只能靠测试自己准备数据）。
KEEP_FLAG_SUPPORTED=false
if flutter test --help 2>/dev/null | grep -q -- '--\[no-\]uninstall'; then
  KEEP_FLAG_SUPPORTED=true
fi
if [[ "$KEEP_INSTALLED" == true && "$KEEP_FLAG_SUPPORTED" != true ]]; then
  warn "当前 flutter 不支持 --no-uninstall，测试后 app 仍会被卸载"
fi

devices_json() {
  flutter devices --machine 2>/dev/null
}

# 打印设备表
print_devices() {
  devices_json | python3 -c '
import json, sys
try:
    devs = json.load(sys.stdin)
except Exception:
    print("  (flutter devices 没有返回可解析的结果)")
    sys.exit(0)
rows = []
for d in devs:
    tp = d.get("targetPlatform", "")
    plat = ("ios" if tp.startswith("ios")
            else "android" if tp.startswith("android")
            else "macos" if tp == "darwin"
            else "web" if tp.startswith("web")
            else tp or "?")
    if plat in ("ios", "android", "macos"):
        rows.append((plat, d.get("name", "?"), d.get("id", "?"),
                     d.get("sdk", ""), "模拟器" if d.get("emulator") else "真机",
                     "支持" if d.get("isSupported") else "不支持"))
if not rows:
    print("  (没有连接到 iOS / Android / macOS 设备)")
for r in sorted(rows):
    print("  {:8} {:22} {:40} {:26} {} {}".format(*r))
'
}

# 选设备：$1 平台前缀，$2 指定 id（可空），输出 id
pick_device() {
  local platform="$1"
  local prefer="$2"
  devices_json | python3 -c '
import json, sys
platform, prefer = sys.argv[1], sys.argv[2]
try:
    devs = json.load(sys.stdin)
except Exception:
    sys.exit(1)
if platform == "macos":
    cands = [d for d in devs
             if d.get("isSupported")
             and d.get("targetPlatform") == "darwin"]
else:
    cands = [d for d in devs
             if d.get("isSupported")
             and d.get("targetPlatform", "").startswith(platform)]
if prefer:
    cands = [d for d in cands if d.get("id") == prefer]
if not cands:
    sys.exit(1)
# 真机优先：iOS 的 security-scoped bookmark 在模拟器上行为不同，能真机就真机
cands.sort(key=lambda d: (bool(d.get("emulator")), d.get("id", "")))
print(cands[0]["id"])
' "$platform" "$prefer"
}

# 默认测试文件（目录名 -> 文件列表）
default_files() {
  case "$1" in
    ios)
      echo "integration_test/apple_file_access_ios_test.dart"
      echo "integration_test/folder_playback_test.dart" ;;
    android)
      echo "integration_test/android_scoped_file_access_test.dart"
      echo "integration_test/folder_playback_test.dart" ;;
    macos)
      echo "integration_test/apple_file_access_macos_test.dart"
      echo "integration_test/folder_playback_test.dart" ;;
  esac
}

resolve_file() {
  local name="$1"
  if [[ -f "$name" ]]; then echo "$name"; return 0; fi
  if [[ -f "integration_test/$name" ]]; then echo "integration_test/$name"; return 0; fi
  if [[ -f "integration_test/${name}_test.dart" ]]; then
    echo "integration_test/${name}_test.dart"; return 0
  fi
  return 1
}

# --- 运行 --------------------------------------------------------------------

PASS_LIST=()
FAIL_LIST=()
SKIP_LIST=()
START_ALL=$(date +%s)

run_one() {
  local device="$1"
  local file="$2"
  local label
  label="$(basename "$file")"
  local safe_name
  safe_name="${label//[^A-Za-z0-9._-]/_}"
  local log="$LOG_DIR/$(date +%Y%m%d-%H%M%S)_${safe_name}.log"

  echo ""
  say "跑 $label  ${DIM}(device=$device)${RESET}"
  local started
  started=$(date +%s)

  local pub_flag=()
  [[ "$SKIP_PUB" == true ]] && pub_flag+=(--no-pub)

  local keep_flag=()
  if [[ "$KEEP_INSTALLED" == true && "$KEEP_FLAG_SUPPORTED" == true ]]; then
    keep_flag+=(--no-uninstall)
  fi

  if flutter test "$file" -d "$device" "${pub_flag[@]}" "${keep_flag[@]}" 2>&1 | tee "$log"; then
    local dur=$(( $(date +%s) - started ))
    ok "$label  ${DIM}${dur}s${RESET}"
    PASS_LIST+=("$label (${dur}s)")
    return 0
  else
    local dur=$(( $(date +%s) - started ))
    fail "$label  ${DIM}${dur}s  日志：${log#"$PROJECT_ROOT"/}${RESET}"
    FAIL_LIST+=("$label")
    if [[ "$KEEP_GOING" != true ]]; then
      exit 1
    fi
    return 1
  fi
}

run_platform() {
  local platform="$1"
  local device
  device="$(pick_device "$platform" "$DEVICE_OVERRIDE")" || {
    fail "没有找到可用的 $platform 设备"
    echo ""
    echo "当前可见设备："
    print_devices
    echo ""
    echo "iOS 真机需要：数据线连接 + 开发者模式 + Xcode 里信任设备"
    echo "Android 真机需要：USB 调试 或 无线调试已配对"
    SKIP_LIST+=("$platform（无设备）")
    return 1
  }

  local files=()
  if [[ ${#FILES[@]} -gt 0 ]]; then
    for name in "${FILES[@]}"; do
      local resolved
      resolved="$(resolve_file "$name")" || {
        fail "找不到测试文件：$name"
        return 1
      }
      files+=("$resolved")
    done
  else
    while IFS= read -r line; do files+=("$line"); done < <(default_files "$platform")
  fi

  if [[ ${#files[@]} -eq 0 ]]; then
    warn "$platform 没有登记默认测试文件"
    return 0
  fi

  say "$platform 设备：$device"
  for file in "${files[@]}"; do
    run_one "$device" "$file" || true
  done
}

run_plugin() {
  local platform="$1"
  local example_root="$PROJECT_ROOT/scoped_file_access/example"
  if [[ ! -d "$example_root/integration_test" ]]; then
    warn "插件 example 里没有 integration_test，跳过"
    return 0
  fi
  local device
  device="$(pick_device "$platform" "$DEVICE_OVERRIDE")" || return 0

  echo ""
  say "插件 example 集成测试（$platform / device=$device）"
  local started log
  started=$(date +%s)
  log="$LOG_DIR/$(date +%Y%m%d-%H%M%S)_plugin_example.log"
  if ( cd "$example_root" && flutter test integration_test -d "$device" 2>&1 | tee "$log" ); then
    ok "plugin_example  ${DIM}$(( $(date +%s) - started ))s${RESET}"
    PASS_LIST+=("plugin_example (${platform})")
  else
    fail "plugin_example  日志：${log#"$PROJECT_ROOT"/}"
    FAIL_LIST+=("plugin_example (${platform})")
  fi
}

summary() {
  local total=$(( $(date +%s) - START_ALL ))
  echo ""
  echo "──────────────────────────────────────────────────────────"
  echo "${BOLD}集成测试汇总${RESET}  ${DIM}耗时 ${total}s  |  日志：${LOG_DIR#"$PROJECT_ROOT"/}${RESET}"
  echo "──────────────────────────────────────────────────────────"
  local item
  for item in "${PASS_LIST[@]+"${PASS_LIST[@]}"}"; do
    echo "  ${GREEN}PASS${RESET}  $item"
  done
  for item in "${FAIL_LIST[@]+"${FAIL_LIST[@]}"}"; do
    echo "  ${RED}FAIL${RESET}  $item"
  done
  for item in "${SKIP_LIST[@]+"${SKIP_LIST[@]}"}"; do
    echo "  ${YELLOW}SKIP${RESET}  $item"
  done
  echo "──────────────────────────────────────────────────────────"
  echo "  ${GREEN}通过 ${#PASS_LIST[@]}${RESET} / ${RED}失败 ${#FAIL_LIST[@]}${RESET} / ${YELLOW}跳过 ${#SKIP_LIST[@]}${RESET}"

  if [[ ${#FAIL_LIST[@]} -gt 0 ]]; then
    echo ""
    warn "失败用例的关键输出（grep 出来的，完整日志见上面路径）"
    for item in "${FAIL_LIST[@]}"; do
      local base="${item%% *}"
      local latest
      latest="$(ls -t "$LOG_DIR"/*"${base}"*.log 2>/dev/null | head -1 || true)"
      [[ -z "$latest" ]] && continue
      echo ""
      echo "  ${BOLD}$item${RESET}"
      rg -n "Expected:|Actual:|Which:|TestFailure|EXCEPTION CAUGHT|Error:|error •" "$latest" 2>/dev/null \
        | head -12 | sed 's/^/    /' || true
    done
    return 1
  fi
  return 0
}

# --- 入口 --------------------------------------------------------------------

case "$TARGET" in
  ""|list)
    echo "${BOLD}可用设备${RESET}"
    print_devices
    echo ""
    echo "${BOLD}已登记的集成测试${RESET}"
    for plat in ios android macos; do
      while IFS= read -r f; do
        if [[ -f "$f" ]]; then
          echo "  $plat  ${DIM}$f${RESET}"
        fi
      done < <(default_files "$plat")
    done
    echo ""
    echo "用法：./scripts/integration_test.sh ios|android|all|macos"
    [[ -z "$TARGET" ]] && exit 0 || exit 0
    ;;
  ios)
    if [[ "$SKIP_PUB" != true && ! -f ".dart_tool/package_config.json" ]]; then
      say "依赖未解析，先 pub get"
      flutter pub get
    fi
    run_platform ios || true
    [[ "$WITH_PLUGIN" == true ]] && run_plugin ios
    summary
    ;;
  android)
    if [[ "$SKIP_PUB" != true && ! -f ".dart_tool/package_config.json" ]]; then
      say "依赖未解析，先 pub get"
      flutter pub get
    fi
    run_platform android || true
    [[ "$WITH_PLUGIN" == true ]] && run_plugin android
    summary
    ;;
  macos)
    run_platform macos || true
    summary
    ;;
  all)
    if [[ "$SKIP_PUB" != true && ! -f ".dart_tool/package_config.json" ]]; then
      say "依赖未解析，先 pub get"
      flutter pub get
    fi
    run_platform ios || true
    echo ""
    say "—— iOS 结束，切到 Android ——"
    run_platform android || true
    [[ "$WITH_PLUGIN" == true ]] && run_plugin android
    summary
    ;;
esac
