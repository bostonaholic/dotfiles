#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT="$REPO_ROOT/bin/stay-awake"
TEST_DIR=$(mktemp -d)
trap 'rm -rf "$TEST_DIR"' EXIT

failures=0

make_stubs() {
  local dir="$1"
  mkdir -p "$dir/bin"
  cat >"$dir/bin/pmset" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
case "$*" in
  "-g custom")
    cat "$STUB_DIR/pmset-custom"
    ;;
  "-g")
    cat "$STUB_DIR/pmset-live"
    ;;
  "-g batt")
    cat "$STUB_DIR/pmset-batt"
    ;;
  *)
    printf 'pmset %s\n' "$*" >>"$STUB_DIR/calls"
    ;;
esac
EOF
  cat >"$dir/bin/sudo" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf 'sudo %s\n' "$*" >>"$STUB_DIR/calls"
EOF
  chmod +x "$dir/bin/pmset" "$dir/bin/sudo"
}

seed_clean_ac() {
  local dir="$1"
  cat >"$dir/pmset-custom" <<'EOF'
Battery Power:
 sleep                1
 womp                 0
 disksleep            10
 standby              1
AC Power:
 sleep                0
 womp                 1
 tcpkeepalive         1
 disksleep            0
 standby              0
EOF
  cat >"$dir/pmset-live" <<'EOF'
System-wide power settings:
 SleepDisabled        1
Currently in use:
 sleep                0
EOF
  cat >"$dir/pmset-batt" <<'EOF'
Now drawing from 'AC Power'
 -InternalBattery-0	95%; charged; 0:00 remaining present: true
EOF
}

run_cmd() {
  local dir="$1"
  shift
  set +e
  STUB_DIR="$dir" PATH="$dir/bin:/usr/bin:/bin" "$SCRIPT" "$@" >"$dir/stdout" 2>"$dir/stderr"
  rc=$?
  set -e
}

assert_eq() {
  if [ "$1" != "$2" ]; then
    printf 'FAIL %s: expected [%s], got [%s]\n' "$3" "$2" "$1" >&2
    failures=$((failures + 1))
  fi
}

assert_contains() {
  if ! grep -qF -- "$2" "$1"; then
    printf 'FAIL %s: missing [%s] in:\n%s\n' "$3" "$2" "$(cat "$1")" >&2
    failures=$((failures + 1))
  fi
}

case_status_clean() {
  local d="$TEST_DIR/status-clean"
  make_stubs "$d"
  seed_clean_ac "$d"
  run_cmd "$d"
  assert_eq "$rc" 0 "status-clean exit"
  assert_contains "$d/stdout" "Lid close:             Mac stays awake" "status-clean lid-close"
  assert_contains "$d/stdout" "Ready for unattended runner operation." "status-clean ready"
}

case_status_warns_on_gaps_and_battery_risk() {
  local d="$TEST_DIR/status-warn"
  make_stubs "$d"
  seed_clean_ac "$d"
  cat >"$d/pmset-custom" <<'EOF'
AC Power:
 sleep                1
 womp                 0
 tcpkeepalive         0
 disksleep            10
 standby              1
EOF
  cat >"$d/pmset-batt" <<'EOF'
Now drawing from 'Battery Power'
 -InternalBattery-0	60%; discharging; 5:00 remaining present: true
EOF
  run_cmd "$d" status
  assert_eq "$rc" 0 "status-warn exit"
  assert_contains "$d/stdout" "Mac stays awake with the lid closed while on Battery Power" "status-warn battery risk"
  assert_contains "$d/stdout" "Mac sleep on AC: after 1 min (want never)" "status-warn sleep"
  assert_contains "$d/stdout" "Wake for network on AC: off (want on)" "status-warn womp"
  assert_contains "$d/stdout" "Network keepalive on AC: off (want on)" "status-warn tcpkeepalive"
  assert_contains "$d/stdout" "Disk sleep on AC: after 10 min (recommend never)" "status-warn disksleep"
  assert_contains "$d/stdout" "Deep-sleep standby on AC: on (recommend off)" "status-warn standby"
}

case_on_applies_ac_and_disablesleep_on_ac_power() {
  local d="$TEST_DIR/on-ac"
  make_stubs "$d"
  seed_clean_ac "$d"
  run_cmd "$d" on
  assert_eq "$rc" 0 "on-ac exit"
  assert_contains "$d/calls" "sudo pmset -c sleep 0 womp 1 tcpkeepalive 1 disksleep 0 standby 0" "on-ac ac pmset"
  assert_contains "$d/calls" "sudo pmset -a disablesleep 1" "on-ac disablesleep"
  assert_contains "$d/stdout" "stay-awake off" "on-ac bag reminder"
}

case_on_refuses_on_battery_unless_forced() {
  local d="$TEST_DIR/on-battery"
  make_stubs "$d"
  seed_clean_ac "$d"
  cat >"$d/pmset-batt" <<'EOF'
Now drawing from 'Battery Power'
 -InternalBattery-0	70%; discharging; 6:00 remaining present: true
EOF
  run_cmd "$d" on
  assert_eq "$rc" 1 "on-battery exit"
  if [ -e "$d/calls" ]; then
    printf 'FAIL on-battery: expected no sudo calls, got:\n%s\n' "$(cat "$d/calls")" >&2
    failures=$((failures + 1))
  fi
  assert_contains "$d/stderr" "Battery Power" "on-battery stderr"

  run_cmd "$d" on --force
  assert_eq "$rc" 0 "on-battery-force exit"
  assert_contains "$d/calls" "sudo pmset -a disablesleep 1" "on-battery-force disablesleep"
}

case_off_reenables_sleep() {
  local d="$TEST_DIR/off"
  make_stubs "$d"
  seed_clean_ac "$d"
  run_cmd "$d" off
  assert_eq "$rc" 0 "off exit"
  assert_eq "$(cat "$d/calls")" "sudo pmset -a disablesleep 0" "off sudo call"
}

case_ac_hardens_without_disablesleep() {
  local d="$TEST_DIR/ac"
  make_stubs "$d"
  seed_clean_ac "$d"
  run_cmd "$d" ac
  assert_eq "$rc" 0 "ac exit"
  assert_eq "$(cat "$d/calls")" "sudo pmset -c sleep 0 womp 1 tcpkeepalive 1 disksleep 0 standby 0" "ac sudo call"
}

case_unknown_arg_exits_2() {
  local d="$TEST_DIR/bad-arg"
  make_stubs "$d"
  seed_clean_ac "$d"
  run_cmd "$d" bogus
  assert_eq "$rc" 2 "bad-arg exit"
}

case_status_clean
case_status_warns_on_gaps_and_battery_risk
case_on_applies_ac_and_disablesleep_on_ac_power
case_on_refuses_on_battery_unless_forced
case_off_reenables_sleep
case_ac_hardens_without_disablesleep
case_unknown_arg_exits_2

if [ "$failures" -gt 0 ]; then
  printf '%d failure(s)\n' "$failures" >&2
  exit 1
fi
