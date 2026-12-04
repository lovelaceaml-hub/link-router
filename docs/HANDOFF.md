# Handoff: LinkRouter (`link-router`)

## Current status (2026-12-04)

- **State:** Live local Mac app (`/Applications/LinkRouter.app`) replacing Velja as default browser, kept running by `~/Library/LaunchAgents/com.anthony.link-router.plist`.
- **Behavior:** Opens links in default Chrome profile (`lovelace.aml@gmail.com`, `Profile 5`), routes Teams links to OptimuMedicine (`Profile 4`), strips tracking parameters, shows profile picker on Option/Fn-click, and installs macOS right-click Services per Chrome profile.
- **Maintenance:**
  - Rebuild/install: `scripts/install.sh`
  - Refresh Chrome profiles after adding one: `scripts/refresh-profiles.sh`
  - Config: `~/Library/Application Support/LinkRouter/config.json`
  - Log: `~/Library/Logs/link-router.log`
- **Docs:** [README.md](../README.md), [docs/USER-MANUAL.md](USER-MANUAL.md), [docs/SPEC-LINK-ROUTER.md](SPEC-LINK-ROUTER.md).

## Open items

- Optional future spec items not yet built: native-app deep links (Zoom, Figma, Notion), Brave profiles, sender-app rules, settings window, route history.
