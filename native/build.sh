#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .build/tmp .build/home .build/modules-v2
export HOME="$PWD/.build/home" CFFIXED_USER_HOME="$PWD/.build/home" TMPDIR="$PWD/.build/tmp" CLANG_MODULE_CACHE_PATH="$PWD/.build/modules-v2"
app=".build/Pocket Pals.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
cp Info.plist "$app/"
cp Sounds/*.wav Sounds/CREDITS.txt "$app/Resources/"
swiftc -whole-module-optimization -Onone -swift-version 5 -module-cache-path "$CLANG_MODULE_CACHE_PATH" Sources/*.swift -o "$app/MacOS/PocketPals"
if [ "${1:-}" = test ]; then "$app/MacOS/PocketPals" --test; fi
ditto ".build/Pocket Pals.app" "Pocket Pals.app"
