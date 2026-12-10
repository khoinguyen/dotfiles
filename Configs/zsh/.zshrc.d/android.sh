# Android SDK environment (macOS + Linux)
if [[ $OSTYPE == darwin* ]]; then
  export ANDROID_HOME="$HOME/Library/Android/sdk"
else
  export ANDROID_HOME="$HOME/Android/Sdk"
fi

export ANDROID_SDK_ROOT="$ANDROID_HOME"
# Pin AVD home: newer avdmanager honours XDG_CONFIG_HOME (~/.config/.android/avd) but the
# emulator doesn't search there, so created AVDs fail with "Unknown AVD name".
export ANDROID_AVD_HOME="$HOME/.android/avd"

[[ -d "$ANDROID_HOME/platform-tools" ]] && export PATH="$ANDROID_HOME/platform-tools:$PATH"
[[ -d "$ANDROID_HOME/cmdline-tools/latest/bin" ]] && export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
[[ -d "$ANDROID_HOME/emulator" ]] && export PATH="$ANDROID_HOME/emulator:$PATH"
