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
| Current macOS / Apple silicon | Record actual shortcut activation, Dock reorder, and permission behavior in a logged-in desktop session. |
| macOS 11 Big Sur / Intel | Run the complete interactive smoke test below natively. Record machine model, macOS build, commit, and case results. |
| macOS 11 Big Sur or 12 Monterey / Apple silicon | Run the same smoke test. Verify adding and removing the manual login item. |
| macOS 15.0 or 15.1 | Try all four Option shortcuts and inspect any `-9868` registration failures shown in the window. Pause the shortcuts and verify that the UI reflects the paused state. Recheck on macOS 15.2 or later. |

When reporting results, include the AppHotkeys version or commit, `sw_vers` output, `uname -m` output, keyboard layout, and case names. Mark cases you could not run as unverified.

## Interactive smoke test

Use a standard local account and a fresh AppHotkeys configuration for first-run cases. A separate macOS account helps isolate these tests from your everyday shortcuts.

| Case | Expected behavior |
| --- | --- |
| First launch and global activation | Pin four apps and launch AppHotkeys. Check that the control window lists all four targets. From another app, press ⌥1 through ⌥4 and check each app opens or comes forward before granting any permission. Verify ⌥5 stays available for normal input. |
| Live Dock order | With the control window visible, drag a pinned app across other apps. Check that the labels follow the visible order without reopening the window and that a shortcut acts on the current position. Repeat after pinning and unpinning an app. Verify Finder, folders, files and recent apps are excluded and that an empty slot launches nothing. |
| Conflicts and alternate characters | Register one of the four combinations in another shortcut utility before starting AppHotkeys. Check that the corresponding slot identifies the registration issue. Release the combination in the other app and resume AppHotkeys. Pause all shortcuts and confirm that the normal Option characters return in a text field. |
| Pause and quit | Pause from the menu bar and verify all four key combinations are released. Resume and check that all four work, then verify that quitting releases them again. |
| Accessibility denied | Decline or revoke the optional permission. With **Minimize on repeat** off, verify each shortcut still opens or switches to its target. Turn the option on and verify the repeat press hides the frontmost target until permission is granted. |
| Accessibility granted | Enable the optional minimize mode and grant permission. For a target with two ordinary windows, confirm one press minimizes active windows and the next restores them. Exercise the mode on multiple Dock slots, then turn it off and confirm that repeat presses only focus an already open target. |
| Login item | Install the app in a stable Applications folder. On macOS 13+, enable its login option and verify it starts on the next login. On macOS 11–12 do the same with a manual login item. Disable or remove the item and verify it stays closed after the next login. |
| Legacy login agent conflict | In a disposable account with the old agent installed, follow the README steps to disable it and release the registered shortcuts. Confirm that its original app bundle and configuration are still present and it can run after re-enabling it and logging in again. |
| Keyboard and VoiceOver | Reach Settings and all actions using a keyboard; check tab sequence and visible focus. With VoiceOver, confirm shortcuts, targets, status, permissions, and actionable controls are announced. Check dark appearance and increased contrast. |

Before distributing a Developer ID binary, also download the exact release ZIP through a browser on a fresh Intel and Apple silicon Mac. Confirm the signature, ticket, and first-open Gatekeeper experience using [the release runbook](releasing.md).
