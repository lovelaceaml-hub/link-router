# LinkRouter User Manual

LinkRouter is your personal native macOS link traffic controller. It sits in your menu bar and intercepts links you click across your Mac, cleaning tracking data and routing each link to the right browser or app.

## Basic Setup & Daily Use

1. **Set as Default Browser:**
   - Click the LinkRouter icon in your Mac menu bar (looks like a branching signal: `arrow.triangle.branch`).
   - Choose **Open Settings...**
   - Click **Set as Default Browser**.

2. **Primary vs. Alternative Browser:**
   - **Primary Browser:** Where regular links will open.
   - **Alternative Browser:** Where work or special links go.
   - **HotKey Modifier:** Hold `Fn` or `Option` on your keyboard when clicking any link to send it straight to your Alternative Browser.

3. **Tracking Parameter Cleaning:**
   - LinkRouter automatically strips tracking codes (`utm_source`, `gclid`, `fbclid`, etc.) so your links are clean and private.

4. **Rules & Native Apps:**
   - Under the **Rules** tab in Settings, add domain rules (e.g. `company.com` -> Alternative Browser).
   - Links for Zoom (`zoom.us`) and Figma (`figma.com`) automatically launch their native Mac desktop apps.
