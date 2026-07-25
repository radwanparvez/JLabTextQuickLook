#!/bin/zsh
set -euo pipefail

project_dir=${0:A:h:h}
app="$project_dir/build/JLabTextQuickLook.app"
executable="$app/Contents/MacOS/JLabTextQuickLook"
plist="$app/Contents/Info.plist"
expected_extensions=(inp hist report dat gen geni)

fail() {
    print -u2 "error: $1"
    exit 1
}

"$project_dir/build.sh"

plutil -lint "$plist"
codesign --verify --deep --strict --verbose=2 "$app"

architectures=(${(s: :)$(lipo -archs "$executable")})
for architecture in arm64 x86_64; do
    (( ${architectures[(Ie)$architecture]} )) ||
        fail "missing $architecture architecture"
done

min_versions=("${(@f)$(otool -l "$executable" |
    awk '/minos/{print $2}')}")
[[ ${#min_versions} -eq 2 ]] ||
    fail "expected one deployment target for each architecture"
for version in "${min_versions[@]}"; do
    [[ "$version" == "13.0" ]] ||
        fail "expected macOS 13.0 deployment target, found $version"
done

source_bundle_version=$(/usr/libexec/PlistBuddy \
    -c 'Print :CFBundleShortVersionString' "$project_dir/App-Info.plist")
built_bundle_version=$(/usr/libexec/PlistBuddy \
    -c 'Print :CFBundleShortVersionString' "$plist")
[[ "$built_bundle_version" == "$source_bundle_version" ]] ||
    fail "source version $source_bundle_version does not match built version $built_bundle_version"

for extension in "${expected_extensions[@]}"; do
    fixture="$project_dir/fixtures/example.$extension"
    [[ -s "$fixture" ]] || fail "missing fixture $fixture"

    /usr/libexec/PlistBuddy \
        -c "Print :UTExportedTypeDeclarations" "$plist" |
        grep -q "org.jlab.text.$extension" ||
        fail "missing UTI declaration for .$extension"
done

if [[ "${RUN_LAUNCH_SERVICES_TESTS:-0}" == "1" ]]; then
    test_root=$(mktemp -d "${TMPDIR:-/tmp}/JLabTextQuickLook-tests.XXXXXX")
    test_app="$test_root/JLabTextQuickLook.app"
    thumbnail_dir="$test_root/thumbnails"
    lsregister=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

    cleanup() {
        "$lsregister" -u "$test_app" >/dev/null 2>&1 || true
        rm -rf "$test_root"
    }
    trap cleanup EXIT

    ditto "$app" "$test_app"
    "$lsregister" -f "$test_app"
    mkdir -p "$thumbnail_dir"

    for extension in "${expected_extensions[@]}"; do
        fixture="$project_dir/fixtures/example.$extension"
        resolved_type=$(mdimport -t -d2 "$fixture" 2>&1 |
            sed -n "s/^Imported .* of type '\\([^']*\\)'.*/\\1/p")
        [[ "$resolved_type" == "org.jlab.text.$extension" ]] ||
            fail ".$extension resolved as $resolved_type"

        qlmanage -t -s 900 -o "$thumbnail_dir" "$fixture" >/dev/null
        thumbnail="$thumbnail_dir/$(basename "$fixture").png"
        [[ -s "$thumbnail" ]] ||
            fail "Quick Look produced no thumbnail for .$extension"
    done
fi

print "All JLabTextQuickLook tests passed."
