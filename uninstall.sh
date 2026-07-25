#!/bin/zsh
set -euo pipefail

destination="$HOME/Applications/JLabTextQuickLook.app"
expected_identifier=org.jlab.TextQuickLook
lsregister=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

fail() {
    print -u2 "error: $1"
    exit 1
}

if [[ ! -e "$destination" ]]; then
    print "JLabTextQuickLook is not installed at $destination"
    exit 0
fi

actual_identifier=$(/usr/libexec/PlistBuddy \
    -c 'Print :CFBundleIdentifier' "$destination/Contents/Info.plist" 2>/dev/null ||
    true)
[[ "$actual_identifier" == "$expected_identifier" ]] ||
    fail "refusing to remove an application with bundle identifier '$actual_identifier'"

[[ -x "$lsregister" ]] &&
    "$lsregister" -u "$destination" >/dev/null 2>&1 || true
rm -rf "$destination"
qlmanage -r cache >/dev/null 2>&1 || true
killall Finder >/dev/null 2>&1 || true

print "Removed $destination"
print "Your .inp, .hist, .report, .dat, .gen, and .geni files were not changed."
