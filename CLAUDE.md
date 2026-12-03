# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Shared dotfiles for macOS (work) and CachyOS/Hyprland (personal), managed with **tuckr** for symlinking. macOS packages use **Homebrew**; Linux packages use pacman. No build step. No tests.

## Bootstrap a new machine

```bash
./setup.sh
```

`setup.sh` detects the OS. On macOS it installs Homebrew → runs `brew bundle --file=Brewfile` → applies macOS defaults → enables Touch ID for sudo → fetches SSH public keys from `sshid.io/khoinguyen` into `~/.ssh/authorized_keys` → enables Remote Login (sshd) → runs `tuckr add` for all groups except the Linux-only `hypr` group. On Linux it execs `setup-linux.sh`, which installs `packages-linux.txt` via paru/yay/pacman, installs `tuckr` via cargo, links `hypr` + `yazi`, installs `/etc/pam.d/hyprlock`, and runs `setup-android.sh` (skip with `SKIP_ANDROID=1`). The script is idempotent — safe to re-run.

**Remote access**: Mac and phone share a Tailscale network; SSH in with `ssh khoinguyen@khoi-mbp` (MagicDNS hostname). App Store apps are managed declaratively via `mas` entries in the Brewfile.

## Dotfile management (tuckr)

Tuckr maps `Configs/<Name>/` → `~/`. Each `Configs/<Name>/` subtree mirrors the home directory structure. For example:

- `Configs/zsh/.zshrc` → `~/.zshrc`
- `Configs/nvim/.config/nvim/` → `~/.config/nvim/`
- `Configs/tmux/.config/tmux/tmux.conf` → `~/.config/tmux/tmux.conf`

Note: this tuckr does **not** strip a `dot-` prefix — name files exactly as they should appear in `~` (e.g. `.zshrc`, `tmux.conf`).

To re-link after changes:
```bash
# Linux — include Hyprland
tuckr add hypr yazi --force

# macOS — every group except the Linux-only hypr group
./setup.sh
# or:
tuckr add $(ls -1 Configs | grep -v '^hypr$') --force
```

## Key config locations

| Config | Path in repo |
|--------|-------------|
| zsh rc | `Configs/zsh/.zshrc` |
| zsh aliases | `Configs/zsh/.zalias` |
| zsh plugins | `Configs/zsh/.zsh_plugins.txt` (antidote) |
| zsh extras | `Configs/zsh/.zshrc.d/*.sh` (auto-sourced) |
| neovim | `Configs/nvim/.config/nvim/` (LazyVim) |
| tmux | `Configs/tmux/.config/tmux/tmux.conf` |
| tmux sessions | `Configs/tmux/.config/tmux-layouts/*.session.sh` |
| Hyprland (Linux only) | `Configs/hypr/.config/hypr/` + `Configs/hypr/.local/bin/` |
| yazi | `Configs/yazi/.config/yazi/` |
| Android SDK bootstrap | `setup-android.sh` |
| Android env | `Configs/zsh/.zshrc.d/android.sh` |
| starship | `Configs/starship/.config/starship.toml` |
| mise | `Configs/mise/.config/mise/config.toml` |
| herdr-app | `Configs/herdr-app/.config/herdr-app/` (`settings.json`, `themes/gruvbox-*.json` only; the app rewrites its other files on start). Where to customise: `docs/herdr.md` |
| packages (macOS) | `Brewfile` |
| packages (Linux) | `packages-linux.txt` |
| non-brew fonts | `fonts.txt` |

## Architecture notes

**Shell**: zsh with antidote for plugin management. Plugins declared in `.zsh_plugins.txt`; antidote compiles to `.zsh_plugins.zsh` (static bundle, regenerated when txt is newer). Extra configs in `.zshrc.d/` are sourced automatically — add new tool configs there. Key plugins: zsh-vi-mode, zsh-autosuggestions, zsh-syntax-highlighting, fzf history search, atuin (shell history).

**Neovim**: LazyVim distro. Entry point is `init.lua` → `config/lazy.lua`. Custom plugins in `lua/plugins/`. Plugin list locked in `lazy-lock.json`. Colorscheme is gruvbox-material. neo-tree is disabled (uses yazi instead). pyright is configured to look for `.venv` in project root.

**Tmux**: TPM-managed. Catppuccin theme. vim-tmux-navigator for pane navigation (shared with neovim). Session layouts in `tmux-layouts/` are shell scripts to recreate named tmux sessions.

**Runtime versions**: mise manages `gh` and `node` globally (`Configs/mise/.config/mise/config.toml`).

**Hyprland (Linux only)**: Lua config in `Configs/hypr/.config/hypr/`, lock/idle scripts in `Configs/hypr/.local/bin/`, and a faillock-free PAM stack in `system/pam/hyprlock`. The `hypr` tuckr group is deliberately excluded on macOS; `setup-linux.sh` installs `packages-linux.txt` (paru/yay/pacman), installs `tuckr` via cargo, and links `hypr` + `yazi`. yazi is cross-platform and uses the `smart-enter` plugin.

**Android/mobile security**: `setup-android.sh` downloads the command-line tools, installs API 35/33 x86_64 google_apis images, and creates `pixel6_api35` + `pixel6_api33_mitm` AVDs. `Configs/zsh/.zshrc.d/android.sh` exports the SDK paths on macOS/Linux. Mobile-security packages (`apktool`, `jadx`, `mitmproxy`, `burpsuite`, `frida`, `objection`) are in `packages-linux.txt`; Kubernetes/cloud tooling is intentionally omitted until needed.

**`scripts/`**: Standalone Python project (uv-managed, requires Python ≥ 3.11) for macOS Photos utilities. Has its own `.venv` and `pyproject.toml`. Run with `uv run` inside the `scripts/` directory.

**`run.sh`**: Legacy stow-based script — superseded by `tuckr` in `setup.sh`. Do not use.

## Adding new tool configs

1. Create `Configs/<ToolName>/` mirroring the home directory layout.
2. Run `tuckr add <ToolName> --force` to symlink (use `hypr yazi` on Linux; macOS setup excludes `hypr`).
3. For shell environment setup, add a file to `Configs/zsh/.zshrc.d/<tool>.sh` — it will be sourced automatically.
4. Add any new packages to `Brewfile`.
