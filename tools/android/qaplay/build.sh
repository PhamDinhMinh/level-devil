#!/bin/sh
# Builds qaplay.jar (dex) from QaPlay.java with the Android SDK already on this Mac.
# Output: tools/android/qaplay/build/qaplay.jar (git-ignored build artifact).
set -e
cd "$(dirname "$0")"
SDK="${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}"
JAR="$SDK/platforms/android-33/android.jar"
D8="$(ls -d "$SDK"/build-tools/*/ | sort -V | tail -1)d8"
rm -rf build && mkdir -p build/classes
javac -source 11 -target 11 -nowarn -cp "$JAR" -d build/classes QaPlay.java
"$D8" --min-api 26 --lib "$JAR" --output build/qaplay.jar $(find build/classes -name '*.class')
echo "built $(pwd)/build/qaplay.jar"
