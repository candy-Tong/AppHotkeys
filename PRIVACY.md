# Privacy

AppHotkeys runs locally on your Mac. It sends no telemetry or usage reports and has no account, hosted service, or automatic updater.

- The app reads pinned Dock entries to show the first ten targets and resolve which app to open when a shortcut is used.
- macOS delivers events for the ten registered combinations, ⌥1 through ⌥9 and ⌥0.
- With Accessibility permission, the app inspects and changes the target app's minimized window state. If access is missing, the app asks macOS for it when a shortcut first needs to minimize a window during a session. macOS manages this permission. [Apple's Accessibility guide](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac)
- The shortcut installation state lives in `~/Library/Application Support/AppHotkeys/settings.json`. The app also records first-launch state locally. You can manage login items and Accessibility access in macOS system settings.

To reenable shortcuts, click **Install Shortcuts** in the control window. To revoke Accessibility permission, select AppHotkeys in the macOS Accessibility pane and remove it. Review public screenshots and issue reports for personal paths and app names before posting them to GitHub.
