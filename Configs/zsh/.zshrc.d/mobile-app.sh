[[ $OSTYPE == darwin* ]] || return  # macOS only

export PATH=${TOOLS_PATH}/flutter/bin:$PATH

# JDK 17 — required by Android Gradle Plugin 8.x (cask temurin@17)
if [[ -d /Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home ]]; then
  export JAVA_HOME=/Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home
  export PATH=$JAVA_HOME/bin:$PATH
fi

# Android SDK paths and ANDROID_AVD_HOME come from android.sh (shared with Linux).
# Brew's android-commandlinetools only supplies sdkmanager/avdmanager, which install
# components into $ANDROID_HOME via --sdk_root.
export PATH=/opt/homebrew/share/android-commandlinetools/cmdline-tools/latest/bin:$PATH
