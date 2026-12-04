# LinkRouter Technical Specification (`SPEC-LINK-ROUTER.md`)

This specification documents the locked design decisions for LinkRouter following the architecture review session.

> **Status (2026-11-03):** this is the original plan, not what is built. The app in `App/` opens
> links in Chrome (not Safari) by default, reads no Brave profiles, has no settings window or
> launch-at-login toggle (a login agent from `scripts/install.sh` starts it), and has no native-app
> deep links. Tracking cleanup covers `utm_*` plus about 25 keys, not 200+. See `README.md` for
> what works today and `docs/CREATION-GUIDE.md` for the current files.

## Locked Decisions Log

1. **Default Routing Behavior:** LinkRouter opens the designated Primary Browser (Safari) automatically for unmatched links. Holding `Fn` or `Option` while clicking forces opening in the Alternative Browser or interactive Picker UI.
2. **Browser Profile Discovery:** Auto-detects installed Google Chrome and Brave browser profiles from `~/Library/Application Support/Google/Chrome` and `~/Library/Application Support/BraveSoftware/Brave-Browser`, presenting profile names in dropdown menus for rule creation.
3. **Native Desktop App Deep-Linking:** Pre-configures built-in web-to-app rules for Zoom (`zoom.us`), Figma (`figma.com`), Notion (`notion.so`), Spotify (`open.spotify.com`), Linear (`linear.app`), and Teams (`teams.microsoft.com`). Includes a custom web-to-app scheme rewriter in Settings.
4. **Launch at Login:** Includes a native "Launch at Login" toggle in General Settings using macOS `ServiceManagement` (`SMAppService.mainApp`).
5. **URL Hygiene:** Strips 200+ tracking parameters (`utm_*`, `gclid`, `fbclid`, `msclkid`, `si`, `igshid`, etc.) via pure Swift `URLComponents` parsing.

## Architecture & Data Flow

```text
Incoming Link Click (AppKit / Apple Events)
           │
           ▼
   Capture Sender App
           │
           ▼
 Strip Tracking Parameters (200+ keys)
           │
           ▼
 Check Fn / Option Modifier Key
   ├── Present -> Alternative Browser / Picker UI
   └── Absent  -> Evaluate Rule Engine
                     ├── Match -> Specific Browser / Profile / Native App
                     └── No Match -> Primary Browser
```

## Phase 2 Implementation Tasks

1. **Profile Discovery Engine (`ProfileDetector.swift`):** Read `Local State` and profile folders (`Profile 1`, `Default`, etc.) from Chrome and Brave Application Support directories.
2. **Launch at Login Integration (`LaunchAtLogin.swift`):** Implement `SMAppService.mainApp` registration and unregistration.
3. **Expanded Native App Mappings:** Add handlers for Notion, Spotify, Linear, and Teams.
4. **Enhanced Rule UI:** Add profile dropdowns and custom app scheme rewriter in `SettingsView.swift`.
