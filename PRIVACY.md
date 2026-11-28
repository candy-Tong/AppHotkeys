# Privacy

AppHotkeys runs locally on your Mac. It sends no telemetry or usage reports and has no account, hosted service, or automatic updater.

- The app reads pinned Dock entries to show the first four targets and resolve which app to open when a shortcut is used.
- macOS delivers events for the four registered combinations, ⌥1 through ⌥4.
- If you select the minimize action and grant Accessibility permission, the app uses it to inspect and change the target app's window minimized state. macOS manages this permission. See [Apple's Accessibility guide](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac).
- The pause and minimize options live in `~/Library/Application Support/AppHotkeys/settings.json`. The app records the first-launch state in its macOS app preferences. Your login-item and Accessibility choices live in macOS system settings.

To reset the pause and minimize options, quit AppHotkeys and remove `settings.json`. To remove the app's Accessibility permission, select its entry in your macOS Accessibility settings and remove it. Review public screenshots and issue reports for personal paths and app names before posting them to GitHub.
