# Verification

Run automated checks from the repository root with Swift 6 and Swift Testing, available in Xcode 16 or compatible Command Line Tools. Use a working macOS desktop session for manual checks.

```sh
./scripts/test.sh
./scripts/build-app.sh
./scripts/verify-app.sh dist/AppHotkeys.app
```

A successful Universal build verifies that the bundle has both slices at the intended deployment target. The [CI workflow](../.github/workflows/ci.yml) runs Swift tests natively on Intel and Apple silicon, both on macOS 15. The SDK's deployment target and hosted macOS 15 results are separate from interactive testing on older systems.

## Hardware and OS coverage

| Environment | Evidence to record |
| --- | --- |
| GitHub macOS 15 / Apple silicon and Intel | Link the successful CI run showing both native test jobs and the Universal bundle check. |
| Current macOS / Apple silicon | Record actual shortcut activation, Dock reorder, menu-bar behavior, and permissions in a logged-in desktop session. |
| macOS 11 Big Sur / Intel | Run the complete interactive smoke test below natively. Record machine model, macOS build, commit, and case results. |
| macOS 11 Big Sur or 12 Monterey / Apple silicon | Run the same smoke test, including login registration and opt-out. |
| macOS 15.0 or 15.1 | Try all ten Option shortcuts and inspect any `-9868` registration failures shown in the window. Recheck on macOS 15.2 or later. |

When reporting results, include the AppHotkeys version or commit, `sw_vers` output, `uname -m` output, keyboard layout, and case names. Mark cases you could not run as unverified.

## Interactive smoke test

Use a standard local account and a fresh AppHotkeys configuration for first-run cases. A separate macOS account helps isolate these tests from your everyday shortcuts. For login cases, open the installed bundle normally. For other checks, use the [isolated preview launch](../CONTRIBUTING.md#get-a-local-build) to keep your usual shortcut settings separate.

| Case | Expected behavior |
| --- | --- |
| First launch and global activation | Pin ten apps and launch AppHotkeys with fresh settings. Check that the control panel lists all ten targets. From another app, press ⌥1 through ⌥9 and ⌥0 and check each corresponding app opens or comes forward without an Accessibility request. Verify ⌥0 opens the tenth pinned app. |
| Live Dock order | With the control window visible, move apps between the ninth and tenth positions. Check that the labels update without reopening the window and that ⌥9 and ⌥0 follow the new order. Repeat after pinning and unpinning an app. Verify Finder, folders, files and recent apps are excluded and that an empty slot launches nothing. |
| Conflicts and alternate characters | Register ⌥0 in another shortcut utility before starting AppHotkeys. Check that slot ten identifies the registration issue and that the other slots remain available. Release the combination in the other app and reopen AppHotkeys. Uninstall all shortcuts and confirm that the normal Option characters return in a text field. |
| Menu-bar window lifecycle | Close the control window and check that the menu-bar icon stays visible and the shortcuts still work. Open **Control Panel…** from the menu-bar icon, minimize the window, and check the same behavior. Check the Dock for any AppHotkeys icon or minimized-window thumbnail. Reopen the control panel and confirm the window position and shortcut state. |
| Quit | Choose **Quit AppHotkeys** from the menu bar. Check that the menu-bar icon disappears and the app releases all ten combinations for the rest of the session. |
| Install and uninstall shortcuts | Click **Uninstall Shortcuts** in the upper-right corner of the control window, then confirm all ten combinations are released across apps. Quit and reopen AppHotkeys, then sign out and back in, and check that the combinations stay released. Click **Install Shortcuts** in the same spot and confirm all ten register again. |
| Accessibility request and fallback | Start with Accessibility access absent. With a target in front, use its shortcut and verify the first minimize attempt requests access through macOS. Withhold access and check that the repeat press hides the app and the next press brings it forward. Repeat the check with a different target and confirm the app limits automatic requests to one per launch. |
| Accessibility approval | In **Permissions**, check that Accessibility shows **Needed** with **Allow Accessibility…**. Use that action to reach macOS approval and grant access. Return to the control panel and look for **OK**. For a frontmost target with two ordinary windows, verify that its shortcut minimizes the windows and the next press restores them. Exercise the behavior on multiple Dock slots. |
| Login item | With a fresh configuration, install AppHotkeys in Applications and open it once. Verify the login-item entry, use **Open Login Items…** if macOS needs approval, and look for **OK** in **Permissions** when active. At the next login, check the menu-bar icon and shortcuts with the control window closed. Disable or remove the entry in macOS Login Items, open the app manually, and check that later logins honor the choice. Try **Enable Login Startup…** to reenable it explicitly. On macOS 11–12, test the manual System Preferences fallback if automatic registration is unavailable. |
| Keyboard and VoiceOver | Reach the control panel and all actions using a keyboard. Check tab sequence, visible focus, and scrolling to the tenth slot. With VoiceOver, confirm shortcuts, targets, status, permissions, and actionable controls are announced. Check dark appearance and increased contrast. |

Before publishing a release binary, download the exact ZIP through a browser and check its SHA-256 checksum, signature, and first-open experience on clean Intel and Apple silicon Macs. For a Developer ID release, verify the notarization ticket as well. See the [release runbook](releasing.md).
