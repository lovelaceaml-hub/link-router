#!/bin/bash
# Builds LinkRouter from App/, installs it to /Applications, and starts it at login.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="/Applications/LinkRouter.app"
BUILD="$(mktemp -d)"
swiftc -O -parse-as-library -target arm64-apple-macos14 "$ROOT"/App/*.swift -o "$BUILD/LinkRouter"
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS"
cp "$BUILD/LinkRouter" "$APP/Contents/MacOS/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>com.anthony.link-router</string>
  <key>CFBundleName</key><string>LinkRouter</string>
  <key>CFBundleExecutable</key><string>LinkRouter</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSUIElement</key><true/>
  <key>CFBundleURLTypes</key><array><dict>
    <key>CFBundleURLName</key><string>Web site URL</string>
    <key>CFBundleURLSchemes</key><array><string>http</string><string>https</string></array>
  </dict></array>
</dict></plist>
PLIST
# A stable signing identity keeps macOS permissions across rebuilds.
codesign --force --sign "Apple Development" "$APP"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"
AGENT="$HOME/Library/LaunchAgents/com.anthony.link-router.plist"
cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.anthony.link-router</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/LinkRouter</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/link-router.log</string>
</dict></plist>
PLIST
launchctl bootout "gui/$(id -u)" "$AGENT" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$AGENT"
echo "installed"
