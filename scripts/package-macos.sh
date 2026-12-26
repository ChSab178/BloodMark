#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
test "$(uname -s)" = Darwin
scripts/offline.sh test
stage=$(mktemp -d "$PWD/build/mac.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
dir=$stage/Bloodmark.app/Contents
mkdir -p "$dir/MacOS" "$dir/Resources"
scripts/offline.sh release
cp "build/darwin-$(uname -m)/bloodmark" "$dir/MacOS/bloodmark"
cp -R assets licenses "$dir/Resources/"
mkdir -p build/bloodmark.iconset
for px in 16 32 128 256 512; do
    sips -z "$px" "$px" assets/bloodmark.png --out "build/bloodmark.iconset/icon_${px}x${px}.png" >/dev/null
    sips -z "$((px*2))" "$((px*2))" assets/bloodmark.png --out "build/bloodmark.iconset/icon_${px}x${px}@2x.png" >/dev/null
done
iconutil -c icns build/bloodmark.iconset -o "$dir/Resources/bloodmark.icns"
cat > "$dir/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Bloodmark</string>
<key>CFBundleIconFile</key><string>bloodmark.icns</string>
<key>CFBundleIdentifier</key><string>local.bloodmark.editor</string>
<key>CFBundleExecutable</key><string>bloodmark</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
plutil -lint "$dir/Info.plist"
codesign -s - --force "$stage/Bloodmark.app"
codesign --verify --strict --verbose "$stage/Bloodmark.app"
ditto -c -k --keepParent "$stage/Bloodmark.app" "build/Bloodmark-macOS-$(uname -m).zip"
ditto "$stage/Bloodmark.app" build/Bloodmark.app
hdiutil create -volname Bloodmark -srcfolder "$stage" -format UDZO -ov "build/Bloodmark-$(uname -m).dmg"
hdiutil verify "build/Bloodmark-$(uname -m).dmg"
if [ "${GITHUB_ACTIONS:-}" = true ]; then
    "$dir/MacOS/bloodmark" "$PWD/fixtures" "$PWD/fixtures/Essays/The quiet hours.md" &
    app=$!
    sleep 6
    if kill -0 "$app" 2>/dev/null; then
        echo "macOS app process still running after six seconds"
        kill "$app" || :
    else
        result=0
        wait "$app" || result=$?
        echo "macOS launch exited $result"
        exit 1
    fi
fi
