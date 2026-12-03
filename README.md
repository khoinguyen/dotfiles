# dotfiles

Shared dotfiles for macOS (work) and CachyOS/Hyprland (personal), managed with
[tuckr](https://github.com/RaphGL/Tuckr) for symlinking. macOS packages use
[Homebrew](https://brew.sh); Linux packages are managed with pacman.

## Bootstrap a new machine

```bash
git clone <this-repo> ~/.dotfiles
cd ~/.dotfiles
./setup.sh
```

`setup.sh` is idempotent and detects the OS:

- **macOS:** runs the steps below.
- **Linux:** execs `setup-linux.sh`, which installs the packages in
  [`packages-linux.txt`](packages-linux.txt), installs `tuckr` via cargo, links
  the Linux-only `hypr` group and the cross-platform `yazi` group, installs
  the faillock-free `/etc/pam.d/hyprlock` (sudo), and runs
  `setup-android.sh` unless `SKIP_ANDROID=1` is set.

On macOS it does, in order:

1. **Homebrew** — installs it if missing, then `brew bundle` from the `Brewfile`
2. **macOS defaults** — key repeat, scrollbar paging
3. **Touch ID for sudo** — adds `pam_tid.so` to `/etc/pam.d/sudo_local`
4. **SSH authorized_keys** — pulls public keys from `https://sshid.io/khoinguyen`
   (dedupes; skips with a warning if offline)
5. **Remote Login (sshd)** — enables it via `systemsetup -setremotelogin on`
6. **Dotfiles** — `tuckr add` for every group except the Linux-only `hypr` group
7. **LaunchAgents** — bootstraps user agents (e.g. `com.khoi.gemini-allow`)

## Dotfile management (tuckr)

Tuckr maps `Configs/<Name>/` → `~/`. Each subtree mirrors the home directory:

| Repo path | Linked to |
|-----------|-----------|
| `Configs/zsh/.zshrc` | `~/.zshrc` |
| `Configs/nvim/.config/nvim/` | `~/.config/nvim/` |
| `Configs/tmux/.config/tmux/tmux.conf` | `~/.config/tmux/tmux.conf` |
| `Configs/hypr/.config/hypr/` | `~/.config/hypr/` (Linux only) |
| `Configs/hypr/.local/bin/` | `~/.local/bin/` (Linux only) |
| `Configs/yazi/.config/yazi/` | `~/.config/yazi/` |

Re-link after changes:

```bash
# Linux — include Hyprland
tuckr add hypr yazi --force

# macOS — every group except the Linux-only hypr group
./setup.sh
# or:
tuckr add $(ls -1 Configs | grep -v '^hypr$') --force
```

## Android SDK

`setup-linux.sh` runs `setup-android.sh` unless `SKIP_ANDROID=1` is set. It
installs the command-line tools, API 35 platform/build tools, x86_64 google_apis
images for API 35/33, and creates two AVDs:

- `pixel6_api35` — normal build/testing
- `pixel6_api33_mitm` — rootable API 33 image for proxy interception and CA
  injection

`Configs/zsh/.zshrc.d/android.sh` exports `ANDROID_HOME`, `ANDROID_SDK_ROOT`,
`ANDROID_AVD_HOME` and adds `platform-tools`/`cmdline-tools`/`emulator` to
`PATH`.

Mobile-security packages are installed from `packages-linux.txt`: `apktool`,
`jadx`, `mitmproxy`, `burpsuite`, `frida`, `frida-tools`, `objection`, and
`frida-server-android-bin`.

## Packages

All macOS packages live in the [`Brewfile`](Brewfile), grouped into sections
(Taps, Shell & Terminal, Editors, CLI Utilities, Kubernetes & Cloud, Fonts,
Apps, Mac App Store). App Store apps are managed via `mas`.

Linux/CachyOS packages are tracked in
[`packages-linux.txt`](packages-linux.txt) and installed by `setup-linux.sh`
via `paru`/`yay` (repo + AUR) or `pacman`.

Sync packages (install missing, remove anything not in the Brewfile):

```bash
brew bundle --cleanup
```

## Remote access (Tailscale)

Both Mac and phone are on the same [Tailscale](https://tailscale.com) network,
so SSH works from anywhere using the MagicDNS hostname:

```bash
ssh khoinguyen@khoi-mbp
```

The Mac's Tailscale IP/hostname is stable per device. `setup.sh` enables sshd
and trusts your keys, so a freshly bootstrapped machine is reachable
immediately after setup.

## Gemini API key allowlist

`~/.local/bin/gemini-allow` updates the IP allowlist on the "Khoi Local Dev"
Gemini API key to the current public IP(s). The key is restricted to specific
source IPs that go stale on every network change.

A launchd agent (`com.khoi.gemini-allow`) watches `/private/var/run/resolv.conf`
and runs the script automatically on every network change. Logs go to
`~/Library/Logs/gemini-allow.log`. Going offline is handled gracefully — the
script exits early if no public IP is reachable.

Run manually any time:

```bash
gemini-allow
```

## Scripts

`scripts/` is a standalone [uv](https://docs.astral.sh/uv/)-managed Python
project (Python ≥ 3.11) for macOS Photos utilities. Run from inside that
directory with `uv run`. See its own files for usage.
