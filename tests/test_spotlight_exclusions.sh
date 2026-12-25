#!/bin/bash
# Check Spotlight status against a scratch plist and isolated search results.
set -euo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/scripts/install_spotlight_exclusions"
if [[ "$OSTYPE" != darwin* ]]; then
    echo "SKIP Spotlight exclusions (not macOS)"
    exit 0
fi

scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
home=$(cd "$scratch" && pwd -P)
mkdir -p "$home/bin" "$home/code/sub folder" "$home/code2" "$home/search" "$home/sample/nested" "$home/unknown"
mkdir "$home/trailing" "$home/firmlink"
ln -s "$home/code" "$home/alias"
touch "$home/sample/nested/a file" "$home/unknown/file"
ln -s "$home/sample/nested/a file" "$home/unknown/link"
# Spotlight stores types that cannot be converted to JSON alongside Exclusions.
plist="$home/config.plist"
plutil -create binary1 "$plist"
plutil -insert ConfigurationModificationDate -date '2026-01-01T00:00:00Z' "$plist"
plutil -insert StoreData -data YWJj "$plist"
cp "$plist" "$home/empty.plist"
paths=$(jq -cn --arg home "$home" '["\($home)/code", "\($home)/trailing/", "/System/Volumes/Data\($home)/firmlink"]')
plutil -insert Exclusions -json "$paths" "$plist"

cat > "$home/bin/open" <<'STUB'
#!/bin/bash
echo "$*" >> "$HOME/opened"
STUB
cat > "$home/bin/sudo" <<'STUB'
#!/bin/bash
echo "$*" >> "$HOME/calls"
if [[ "$*" != "-n plutil -convert xml1 -o - $SPOTLIGHT_PLIST" ]]; then
    touch "$HOME/invalid"
    exit 1
fi
[[ -f "$HOME/authorized" ]] || exit 1
plutil -convert xml1 -o - "$HOME/config.plist"
STUB
cat > "$home/bin/mdfind" <<'STUB'
#!/bin/bash
if [[ "$1" == -onlyin && "$2" == "$HOME/search" ]]; then
    # More results than fit in the pipe to head.
    yes "$HOME/search/item" | head -n 10000
fi
STUB
cat > "$home/bin/mdls" <<'STUB'
#!/bin/bash
if [[ $# != 1 || ! -f "$1" || -L "$1" ]]; then
    touch "$HOME/invalid"
    exit 1
fi
if [[ "$1" == "$HOME/sample/nested/a file" ]]; then
    echo 'kMDItemContentType    = "public.text"'
else
    echo 'kMDItemContentTypeTree = ('
fi
STUB
chmod +x "$home/bin/"*

# Every case runs in an empty environment, without terminal input.
run_script() {
    local expected=$1 config=$2 dry_run=${3-1} status=0
    printf '%s\n' "$config" > "$home/dotfiles.yaml"
    output=$(env -i HOME="$home" PATH="$home/bin:$PATH" DOTFILES_DIR="$home" \
        SPOTLIGHT_PLIST="$plist" DRY_RUN="$dry_run" VERBOSE=1 \
        /bin/bash "$SCRIPT" </dev/null 2>&1) || status=$?
    echo "$output"
    [[ $status == "$expected" && ! -e "$home/invalid" ]]
    if [[ -n "$dry_run" ]]; then
        [[ ! -e "$home/opened" ]]
    else
        [[ $(cat "$home/opened") == "x-apple.systempreferences:com.apple.Spotlight-Settings.extension" ]]
    fi
}

run_script 1 'macos:
  spotlight_exclusions: [~/code, ~/alias/sub folder, ~/code2, ~/trailing, ~/firmlink, ~/absent]'
grep -Eq "excluded +$home/code$" <<<"$output"
grep -Eq "excluded +$home/alias/sub folder$" <<<"$output"
grep -Eq "excluded +$home/trailing$" <<<"$output"
grep -Eq "excluded +$home/firmlink$" <<<"$output"
grep -Eq "missing +$home/code2$" <<<"$output"
grep -Fq "skipping: $home/absent" <<<"$output"
grep -Fq '[DRY RUN] Would open System Settings' <<<"$output"
grep -Fq 'Search Privacy' <<<"$output"
grep -Fq 'Cmd+Shift+.' <<<"$output"
grep -Eq "^ +$home/code2$" <<<"$output"
[[ ! -e "$home/calls" ]]

all='macos: {spotlight_exclusions: [~/code, ~/code/sub folder]}'
run_script 0 "$all"
[[ $(grep -c 'excluded ' <<<"$output") == 2 && "$output" != *'Search Privacy'* ]]

plist="$home/unreadable.plist"
run_script 1 'macos: {spotlight_exclusions: [~/search, ~/sample]}'
grep -Eq "indexed +$home/search$" <<<"$output"
grep -Eq "indexed +$home/sample$" <<<"$output"
[[ $(grep -c 'VolumeConfiguration.plist' <<<"$output") == 1 ]]
[[ $(cat "$home/calls") == "-n plutil -convert xml1 -o - $plist" ]]

run_script 0 'macos: {spotlight_exclusions: [~/unknown]}'
grep -Eq "unverifiable +$home/unknown$" <<<"$output"
grep -Fq 'Search Privacy' <<<"$output"

touch "$home/authorized"
run_script 0 "$all"
[[ $(grep -c 'excluded ' <<<"$output") == 2 && "$output" != *'Search Privacy'* ]]

for config in 'macos: {spotlight_exclusions: []}' 'symlinks: {}'; do
    run_script 0 "$config"
    grep -Fq 'No folders listed under macos.spotlight_exclusions' <<<"$output"
done

plist="$home/empty.plist"
run_script 1 'macos: {spotlight_exclusions: [~/code]}' ""
grep -Eq "missing +$home/code$" <<<"$output"
[[ "$output" != *'VolumeConfiguration.plist'* ]]
echo "PASS Spotlight exclusions"
