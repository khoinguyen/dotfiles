#!/usr/bin/env bash
set -euo pipefail

# Android SDK bootstrap for Linux.
# Installs the command-line tools, API 35 build platform, API 35/33 emulator
# images, and two AVDs (normal + MITM/rootable). The AVR images are google_apis
# (not playstore) so `adb root` works for CA injection.

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
CMDLINE_TOOLS_VERSION="13114758"
CMDLINE_TOOLS_URLS=(
  "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip"
  "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
)
CMDLINE_TOOLS_PINNED="16.0"
SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"

log() { echo "  ▸ $*"; }
success() { echo "  ✔ $*"; }
warn() { echo "  ✖ $*"; }

if [[ -z "${JAVA_HOME:-}" ]] && [[ -d /usr/lib/jvm/java-17-openjdk ]]; then
  export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
fi
if ! command -v java >/dev/null 2>&1 && [[ -z "${JAVA_HOME:-}" ]]; then
  warn "No Java runtime found; install jdk17-openjdk first"
  exit 1
fi

if [[ ! -x "$SDKMANAGER" ]]; then
  SDKMANAGER="$(command -v sdkmanager || true)"
fi

if [[ -z "${SDKMANAGER:-}" || ! -x "$SDKMANAGER" ]]; then
  if ! command -v curl >/dev/null 2>&1 || ! command -v unzip >/dev/null 2>&1; then
    warn "curl and unzip are required to install Android command-line tools"
    exit 1
  fi

  log "Downloading Android command-line tools..."
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  downloaded=0
  for url in "${CMDLINE_TOOLS_URLS[@]}"; do
    if curl -fL "$url" -o "$tmp/tools.zip"; then
      downloaded=1
      break
    fi
    warn "Download failed: $url"
  done
  if [[ "$downloaded" -ne 1 ]]; then
    warn "Could not download Android command-line tools"
    exit 1
  fi

  unzip -q "$tmp/tools.zip" -d "$tmp"
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  rm -rf "$ANDROID_HOME/cmdline-tools/latest"
  mv "$tmp/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
  SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
  success "Command-line tools installed"
fi

export ANDROID_HOME
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_AVD_HOME="$HOME/.android/avd"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
mkdir -p "$ANDROID_HOME" "$ANDROID_AVD_HOME"

sdk_log="$(mktemp)"
run_sdk() {
  local desc="$1"
  shift
  if "$@" >"$sdk_log" 2>&1; then
    success "$desc"
  else
    warn "$desc failed:"
    sed 's/^/      /' "$sdk_log" | tail -15
    return 1
  fi
}

log "Accepting SDK licenses..."
yes | "$SDKMANAGER" --sdk_root="$ANDROID_HOME" --licenses >/dev/null 2>&1 || true

PINNED_SDKMANAGER="$ANDROID_HOME/cmdline-tools/$CMDLINE_TOOLS_PINNED/bin/sdkmanager"
if [[ ! -x "$PINNED_SDKMANAGER" ]]; then
  log "Installing cmdline-tools;$CMDLINE_TOOLS_PINNED (AGP-compatible)..."
  run_sdk "cmdline-tools;$CMDLINE_TOOLS_PINNED installed" \
    "$SDKMANAGER" --sdk_root="$ANDROID_HOME" "cmdline-tools;$CMDLINE_TOOLS_PINNED" || true
fi

installer="$SDKMANAGER"
[[ -x "$PINNED_SDKMANAGER" ]] && installer="$PINNED_SDKMANAGER"

SDK_PACKAGES=(
  "platform-tools"
  "emulator"
  "platforms;android-35"
  "build-tools;35.0.0"
  "system-images;android-35;google_apis;x86_64"
  "system-images;android-33;google_apis;x86_64"
)

log "Installing Android SDK packages..."
run_sdk "SDK packages installed" \
  "$installer" --sdk_root="$ANDROID_HOME" "${SDK_PACKAGES[@]}" || true

AVDMANAGER="$(dirname "$installer")/avdmanager"
AVDS=(
  "pixel6_api35:system-images;android-35;google_apis;x86_64:pixel_6"
  "pixel6_api33_mitm:system-images;android-33;google_apis;x86_64:pixel_6"
)

for spec in "${AVDS[@]}"; do
  IFS=':' read -r avd_name avd_image avd_device <<<"$spec"
  if "$AVDMANAGER" list avd 2>/dev/null | grep -q "Name: ${avd_name}"; then
    success "AVD ${avd_name} already exists"
  else
    log "Creating AVD ${avd_name}..."
    if echo no | "$AVDMANAGER" --silent create avd \
      --name "$avd_name" --package "$avd_image" --device "$avd_device" \
      >"$sdk_log" 2>&1; then
      success "AVD ${avd_name} created"
    else
      warn "Could not create AVD ${avd_name}:"
      sed 's/^/      /' "$sdk_log" | tail -15
    fi
  fi
done

rm -f "$sdk_log"
echo
success "Android SDK ready at $ANDROID_HOME"
