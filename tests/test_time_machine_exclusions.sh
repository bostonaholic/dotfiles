#!/bin/bash
set -euo pipefail

[[ "$OSTYPE" == darwin* ]] || exit 0

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRATCH="$(mktemp -d)"
trap 'rm -rf "$SCRATCH"' EXIT
mkdir "$SCRATCH/bin" "$SCRATCH/agent work" "$SCRATCH/code"
cat > "$SCRATCH/dotfiles.yaml" <<'YAML'
macos:
  time_machine_exclusions:
    - ~/agent work
    - ~/absent
    - ~/code
YAML

cat > "$SCRATCH/bin/tmutil" <<'STUB'
#!/bin/bash
set -euo pipefail
[[ $# == 2 && -d "$2" ]] || exit 2
echo "$1 $2" >> "$HOME/calls"
case "$1" in
    isexcluded)
        [[ "${FAIL:-}" != query ]] || exit 3
        if [[ -f "$2/excluded" ]]; then
            echo "[Excluded]  $2"
        else
            echo "[Included]  $2"
        fi
        ;;
    addexclusion)
        [[ "${FAIL:-}" != add ]] || exit 4
        if [[ "${FAIL:-}" != verify ]]; then
            : > "$2/excluded"
        fi
        ;;
    *) exit 2 ;;
esac
STUB
chmod +x "$SCRATCH/bin/tmutil"

run_installer() {
    : > "$SCRATCH/calls"
    env -i HOME="$SCRATCH" PATH="$SCRATCH/bin:$(dirname "$(command -v yq)"):/usr/bin:/bin" \
        DOTFILES_DIR="$SCRATCH" "$@" "$REPO_ROOT/scripts/install_time_machine_exclusions" </dev/null
}

echo "Dry run previews existing folders without writes"
output=$(run_installer DRY_RUN=1)
[[ "$output" == *"[DRY RUN] Would exclude $SCRATCH/agent work"* ]]
diff -u - "$SCRATCH/calls" <<EXPECTED
isexcluded $SCRATCH/agent work
isexcluded $SCRATCH/code
EXPECTED

echo "Query, write and verification errors fail the installer"
for failure in query add verify; do
    if output=$(run_installer FAIL="$failure" 2>&1); then
        echo "Expected failure during $failure"
        exit 1
    else
        status=$?
    fi
    case "$failure" in
        query) [[ "$status" == 3 ]] ;;
        add) [[ "$status" == 4 ]] ;;
        verify) [[ "$output" == *"Time Machine exclusion failed for $SCRATCH/agent work: [Included]"* ]] ;;
    esac
done

echo "Exclude and verify each existing folder, skipping the missing one"
run_installer
diff -u - "$SCRATCH/calls" <<EXPECTED
isexcluded $SCRATCH/agent work
addexclusion $SCRATCH/agent work
isexcluded $SCRATCH/agent work
isexcluded $SCRATCH/code
addexclusion $SCRATCH/code
isexcluded $SCRATCH/code
EXPECTED

echo "Second run only checks status"
run_installer
diff -u - "$SCRATCH/calls" <<EXPECTED
isexcluded $SCRATCH/agent work
isexcluded $SCRATCH/code
EXPECTED
