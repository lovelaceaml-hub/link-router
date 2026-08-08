# LinkRouter Creation & Architecture Guide

LinkRouter was created as a native, lightweight alternative to Velja.

## Architecture

- **`Models.swift`**: Defines data structures for `IncomingLink`, `Rule`, `URLMatcher`, `Destination`, and `RouteRecord`.
- **`TrackingCleaner.swift`**: Pure Swift URL query parameter cleaner supporting 200+ tracking query parameter keys.
- **`SourceDetector.swift`**: Inspects Apple Events (`keySenderPIDAttr`) to extract process and bundle identifiers of caller applications.
- **`RuleEngine.swift`**: Evaluates custom routing rules sequentially.
- **`BrowserLauncher.swift`**: Uses `NSWorkspace` APIs to discover browsers and launch specific application targets or profile flags (`--profile-directory`).
- **`RouterEngine.swift`**: Central coordinator that persists settings, manages history, cleans URLs, and dispatches targets.
- **`PickerView.swift`**: Interactive SwiftUI overlay for manual destination selection.
- **`SettingsView.swift`**: Tabbed SwiftUI configuration window.
