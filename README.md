# There's no place like ~

Sets up a machine for coding agents. [VISION.md](VISION.md) states what the repo
is for and what belongs in it.

## Setup

### Bootstrap a fresh Mac

```bash
curl -fsSL https://dotfiles.bostonaholic.dev | bash
```

This clones the repo into `~/dotfiles` and runs `install.sh`. Pass options
after `bash -s --`:

```bash
curl -fsSL https://dotfiles.bostonaholic.dev | bash -s -- --minimal
```

| Option | Effect |
| ------ | ------ |
| `--minimal` | Only clone and create symlinks |
| `--no-apps` | Skip Homebrew packages |
| `--no-plugins` | Skip Claude Code plugins |
| `--dir PATH` | Clone into `PATH` instead of `~/dotfiles` |
| `-n`, `--dry-run` | Clone, then preview `install.sh` |
| `-y`, `--yes` | Answer yes to all `install.sh` prompts |

### Set up a Linux agent machine

The same command works on Linux, for a cloud session or a container. There it
installs the agent configuration only (symlinks and Claude Code plugins) and
needs no sudo, no Homebrew and no input:

```bash
curl -fsSL https://dotfiles.bostonaholic.dev | bash
```

It needs `git` and `curl`. Commit signing is not set up: the signing key stays
on the Mac.

The script is [`bootstrap.sh`](bootstrap.sh). [`site/build`](site/build) joins
it with the landing page in [`site/index.html`](site/index.html) into one file
that browsers render as a page and `bash` runs as the script.
[`.github/workflows/pages.yml`](.github/workflows/pages.yml) publishes it to
GitHub Pages on every push to `main`. Preview locally with `site/build` and
open `_site/index.html`.

### Clone the repository

```bash
git clone git@github.com:bostonaholic/dotfiles.git ~/dotfiles
```

### Copy sample environment files

```bash
cp $PWD/env/env.sample $HOME/.env
```

### Configure a work computer

Configure git to use a work email and signing key

```bash
vi ~/.config/git/config.work
```

```plaintext
[user]
    name = Matthew Boston
    email = matthew.boston@example.com
    signingkey = <>
```

Fill in the `TODO` sections in each of the above environment files.

### Install with install.sh

```bash
# Full installation (interactive)
./install.sh

# Preview changes without making them
./install.sh --dry-run

# Install without prompts
./install.sh -y

# Install specific components only
./install.sh --only symlinks        # Only create symlinks
./install.sh --only homebrew        # Only install Homebrew packages
./install.sh --only npm             # Only install npm packages
./install.sh --only symlinks,homebrew  # Multiple components

# Other options
./install.sh -v                     # Verbose output
./install.sh -f                     # Force overwrite files
./install.sh --no-backup            # Skip backing up existing files
./install.sh --help                 # Show all options
```

The installation is now managed by a single `install.sh` script with a declarative `dotfiles.yaml` configuration file.

### Configuration with dotfiles.yaml

The `dotfiles.yaml` file controls what gets installed and where. It has three main sections:

#### Directories

Lists directories that will be created in your home folder:

```yaml
directories:
  - ~/.config/git
  - ~/.gnupg
```

#### Symlinks

Maps source files (in the dotfiles repo) to their destination (in your home directory):

```yaml
symlinks:
  zsh/zshrc: ~/.zshrc              # Links zsh/zshrc to ~/.zshrc
  git/config: ~/.config/git/config # Links git/config to ~/.config/git/config
  agents/AGENTS.md:                # Links one source to several targets
    - ~/.claude/CLAUDE.md
    - ~/.codex/AGENTS.md
```

#### Adding New Dotfiles

To add a new dotfile to the installation:

1. Add your file to the appropriate directory in the repo
2. Edit `dotfiles.yaml` and add an entry to the `symlinks` section
3. Run `./install.sh --only symlinks` to create just the new symlink

## Post-install

### Full Disk Access (macOS privacy prompts)

macOS shows "*App* would like to access data from other apps" (or "... access
files on a network volume") whenever a coding agent launched from that app runs
`find`, `mdfind`, `claude`, `agy`, and so on. macOS attributes a child
process's file access to the app that launched it (a terminal, an
IDE). Clicking Allow covers only that one process, there is no System Settings
toggle for it, and the next spawned command asks again.

Full Disk Access (FDA) is the durable fix. It is keyed to the app's bundle id
and code signature, so it survives updates, and it covers every process the
app spawns. Apple offers no way to grant it from a script (`tccutil` can only
reset, privacy profiles require MDM, and the TCC database is SIP-protected),
so it is a one-time manual toggle per app.

`dotfiles.yaml` lists the apps that must have FDA under `macos.full_disk_access`.
`scripts/install_macos_permissions` runs at the end of `./install.sh` (or
directly), prints `granted`, `missing`, or `unverifiable` per app, opens
System Settings on the Full Disk Access pane, and prints the steps:

1. Click **+** and add each listed app (or drag it in from Finder).
2. Make sure each app's toggle is **on**.
3. Fully quit (Cmd+Q) and relaunch the app. FDA applies only to newly launched
   processes, including the agents it spawns.
4. Re-run `scripts/install_macos_permissions`.

Status can only be verified from a terminal that already has FDA itself.
Otherwise every app reports `unverifiable` and the pane still opens.

To allowlist another app, append its `.app` path to `macos.full_disk_access`
and re-run the script. To find which app is prompting, query the unified log:

```bash
/usr/bin/log show --last 1d --style compact \
  --predicate 'process == "tccd" AND eventMessage CONTAINS "AUTHREQ_PROMPTING"'
```

`Sub:{...}` / `responsible_path=` is the app to allowlist; `binary_path=` is
the child command that tripped the check.

### Spotlight exclusions (macOS indexing)

`macos.spotlight_exclusions` in `dotfiles.yaml` lists project and agent folders
to keep out of Spotlight searches. The optional post-install check
`scripts/install_spotlight_exclusions` skips absent folders and reports
`excluded` or `missing`. An excluded parent covers its subfolders.

If the check cannot read the system settings without a password, it looks for
indexed files. A match reports `indexed`. No match reports `unverifiable`.
Only `missing` and `indexed` cause exit 1.

For folders that need review, the script opens System Settings > Spotlight.

1. Click **Search Privacy…**, then **+**.
2. Press **Cmd+Shift+.** to show hidden folders and add any missing folders.
3. Click **Done**, then run `sudo -v && scripts/install_spotlight_exclusions`
   to check the system list directly.

Use `DRY_RUN=1 scripts/install_spotlight_exclusions` to check without opening
System Settings.

## Tips

Errors with `/usr/local/bin/gpg` not in the `$PATH`

```plaintext
fatal: cannot run /usr/local/bin/gpg: No such file or directory
error: gpg failed to sign the data
fatal: failed to write commit object
```

It might be that Homebrew's version of `gpg` needs the symlink overwritten.

```bash
brew link --overwrite gnupg
```

Or

```plaintext
error: gpg failed to sign the data
fatal: failed to write commit object
```

Try:

```bash
gpgconf --kil gpg-agent
```

### vimrc

```plaintext
  File "/Users/<user>/.vim_runtime/update_plugins.py", line 13, in <module>
    import requests
ModuleNotFoundError: No module named 'requests'
```

Try:

```bash
pip3 install requests
```
