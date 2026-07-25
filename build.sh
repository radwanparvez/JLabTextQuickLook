#!/bin/zsh
set -euo pipefail

source_dir=${0:A:h}
build_dir="$source_dir/build"
app="$build_dir/JLabTextQuickLook.app"
deployment_target=${MACOSX_DEPLOYMENT_TARGET:-13.0}
sign_identity=${SIGN_IDENTITY:--}

rm -rf "$build_dir"
mkdir -p "$app/Contents/MacOS"

clang \
    -fobjc-arc \
    -arch arm64 \
    -arch x86_64 \
    -mmacosx-version-min="$deployment_target" \
    -framework Cocoa \
    -o "$app/Contents/MacOS/JLabTextQuickLook" \
    "$source_dir/HostApp.m"

cp "$source_dir/App-Info.plist" "$app/Contents/Info.plist"

plutil -lint "$app/Contents/Info.plist"
if [[ "$sign_identity" == "-" ]]; then
    codesign --force --sign - "$app"
else
    codesign \
        --force \
        --options runtime \
        --timestamp \
        --sign "$sign_identity" \
        "$app"
fi
codesign --verify --deep --strict --verbose=2 "$app"

print "$app"
