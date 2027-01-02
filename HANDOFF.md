# Handoff — 2027-01-01

## Goal

Add a Claude Code hook that detects banned phrases and rewrites responses, and preserve existing local Claude settings and shell changes.

## Current status

The banned-phrases hook and its list are untracked. Claude settings, settings tests, and zsh/zprofile have uncommitted changes, some of which predate that session.

Files included from the working tree:
- claude/settings.json
- tests/test_claude_settings.sh
- zsh/zprofile
- bin/claude-guard-phrases
- bin/hermit
- bin/hermit-stable
- claude/banned-phrases.txt

- Repository: /Users/matthew/dotfiles
- Previous branch: main
- Handoff branch: handoff/dotfiles-settings-2027-01-01
- Claude session: e89f6888-9e37-4994-bf8f-b78add1e3e35
- Claude session title: Banned phrases list via hooks

## NAS transcript

/Volumes/Matthew/backups/claude-code-2027-01-01/local/home/.claude/projects/-Users-matthew-code-bostonaholic-skills--claude-worktrees-feel-alive-skill-naming-a815d3/e89f6888-9e37-4994-bf8f-b78add1e3e35.jsonl

## Next step

Review the combined settings changes, run tests/test_claude_settings.sh, and open a pull request for the changes to keep.
