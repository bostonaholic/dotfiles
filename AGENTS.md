# AI Coding Assistant Guide

Personal dotfiles managed via declarative YAML configuration. All changes flow
through `dotfiles.yaml` and `install.sh`.

Read [VISION.md](VISION.md) before proposing a change. Every change must meet
its "What a change must do" list and stay clear of "What does not belong".

## Quick Reference Commands

```bash
# Preview changes (always run first)
./install.sh --dry-run

# Apply symlink changes only
./install.sh --only symlinks

# Full installation
./install.sh -fy

# Update everything
./update.sh

# Validate shell scripts
shellcheck scripts/*
```

## File Locations

| Purpose | Location |
| ------- | -------- |
| Central config | `dotfiles.yaml` |
| Homebrew packages | `Brewfile` |
| Shell config | `zsh/zshenv` (env vars, every shell), `zsh/path.zsh` (PATH, sourced by `zshenv` and `zprofile`), `zsh/zshrc` (interactive: history, keys, aliases) |
| Git config | `git/config` |
| Claude agents | [bostonaholic/skills](https://github.com/bostonaholic/skills) repo, `agents/*.md` |
| Agent skills (personal) | [bostonaholic/skills](https://github.com/bostonaholic/skills) repo |
| Skill sources (personal + third-party) | `Skillfile` |
| Agent skills (kept in this repo) | `agents/skills/*/SKILL.md` |
| Obsidian skills | `obsidian/skills/*/SKILL.md` |
| Install scripts | `scripts/install_*` |
| Fresh-machine bootstrap (dotfiles.bostonaholic.dev) | `bootstrap.sh`, `site/`, `.github/workflows/pages.yml` |
| Time Machine exclusions | `dotfiles.yaml` under `macos.time_machine_exclusions` |
| macOS Full Disk Access allowlist | `dotfiles.yaml` under `macos.full_disk_access` |
| Spotlight exclusions | `dotfiles.yaml` under `macos.spotlight_exclusions` |

## Modification Workflow

### Adding a New Dotfile

1. Create the config file in appropriate directory
2. Add symlink entry to `dotfiles.yaml` under `symlinks:`
3. Run `./install.sh --only symlinks`
4. Commit both files

### Adding a Homebrew Package

1. Edit `Brewfile` with the package
2. Run `brew bundle`
3. Commit `Brewfile`

### Adding an npm Global Package

1. Add package name to `packages.npm.global_packages` in `dotfiles.yaml`
2. Run `./install.sh --only npm`
3. Commit `dotfiles.yaml`

### Adding a Claude Plugin

1. Add plugin to `packages.claude.plugins` in `dotfiles.yaml`
2. Run `./scripts/install_claude_plugins`
3. Commit `dotfiles.yaml`

### Adding an Agent Skill

1. Add an `npx skills add` line to `Skillfile`
2. Run `./Skillfile`
3. Commit `Skillfile`

### Allowlisting an App for macOS Privacy Prompts

When "X would like to access data from other apps" keeps appearing:

1. Find the responsible app:
   `/usr/bin/log show --last 1d --style compact --predicate 'process == "tccd" AND eventMessage CONTAINS "AUTHREQ_PROMPTING"'`
   (`responsible_path=` is the app; `binary_path=` is the child that tripped it)
2. Add the app's `.app` path to `macos.full_disk_access` in `dotfiles.yaml`
3. Run `./scripts/install_macos_permissions`, follow the printed steps, then
   Cmd+Q and relaunch the app
4. Commit `dotfiles.yaml`

### Excluding a Folder from Spotlight

1. Add the folder to `macos.spotlight_exclusions` in `dotfiles.yaml` in byte order.
2. Run `scripts/install_spotlight_exclusions` and follow the Search Privacy steps.
3. Verify with `sudo -v && scripts/install_spotlight_exclusions`.
4. Commit `dotfiles.yaml`.

## Anti-Patterns

| Do Not | Instead |
| ------ | ------- |
| Run `ln -s` directly | Add to `dotfiles.yaml`, run install.sh |
| Run `brew install X` | Add to `Brewfile`, run `brew bundle` |
| Run `npm install -g X` | Add to `dotfiles.yaml`, run install.sh |
| Run `npx skills add` ad hoc | Add to `Skillfile`, run `./Skillfile` |
| Edit files in `~/.config/` | Edit source files in repo, run install.sh |
| Create backup copies manually | install.sh handles backups automatically |
| Run `tccutil reset` or edit `TCC.db` | Add the app to `macos.full_disk_access`, toggle Full Disk Access in System Settings |
| Rely on `.metadata_never_index` in a folder or edit `VolumeConfiguration.plist` | Add the folder to `macos.spotlight_exclusions` and use Spotlight > Search Privacy |

## Shell Scripts

All scripts in `scripts/` must:

- Pass shellcheck validation (pre-commit hook)
- Be executable (`chmod +x`)
- Use `set -euo pipefail`

Run before committing:

```bash
shellcheck scripts/*
```

## Quality Gates

Pre-commit hooks run automatically. Manual checks:

```bash
# Shell script validation
shellcheck scripts/*.sh

# Markdown linting
markdownlint "**/*.md"
```

## Sorted Lists

Keep every list whose order has no effect in alphabetical (byte) order. In a
file that groups entries under comments, sort within each group.
`scripts/lint_sorted` names the lists it checks and runs in CI. Add a new
unordered list to it. Lists that run in sequence (`scripts.post_install`,
`PATH` entries, tmux plugins) are exempt.

## Directory Structure

```text
dotfiles/
  dotfiles.yaml     # Source of truth for all config
  install.sh        # Idempotent installer
  bootstrap.sh      # curl | bash entry point served at dotfiles.bostonaholic.dev
  site/             # Landing page + build that joins it with bootstrap.sh
  update.sh         # Pull updates, refresh packages
  Brewfile          # Homebrew packages
  scripts/          # Install and update scripts
  zsh/              # Shell configuration
  git/              # Git config and helpers
  agents/           # Cross-tool agent configuration
  obsidian/         # Obsidian vault configuration
    skills/         # Obsidian-only skills (symlinked to vault)
  claude/           # Claude Code configuration
    settings.json   # Claude Code settings
  vim/              # Vim configuration
  ruby/             # Ruby gems and pry config
  node/             # Node version config
  gpg/              # GPG agent config
```

## Claude Code Integration

Changes to `claude/` are immediately effective (symlinked to `~/.claude/`).

- Agents: ship with the `bostonaholic` plugin from `bostonaholic/skills`
- Settings: `claude/settings.json` - Preferences and hooks

Personal skills ship from [bostonaholic/skills](https://github.com/bostonaholic/skills)
as the `bostonaholic@skills` plugin, the dev CLI skill from
[bostonaholic/dev](https://github.com/bostonaholic/dev) as `dev@dev`, and Team
from [bostonaholic/team](https://github.com/bostonaholic/team) as
`team@team-dev`. Each installs with the harness's native plugin commands from
its GitHub marketplace, never from a local checkout. `dotfiles.yaml` declares
them per harness (`packages.claude`, `packages.codex`):
`scripts/install_{claude,codex}_plugins` registers the marketplaces and installs
the plugins, and `scripts/update_{claude,codex}_plugins` installs anything
missing, then updates every plugin to its latest release. `claude/settings.json`
declares the same marketplaces and enabled plugins, so installing leaves it
unchanged. Codex keeps its config in a machine-local `~/.codex/config.toml`
that dotfiles does not track. Antigravity has no native
remote install for Team, so dotfiles does not install it there.
Third-party skills in `Skillfile` retain their configured agent targets.
`~/.agents/skills/` and `~/.claude/skills/` are separate directories, not links
into this repository. To change a personal skill or Team, edit and release it
in its own repository; `update.sh` picks up the release. A machine set up before this layout runs
`scripts/migrate_native_plugins` once: it removes the stale local plugin
registration, retires the skill copies plugins now provide (and their skills lock entries), and installs. Obsidian-specific skills live in
`obsidian/skills/` and are symlinked only to the Obsidian vault.

## Commit Conventions

Follow conventional commits observed in this repo:

- `feat(scope):` - New feature
- `fix(scope):` - Bug fix
- `refactor(scope):` - Code restructuring
- `style(scope):` - Formatting changes
- `chore(scope):` - Maintenance tasks

Examples from recent history:

```text
feat(statusline): add data extraction helpers to Clojure impl
fix(settings): update enabledPlugins section for consistency
refactor(statusline): remove deprecated status line shell script
```

## Landing the Plane (Session Completion)

**When ending a work session**, you MUST complete ALL steps below. Work is NOT complete until `git push` succeeds.

**MANDATORY WORKFLOW:**

1. **File issues for remaining work** - Create issues for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **PUSH TO REMOTE** - This is MANDATORY:

   ```bash
   git pull --rebase
   git push
   git status  # MUST show "up to date with origin"
   ```

5. **Clean up** - Clear stashes, prune remote branches
6. **Verify** - All changes committed AND pushed
7. **Hand off** - Provide context for next session

**CRITICAL RULES:**

- Work is NOT complete until `git push` succeeds
- NEVER stop before pushing - that leaves work stranded locally
- NEVER say "ready to push when you are" - YOU must push
- If push fails, resolve and retry until it succeeds
