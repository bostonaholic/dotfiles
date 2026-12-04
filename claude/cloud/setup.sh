#!/usr/bin/env bash
################################################################################
# claude/cloud/setup.sh - rebuild ~/.claude inside a Claude Code cloud VM
#
# DESCRIPTION:
#   Cloud sessions load only what the repo commits, not ~/.claude. Run this as
#   a cloud environment's setup script to install the same CLAUDE.md,
#   settings, plugins, skills and commit signing as this Mac.
#
#   Requires these environment variables, set in the cloud environment:
#     GIT_SIGNING_KEY_B64  base64 of the claude-cloud ed25519 private key
#     GIT_USER_NAME        git user.name
#     GIT_USER_EMAIL       git user.email
#
# USAGE:
#   curl -fsSL https://raw.githubusercontent.com/bostonaholic/dotfiles/main/claude/cloud/setup.sh | bash
################################################################################

set -euo pipefail

: "${GIT_SIGNING_KEY_B64:?set GIT_SIGNING_KEY_B64 in the cloud environment}"
: "${GIT_USER_NAME:?set GIT_USER_NAME in the cloud environment}"
: "${GIT_USER_EMAIL:?set GIT_USER_EMAIL in the cloud environment}"

DOTFILES="$HOME/dotfiles"
CLAUDE_DIR="$HOME/.claude"
SIGNING_KEY="$HOME/.ssh/git-signing-ed25519"

command -v jq >/dev/null || { apt-get update -qq && apt-get install -y -qq jq; }

rm -rf "$DOTFILES"
git clone --quiet --depth 1 https://github.com/bostonaholic/dotfiles "$DOTFILES"

mkdir -p "$CLAUDE_DIR/skills" "$HOME/.ssh"
ln -sfn "$DOTFILES/agents/AGENTS.md" "$CLAUDE_DIR/CLAUDE.md"

jq --arg bin "$DOTFILES/bin" '
  {
    env: (.env | del(.ANTHROPIC_BASE_URL)),
    permissions: {deny: .permissions.deny, allow: .permissions.allow},
    model, alwaysThinkingEnabled, effortLevel, modelSettings,
    hooks: {PreToolUse: [{matcher: "Bash", hooks: [
      {type: "command", command: "\($bin)/claude-guard-pr-base"},
      {type: "command", command: "\($bin)/claude-guard-acceptance"}
    ]}]}
  }' "$DOTFILES/claude/settings.json" > "$CLAUDE_DIR/settings.json"

failed=()
while read -r repo; do
  claude plugin marketplace add "$repo" >/dev/null || failed+=("marketplace $repo")
done < <(jq -r '.extraKnownMarketplaces[].source
  | if .source == "github" then .repo
    elif .path | endswith("/bostonaholic/team") then "bostonaholic/team"
    else empty end' "$DOTFILES/claude/settings.json")

while read -r plugin; do
  claude plugin install "$plugin" >/dev/null || failed+=("plugin $plugin")
done < <(jq -r '.enabledPlugins | to_entries[] | select(.value) | .key' \
  "$DOTFILES/claude/settings.json")

(cd "$DOTFILES" && ./Skillfile >/dev/null) || failed+=("Skillfile")
for skill in "$DOTFILES"/agents/skills/*/; do
  ln -sfn "${skill%/}" "$CLAUDE_DIR/skills/$(basename "$skill")"
done

printf '%s' "$GIT_SIGNING_KEY_B64" | base64 -d > "$SIGNING_KEY"
chmod 600 "$SIGNING_KEY"
ssh-keygen -y -f "$SIGNING_KEY" > "$SIGNING_KEY.pub"

git config --global user.name "$GIT_USER_NAME"
git config --global user.email "$GIT_USER_EMAIL"
git config --global gpg.format ssh
git config --global user.signingkey "$SIGNING_KEY"
git config --global commit.gpgsign true
git config --global tag.gpgSign true
git config --global tag.forceSignAnnotated true
git config --global gpg.ssh.allowedSignersFile "$DOTFILES/git/allowed_signers"

if ((${#failed[@]})); then
  printf 'claude cloud setup: failed to install: %s\n' "${failed[@]}" >&2
fi
echo "claude cloud setup: done"
