#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────
#  setup-linux.sh — CachyOS/Linux bootstrap
#  Installs packages, links the Linux-only Hyprland
#  group + yazi, and installs the lock PAM stack.
# ─────────────────────────────────────────────

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { echo "  ▸ $*"; }
success() { echo "  ✔ $*"; }
warn() { echo "  ✖ $*"; }
section() {
  echo
  echo "── $* ──────────────────────────────────────"
}

section "Linux packages"
mapfile -t PACKAGES < <(grep -vE '^[[:space:]]*(#|$)' "$DOTFILES_DIR/packages-linux.txt")

if ((${#PACKAGES[@]})); then
  if command -v paru >/dev/null 2>&1; then
    log "Installing packages with paru..."
    paru -S --needed --noconfirm "${PACKAGES[@]}"
  elif command -v yay >/dev/null 2>&1; then
    log "Installing packages with yay..."
    yay -S --needed --noconfirm "${PACKAGES[@]}"
  else
    warn "No AUR helper found; installing repo packages with pacman"
    warn "Install paru or yay for AUR packages such as grimblast-git"
    sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"
  fi
  success "Packages processed"
fi

section "tuckr"
export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v tuckr >/dev/null 2>&1; then
  if command -v cargo >/dev/null 2>&1; then
    log "Installing tuckr via cargo..."
    cargo install tuckr
  else
    warn "cargo not found; cannot install tuckr"
    exit 1
  fi
fi
success "tuckr available"

section "Dotfiles"
if [[ ! -e "$HOME/.dotfiles" ]]; then
  ln -s "$DOTFILES_DIR" "$HOME/.dotfiles"
  log "Linked ~/.dotfiles -> $DOTFILES_DIR"
fi

log "Linking Hyprland and yazi configs with tuckr..."
tuckr add hypr yazi --force --assume-yes --only-files
success "Hyprland/yazi configs linked"

section "hyprlock PAM"
if [[ -f "$DOTFILES_DIR/system/pam/hyprlock" ]]; then
  if [[ -f /etc/pam.d/hyprlock ]] && cmp -s "$DOTFILES_DIR/system/pam/hyprlock" /etc/pam.d/hyprlock; then
    success "/etc/pam.d/hyprlock already current"
  else
    log "Installing /etc/pam.d/hyprlock (sudo required)..."
    sudo install -m 644 "$DOTFILES_DIR/system/pam/hyprlock" /etc/pam.d/hyprlock
    success "/etc/pam.d/hyprlock installed"
  fi
else
  warn "system/pam/hyprlock missing; PAM not installed"
fi

section "Android SDK"
if [[ "${SKIP_ANDROID:-0}" == "1" ]]; then
  log "Skipping Android SDK (SKIP_ANDROID=1)"
elif [[ -x "$DOTFILES_DIR/setup-android.sh" ]]; then
  "$DOTFILES_DIR/setup-android.sh"
else
  warn "setup-android.sh missing; Android SDK not installed"
fi

echo
success "Linux setup complete"
