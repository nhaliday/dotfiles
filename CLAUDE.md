# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Personal macOS dotfiles repo. Two provisioning mechanisms exist:
- **Ansible (current):** `cd ansible && ./playbook.yml` (the shebang runs `ansible-playbook --ask-become-pass`)
- **install.sh (legacy, out of date):** Bash script kept for reference but no longer maintained

## Key Commands

```bash
# Run the full Ansible playbook (must be in ansible/ dir)
cd ansible && ./playbook.yml

# Install Homebrew packages
brew bundle install --no-lock

# Lint Ansible
ansible-lint ansible/
yamllint ansible/

# Lint Neovim config
luacheck config/nvim/
```

## Repo Layout

Configs are deployed two ways:
- **`config/`** — items here are symlinked into `~/.config/` by the Ansible `nick_common` role's `config.yml` task using GNU stow for automatic tree folding. Exception: `config/karabiner` is excluded from stow (`--ignore=^karabiner`) and linked as a whole directory by its own task, because Karabiner-Elements needs a directory symlink, never a per-file one; don't move it back under stow.
- **`zsh/`, `vim/`, `hammerspoon/`** — historically deployed via GNU Stow (`stow --target=$HOME <dir>`), which symlinks dotfiles (`.zshrc`, `.vimrc`, `.hammerspoon/`) into `$HOME`

### Ansible structure

```
ansible/
  playbook.yml              # entrypoint — runs locally on localhost
  roles/nick_common/tasks/  # applied on every OS
    config.yml               # Fish dirs, stow config/ into ~/.config, Karabiner dir link
    prettier.yml             # ~/.prettierrc.json symlink
    bin.yml                  # stow bin/ into ~/bin
  roles/nick_mac/tasks/     # macOS only
    basic_settings.yml       # Fish shell setup (add to /etc/shells, chsh)
    linkding.yml             # linkding LaunchAgents
    editors.yml              # VS Code / Cursor settings symlinks
    keyboard_shortcuts.yml   # disable macOS Ctrl+Up/Down Mission Control hotkeys
  roles/nick_ubuntu/        # Debian/Ubuntu only
```

### Config files

| Path | Purpose |
|------|---------|
| `config/nvim/init.lua` | Neovim config (single-file) |
| `config/fish/config.fish` | Fish shell config |
| `config/starship.toml` | Starship prompt config |
| `config/luacheck/` | Luacheck settings |
| `config/karabiner/` | Karabiner-Elements config; `karabiner.json` is rewritten by the app, `automatic_backups/` is gitignored |
| `Brewfile` | Homebrew packages, casks, Mac App Store apps, VS Code extensions |

## Shell

The default shell is **Fish** (`/opt/homebrew/bin/fish`), set via Ansible. Zsh config exists but Fish is primary.

## Conventions

- Commit messages consist of a comma-separated list of components modified (often paths in the repo) and a message, separated by a colon. The component list might, for example, include some subset of `config/fish, config/nvim, git, claude, ansible`.
- A code comment may give a brief, punchy "why" (one line, ideally). Detailed rationale, alternatives considered, and findings go in the commit message body.
