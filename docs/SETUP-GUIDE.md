# LinkRouter Setup Guide

## Building and installing LinkRouter

1. **System requirements:**
   - macOS 14 or later
   - Xcode or the Swift command line tools
   - The "Apple Development" signing certificate in your keychain (keeps macOS permissions across rebuilds)

2. **Build, install and start at login:**
   ```bash
   /Users/anthony/Projects/link-router/scripts/install.sh
   ```
   This builds `App/`, installs `/Applications/LinkRouter.app`, and starts it with `~/Library/LaunchAgents/com.anthony.link-router.plist`.

3. **Refresh the Chrome profile list** (after adding or renaming a Chrome profile):
   ```bash
   /Users/anthony/Projects/link-router/scripts/refresh-profiles.sh
   ```

4. **Make it your default browser:** menu bar icon (branching arrow) > "Make LinkRouter your default browser…", then confirm in the macOS prompt.

5. **Test link handling:**
   ```bash
   open "https://example.com/page?utm_source=test_campaign&gclid=xyz123"
   ```
   The link opens in your default Chrome profile with the tracking tags removed. Each link is logged in `~/Library/Logs/link-router.log`.
