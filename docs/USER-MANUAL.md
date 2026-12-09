# LinkRouter User Manual

## Everyday use

- **Click a link** anywhere (Mail, Outlook, Teams, Messages, Slack): it opens in Chrome as **lovelace.aml@gmail.com**.
- **Hold Option (⌥) or Fn while clicking a link**: a menu appears at your mouse. Pick a Chrome profile or another browser, or press its number (1 to 9). "Copy Link" copies it instead.
- **Right-click a link** (or select a link's text and right-click): choose **Open in Chrome: Anthony (lovelace.aml)**, **Skye**, **OptimuMedicine** or **Anthony (alovelace144)**, or **Open in LinkRouter…** for the full picker. If the app has many extras they sit under **Services**. Not in Chrome (use its own "Open link as").
- **Teams meeting links** open in your OptimuMedicine Chrome profile.
- **Tracking tags** like `utm_source` are removed from links automatically.

## The menu bar icon (branching arrow)

- **Links open in**: choose which profile or browser normal clicks use.
- **Open Copied Link In…**: right-click a link, choose Copy Link, then use this to pick where it opens.
- **Remove Tracking From Links**: turn the cleanup on or off.
- **Edit Rules…**: opens the settings file. If a change has a typo, LinkRouter uses its standard settings (the built-in default profile and Teams rules, but no Chrome profile list, so the picker offers plain Chrome instead of each profile) and will not overwrite your file, so menu changes are not saved until it is fixed; a copy is kept as `config.invalid.json`. Fix the typo and save. Each rule sends a website to a profile, for example `"host" : "teams.microsoft.com"` with `"profile" : "Profile 4"`. Profile folders: Default = alovelace144, Profile 3 = Skye, Profile 4 = OptimuMedicine, Profile 5 = lovelace.aml.
- **Make LinkRouter your default browser…**: shows only until LinkRouter is your default. macOS asks you to confirm.

## If something is off

- Links open in the wrong place: check the menu bar icon shows the branching arrow and that "Make LinkRouter your default browser…" is not listed.
- The right-click choices are missing: open System Settings > Keyboard > Keyboard Shortcuts > Services > Text, and turn on the "Open in Chrome" items. After adding a Chrome profile, run `scripts/refresh-profiles.sh`.
- The picker does not appear: some apps treat Option-click specially; try Fn instead.
- Velja was removed on 2026-09-27 (moved to the Trash, login item deleted). LinkRouter is the default browser.
