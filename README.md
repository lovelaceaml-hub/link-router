# LinkRouter (`link-router`)

Native macOS link router and browser picker application (Velja alternative). Acts as the system's default HTTP/HTTPS protocol handler, applying routing rules, tracking parameter cleanup, source application detection, and interactive picker overlays before launching target browsers or native desktop apps.

## Quick Links

- **Spec Document:** [docs/SPEC-LINK-ROUTER.md](file:///Users/anthony/Projects/link-router/docs/SPEC-LINK-ROUTER.md)
- **User Manual:** [docs/USER-MANUAL.md](file:///Users/anthony/Projects/link-router/docs/USER-MANUAL.md)
- **Setup Guide:** [docs/SETUP-GUIDE.md](file:///Users/anthony/Projects/link-router/docs/SETUP-GUIDE.md)
- **Creation Guide:** [docs/CREATION-GUIDE.md](file:///Users/anthony/Projects/link-router/docs/CREATION-GUIDE.md)

## Key Features

1. **Default HTTP/HTTPS Handler:** Intercepts system links from any Mac app.
2. **Primary & Alternative Browsers:** Configure default browser and alternative browser. Hold `Fn` or `Option` while clicking a link to force opening in your Alternative Browser.
3. **URL Hygiene (Tracking Removal):** Automatically strips 200+ tracking query parameters (`utm_*`, `gclid`, `fbclid`, `msclkid`, `mc_eid`, `si`, `igshid`, etc.).
4. **Contextual Routing Rules:** Match URLs by domain, subdomain, regex, or sender application (Slack, Mail, Signal, etc.) to target specific browsers or Chromium profiles.
5. **Native App Deep-Linking:** Automatically open Zoom, Figma, Notion, and other web links in native desktop apps.
6. **Interactive Picker:** Option to present a fast keyboard-driven menu picker for manual browser selection.
7. **Route History & Logging:** Keeps a local bounded history of the last 100 routed links with diagnostic details.

## Build & Test

```bash
cd ~/Projects/link-router
swift build
swift test
```

## Running the Application

To run the native application locally:

```bash
swift run LinkRouter
```
