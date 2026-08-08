# LinkRouter Setup Guide

## Building and Running LinkRouter

1. **System Requirements:**
   - macOS 13.0 or later
   - Xcode / Swift Command Line Tools (Swift 5.9+)

2. **Compilation:**
   Open Terminal and execute:
   ```bash
   cd ~/Projects/link-router
   swift build
   ```

3. **Running the App:**
   ```bash
   swift run LinkRouter
   ```

4. **Testing Link Handling:**
   Run in terminal:
   ```bash
   open "https://example.com/page?utm_source=test_campaign&gclid=xyz123"
   ```
   LinkRouter will clean the URL parameters and send it to your configured Primary Browser.
