#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
test "$(uname -s)" = Darwin
scripts/offline.sh test
dir=build/Bloodmark.app/Contents
mkdir -p "$dir/MacOS" "$dir/Resources"
scripts/offline.sh release
cp "build/darwin-$(uname -m)/bloodmark" "$dir/MacOS/bloodmark"
cp -R assets licenses "$dir/MacOS/"
cat > "$dir/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Bloodmark</string>
<key>CFBundleIdentifier</key><string>local.bloodmark.editor</string>
<key>CFBundleExecutable</key><string>bloodmark</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign -s - --force build/Bloodmark.app
ditto -c -k --keepParent build/Bloodmark.app "build/Bloodmark-macOS-$(uname -m).zip"
hdiutil create -volname Bloodmark -srcfolder build/Bloodmark.app -format UDZO -ov "build/Bloodmark-$(uname -m).dmg"
