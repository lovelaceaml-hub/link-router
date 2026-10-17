# LinkRouter (`link-router`)

Your own link router, replacing Velja. As your default browser it receives every link you click in any app and:

- opens it in your default Chrome profile (**lovelace.aml@gmail.com**, `Profile 5`);
- shows a picker at your mouse when you **hold Option or Fn while clicking**: every Chrome profile (with its account photo) plus every other installed browser, number keys 1 to 9, and Copy Link;
- follows rules: Teams links (`teams.microsoft.com`, `teams.live.com`) open in the OptimuMedicine profile (`Profile 4`), carried over from Velja;
- adds **right-click choices**: right-click a link (or selected link text) in Mail, Notes, Messages, TextEdit and other Mac apps and pick **Open in Chrome: <profile>** (one per Chrome profile) or **Open in LinkRouter…** for the picker. They are under Services when an app has many;
- removes tracking tags (`utm_*`, `gclid`, `fbclid`, `msclkid` and similar) before opening.

Menu bar icon (branching arrow): change which profile links open in, **Open Copied Link In…** (for links you copied with right-click > Copy Link), tracking cleanup on/off, Edit Rules…, and a one-time "Make LinkRouter your default browser…".

## Quick links

- Install or rebuild: `/Users/anthony/Projects/link-router/scripts/install.sh`
- App: `/Applications/LinkRouter.app`, kept running by `~/Library/LaunchAgents/com.anthony.link-router.plist`
- Settings and rules: `~/Library/Application Support/LinkRouter/config.json` (menu bar > Edit Rules…)
- Log: `~/Library/Logs/link-router.log`
- Chrome profiles: macOS blocks LinkRouter from reading Chrome's files, so it keeps its own copy of the profile list (in `config.json`) and photos (`profile-pictures/`). After adding a Chrome profile, run `/Users/anthony/Projects/link-router/scripts/refresh-profiles.sh` from Terminal (or ask Claude) to refresh it.
- Source: `App/`. GitHub: https://github.com/lovelaceaml-hub/link-router (private)
- [User manual](docs/USER-MANUAL.md) · [Original spec](docs/SPEC-LINK-ROUTER.md)

## Notes

- Not built yet from the spec: native-app deep links (Zoom, Figma, Notion), Brave profiles, sender-app rules, a settings window, route history.
- Right-click choices are macOS Services, built by `scripts/install.sh` from the profile list in `config.json` (`refresh-profiles.sh` reruns it). They show only in apps that offer Services on links or selected text; Chrome does not, but its own right-click > "Open link as" lists profiles. Outlook and Teams may not show them either: select the link text and use the app menu > Services, or Option-click instead.
