#!/bin/zsh
set -euo pipefail

project_dir=${0:A:h}
destination_dir="$HOME/Applications"
destination="$destination_dir/JLabTextQuickLook.app"
lsregister=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

fail() {
    print -u2 "error: $1"
    exit 1
}

[[ "$(uname -s)" == "Darwin" ]] ||
    fail "JLabTextQuickLook can only be installed on macOS"

macos_major=$(sw_vers -productVersion | cut -d. -f1)
(( macos_major >= 13 )) ||
    fail "macOS 13 Ventura or later is required"

xcode-select -p >/dev/null 2>&1 ||
    fail "Apple Command Line Tools are required. Run: xcode-select --install"

for tool in clang codesign lipo plutil; do
    command -v "$tool" >/dev/null 2>&1 ||
        fail "required build tool not found: $tool"
done
[[ -x "$lsregister" ]] || fail "Launch Services registration tool not found"

print "Building JLabTextQuickLook..."
"$project_dir/build.sh" >/dev/null

built_app="$project_dir/build/JLabTextQuickLook.app"
executable="$built_app/Contents/MacOS/JLabTextQuickLook"
[[ -x "$executable" ]] || fail "build did not produce the expected executable"
codesign --verify --deep --strict "$built_app"

architectures=" $(lipo -archs "$executable") "
[[ "$architectures" == *" arm64 "* && "$architectures" == *" x86_64 "* ]] ||
    fail "the application is not a universal arm64 + x86_64 build"

mkdir -p "$destination_dir"
staging="$destination_dir/.JLabTextQuickLook.app.installing.$$"

cleanup() {
    [[ -e "$staging" ]] && rm -rf "$staging"
}
trap cleanup EXIT

ditto "$built_app" "$staging"
codesign --verify --deep --strict "$staging"

if [[ -e "$destination" ]]; then
    "$lsregister" -u "$destination" >/dev/null 2>&1 || true
    rm -rf "$destination"
fi
mv "$staging" "$destination"
trap - EXIT

"$lsregister" -f "$destination"
qlmanage -r cache >/dev/null 2>&1 || true
killall Finder >/dev/null 2>&1 || true

print
print "Installed: $destination"
print "Select an .inp, .hist, .report, .dat, .gen, or .geni file in Finder"
print "and press Space to preview it."
print
print "To remove JLabTextQuickLook, run: $project_dir/uninstall.sh"
