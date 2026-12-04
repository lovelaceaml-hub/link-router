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
# Right-click menu items (macOS Services): one per Chrome profile in config.json, plus the picker.
/usr/bin/python3 - "$APP/Contents/Info.plist" "$HOME/Library/Application Support/LinkRouter/config.json" <<'PY'
import json, os, plistlib, sys
info_path, config_path = sys.argv[1], sys.argv[2]
def service(title, profile):
    return {"NSMenuItem": {"default": title}, "NSMessage": "openLink", "NSPortName": "LinkRouter",
            "NSUserData": profile, "NSRequiredContext": {},
            "NSSendTypes": ["public.url", "NSURLPboardType", "public.utf8-plain-text", "NSStringPboardType"]}
try:
    profiles = json.load(open(config_path)).get("chromeProfiles") or [] if os.path.exists(config_path) else []
    services = [service(f"Open in Chrome: {p['name']} ({p['email'].split('@')[0]})" if p.get("email")
                        else f"Open in Chrome: {p['name']}", p["dir"]) for p in profiles]
except (ValueError, AttributeError, KeyError, TypeError) as e:
    print(f"warning: config.json has a mistake ({e}); right-click profile items left out", file=sys.stderr)
    services = []
services.append(service("Open in LinkRouter…", ""))
info = plistlib.load(open(info_path, "rb"))
info["NSServices"] = services
plistlib.dump(info, open(info_path, "wb"))
PY
# A stable signing identity keeps macOS permissions across rebuilds.
codesign --force --sign "Apple Development" "$APP"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"
/System/Library/CoreServices/pbs -flush; /System/Library/CoreServices/pbs -update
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
