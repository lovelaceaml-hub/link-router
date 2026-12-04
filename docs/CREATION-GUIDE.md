# LinkRouter Creation & Architecture Guide

LinkRouter was created as a native, lightweight alternative to Velja. It is a small AppKit app
with no Xcode project and no outside packages: `scripts/install.sh` builds the four files in
`App/` with `swiftc`.

## Architecture

- **`App/Main.swift`**: the app itself. Receives links as the default browser, decides between
  the default target and the picker (Option or Fn held), runs the menu bar menu, and answers the
  right-click "Open in Chrome: …" Services.
- **`App/Routing.swift`**: settings (`Config`, `Rule`, `Target`, `ChromeProfile`), host rules
  (`Router.target`), tracking cleanup (`Router.clean`), and reading and saving
  `~/Library/Application Support/LinkRouter/config.json` (`ConfigStore`).
- **`App/Browsers.swift`**: lists Chrome profiles and installed browsers for the picker and menu,
  opens a link in a browser or Chrome profile (`--profile-directory`), and keeps LinkRouter's
  own copy of Chrome's profile list and photos (`ChromeProfiles`).
- **`App/PickerPanel.swift`**: the floating picker shown at the mouse (number keys, Escape,
  Copy Link).
- **`scripts/install.sh`**: builds, signs, installs to `/Applications`, adds the Services and the
  login agent.
- **`scripts/refresh-profiles.sh`**: copies Chrome's profile list and photos, then reruns
  `install.sh`.

The earlier design (`Models.swift`, `RuleEngine.swift`, SwiftUI picker and settings window) was
removed; see `docs/SPEC-LINK-ROUTER.md` for that original plan.

## Testing

There is no automated test suite yet. Checks today are: the `swiftc` build in
`scripts/install.sh`, and the link test in `docs/SETUP-GUIDE.md` step 5.
