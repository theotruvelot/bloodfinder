#!/bin/sh
# Builds build/Bloodfinder.app.
# macOS ties permissions such as access to Documents to the signature. Without a certificate every
# build counts as a new app, so macOS may ask again; set BLOODFINDER_SIGN to a signing identity to
# avoid that.
set -eu
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH"
app=build/Bloodfinder.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build bloodfinder.main -o "$app/Contents/MacOS/bloodfinder"
cp bloodfinder.conf bloodfinder.icns "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>fr.bloodfinder.app</string>
  <key>CFBundleName</key><string>Bloodfinder</string>
  <key>CFBundleExecutable</key><string>bloodfinder</string>
  <key>CFBundleIconFile</key><string>bloodfinder</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleDevelopmentRegion</key><string>fr</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign "${BLOODFINDER_SIGN:--}" "$app"
echo "built $app"
