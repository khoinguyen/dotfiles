#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────
#  setup-linux.sh — CachyOS/Linux bootstrap
#  Links the Linux-only Hyprland group and yazi.
# ─────────────────────────────────────────────

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { echo "  ▸ $*"; }
success() { echo "  ✔ $*"; }
warn() { echo "  ✖ $*"; }

if ! command -v tuckr >/dev/null 2>&1; then
  warn "tuckr not found"
  echo "  Install it first: cargo install tuckr"
  exit 1
fi

if [[ ! -e "$HOME/.dotfiles" ]]; then
  ln -s "$DOTFILES_DIR" "$HOME/.dotfiles"
  log "Linked ~/.dotfiles -> $DOTFILES_DIR"
fi

log "Linking Hyprland and yazi configs with tuckr..."
tuckr add hypr yazi --force --assume-yes --only-files
success "Hyprland/yazi configs linked"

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

echo
success "Linux setup complete"
