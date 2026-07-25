#!/bin/zsh
set -euo pipefail

project_dir=${0:A:h:h}
app=${1:-"$project_dir/build/JLabTextQuickLook.app"}
output=${2:-"$project_dir/dist/JLabTextQuickLook.dmg"}
staging=$(mktemp -d "${TMPDIR:-/tmp}/JLabTextQuickLook-dmg.XXXXXX")

cleanup() {
    rm -rf "$staging"
}
trap cleanup EXIT

[[ -d "$app" ]] || {
    print -u2 "error: application not found: $app"
    exit 1
}

mkdir -p "${output:h}"
ditto "$app" "$staging/JLabTextQuickLook.app"
ln -s /Applications "$staging/Applications"

hdiutil create \
    -volname JLabTextQuickLook \
    -srcfolder "$staging" \
    -ov \
    -format UDZO \
    "$output"

print "$output"
