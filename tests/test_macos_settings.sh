#!/bin/bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRATCH="$(mktemp -d)"
trap 'rm -rf "$SCRATCH"' EXIT

# Only the stubs are on PATH. defaults reads both true and integer 1 as "1".
mkdir "$SCRATCH/bin"
cat > "$SCRATCH/bin/defaults" <<'STUB'
#!/bin/bash
set -euo pipefail
file="$HOME/$2.$3"
case "$1" in
    read)
        [[ -f "$file" ]] || exit 1
        echo "$(<"$file")"
        ;;
    write)
        echo "defaults $*" >> "$HOME/calls"
        echo "${5/true/1}" > "$file"
        ;;
    *) exit 1 ;;
esac
STUB

cat > "$SCRATCH/bin/killall" <<'STUB'
#!/bin/bash
echo "killall $*" >> "$HOME/calls"
STUB
chmod +x "$SCRATCH/bin/defaults" "$SCRATCH/bin/killall"

run_settings() {
    : > "$SCRATCH/calls"
    env -i HOME="$SCRATCH" PATH="$SCRATCH/bin" "$REPO_ROOT/macos/macos" </dev/null
    diff -u - "$SCRATCH/calls"
}

echo "First run applies all settings and restarts Dock once"
run_settings <<'EXPECTED'
defaults write -g KeyRepeat -int 1
defaults write com.apple.universalaccess reduceTransparency -bool true
defaults write com.apple.universalaccess reduceMotion -bool true
defaults write com.apple.Accessibility EnhancedBackgroundContrastEnabled -int 1
defaults write com.apple.Accessibility ReduceMotionEnabled -int 1
killall Dock
EXPECTED

echo "Matching settings require no writes or restart"
run_settings </dev/null

echo "Changing only KeyRepeat leaves Dock running"
echo 2 > "$SCRATCH/-g.KeyRepeat"
run_settings <<'EXPECTED'
defaults write -g KeyRepeat -int 1
EXPECTED

echo "One disabled accessibility setting requires one write and restart"
echo 0 > "$SCRATCH/com.apple.universalaccess.reduceMotion"
run_settings <<'EXPECTED'
defaults write com.apple.universalaccess reduceMotion -bool true
killall Dock
EXPECTED
