# Privacy

AppHotkeys runs locally on your Mac. It sends no telemetry or usage reports and has no account, hosted service, or automatic updater.

- The app reads pinned Dock entries to show the first ten targets and resolve which app to open when a shortcut is used.
- macOS delivers events for the ten registered combinations, ⌥1 through ⌥9 and ⌥0.
- If you select the minimize action and grant Accessibility permission, the app uses it to inspect and change the target app's window minimized state. macOS manages this permission. See [Apple's Accessibility guide](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac).
- The shortcut installation, pause and minimize options live in `~/Library/Application Support/AppHotkeys/settings.json`. The app records the first-launch state in its macOS app preferences. Your login-item and Accessibility choices live in macOS system settings.

To reset settings to their defaults, quit AppHotkeys and remove `settings.json`. The next launch enables the ten shortcuts again. To remove the app's Accessibility permission, select its entry in your macOS Accessibility settings and remove it. Review public screenshots and issue reports for personal paths and app names before posting them to GitHub.
