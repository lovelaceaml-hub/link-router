#!/bin/bash
# Copies Chrome's profile list and photos into LinkRouter's folder. Run from Terminal or Claude
# (LinkRouter itself is not allowed to read Chrome's files).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$(mktemp -d)"
cat > "$BUILD/refresh.swift" <<'SWIFT'
import AppKit
@main enum Refresh { static func main() { print(ChromeProfiles.refresh().map { "\($0.name) (\($0.email))" }.joined(separator: "\n")) } }
SWIFT
swiftc -parse-as-library -target arm64-apple-macos14 "$ROOT/App/Routing.swift" "$ROOT/App/Browsers.swift" "$BUILD/refresh.swift" -o "$BUILD/refresh"
"$BUILD/refresh"
# Rebuild so the right-click "Open in Chrome: …" items match the new profile list.
"$ROOT/scripts/install.sh"
