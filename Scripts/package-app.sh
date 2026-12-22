#!/bin/bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root_dir="$(cd "$script_dir/.." && pwd)"

app_name="Synco"
bundle_id="com.shkomaghdid.synco.macos"
bundle_dir="$root_dir/dist/$app_name.app"
contents_dir="$bundle_dir/Contents"
info_plist="$root_dir/Resources/Info.plist"
entitlements="$root_dir/Resources/$app_name.entitlements"
icon_file="$root_dir/Resources/$app_name.icns"

sibling_protocol="$root_dir/../synco-android/PROTOCOL.md"
if [ -f "$sibling_protocol" ] && ! cmp -s "$root_dir/PROTOCOL.md" "$sibling_protocol"; then
    echo "PROTOCOL.md differs between synco-macos and synco-android; align them first" >&2
    exit 1
fi

minimum_version="$(plutil -extract LSMinimumSystemVersion raw "$info_plist")"
sdk_version="$(xcrun --sdk macosx --show-sdk-version)"

swift build -c release --package-path "$root_dir" --product "$app_name" \
    -Xlinker -platform_version -Xlinker macos -Xlinker "$minimum_version" -Xlinker "$sdk_version"
bin_dir="$(swift build -c release --package-path "$root_dir" --show-bin-path)"

rm -rf "$bundle_dir"
mkdir -p "$contents_dir/MacOS" "$contents_dir/Resources"

install -m 755 "$bin_dir/$app_name" "$contents_dir/MacOS/$app_name"
install -m 644 "$info_plist" "$contents_dir/Info.plist"
printf 'APPL????' > "$contents_dir/PkgInfo"

if [ -f "$icon_file" ]; then
    install -m 644 "$icon_file" "$contents_dir/Resources/$app_name.icns"
fi

for asset in "$root_dir"/Resources/MenuBarIcon.png; do
    [ -f "$asset" ] && install -m 644 "$asset" "$contents_dir/Resources/$(basename "$asset")"
done

codesign --force --sign - --identifier "$bundle_id" --options runtime \
    --entitlements "$entitlements" "$bundle_dir"
codesign --verify --strict "$bundle_dir"

echo "packaged $bundle_dir"
