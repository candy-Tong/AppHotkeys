# AppHotkeys

[简体中文](README.zh-CN.md)

Press **⌥1, ⌥2, ⌥3, or ⌥4** to open or switch to the first four pinned apps in your Mac's Dock. Rearrange those apps in the Dock and each key follows the new order automatically.

![AppHotkeys control window showing Option 1 through Option 4 and their current Dock apps](docs/assets/control-window.png)

## Get started

The first preview is available as source on [GitHub Releases](https://github.com/candy-Tong/AppHotkeys/releases). Build it on a Mac with Xcode 15 or compatible Command Line Tools and Swift 5.9 or later. Apple may require a newer macOS version for the build tools than the app itself targets. See [Build from source](#build-from-source).

1. Open **AppHotkeys.app**. All four shortcuts are active by default.
2. Press **⌥1** for the first pinned app, **⌥2** for the second, **⌥3** for the third, or **⌥4** for the fourth.
3. Open the control window from the menu bar to see the four current targets. Drag an app to a different position in the Dock to change which key opens it. Use the menu bar to pause or resume all four shortcuts, or quit.

The four positions count pinned apps, skipping Finder, files, folders, stacks, and recent or temporary apps. If a position is empty, its key has no target. While the shortcuts are active, macOS reserves the combinations. Pause all four to type the characters they normally produce, such as `¡` for ⌥1 on a US keyboard layout.

## Permissions

- **Open or activate an app** works without Accessibility or Input Monitoring. Start with this action if you want the fewest permissions.
- Turn on **Minimize on repeat** to minimize or restore windows with all four shortcuts. Grant Accessibility from the app or go to **System Settings → Privacy & Security → Accessibility**. On macOS 11–12, open **System Preferences → Security & Privacy → Privacy → Accessibility**. Until you grant permission, repeating a shortcut with this mode enabled hides the active app.
- **Open at login** is optional. Use the setting on macOS 13 and later. On macOS 11–12, add the app in **System Preferences → Users & Groups → Login Items**. If macOS asks for approval, review the item in system settings.

AppHotkeys stores its settings locally. See the [privacy notice](PRIVACY.md) and [Apple's Accessibility permission guide](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac).

## Compatibility

| Item | Support and verification |
| --- | --- |
| CPU | A Universal app contains native `arm64` (Apple silicon) and `x86_64` (Intel) executables. CI is configured to test both architectures on GitHub's macOS 15 runners. |
| Minimum deployment target | macOS 11 Big Sur. Big Sur and Monterey require separate interactive validation. See the [test plan](docs/testing.md) for the hardware and system versions to check. |
| macOS 15.0–15.1 | The system can reject the four Option shortcuts with `-9868`. Update macOS to 15.2 or later, or pause the shortcuts until you can update. [Apple Developer Forums](https://developer.apple.com/forums/thread/763878) |

## Build from source

Use a macOS Swift 5.9+ toolchain with the macOS SDK. Install the developer tools with `xcode-select --install` if needed. If a future SDK raises the minimum deployment target, use a toolchain that supports macOS 11, such as Xcode 16.4. [Apple SDK and system requirements](https://developer.apple.com/xcode/system-requirements/)

```sh
git clone https://github.com/candy-Tong/AppHotkeys.git
cd AppHotkeys
./scripts/build-app.sh
./scripts/verify-app.sh dist/AppHotkeys.app
open dist/AppHotkeys.app
```

The build has no external Swift packages. To keep the app and use Open at Login, move it to `/Applications` or `~/Applications` and then launch it from that location. Locally built copies use an ad hoc signature and may require you to reselect the app in Accessibility after a rebuild.

## Upgrading from the original script

The new app waits while it detects the original AppHotkeys process. Stop the old login agent with the commands below to activate the four shortcuts. Keep the new app in `/Applications` or a separate folder so the original remains available for rollback.

```sh
legacy_agent="gui/$(id -u)/com.candy.apphotkeys"
launchctl disable "$legacy_agent"
if launchctl print "$legacy_agent" >/dev/null 2>&1; then
  launchctl bootout "$legacy_agent"
fi
```

To switch back, turn off the new app's login item and quit it. Then run `launchctl enable "gui/$(id -u)/com.candy.apphotkeys"` and sign out and back in to start the original agent again.

## Troubleshooting and uninstalling

- **Shortcut does not work.** Confirm AppHotkeys is running and the shortcuts are resumed. Check the current target and registration status in the control window. Pin the app in the first four positions, or release the combination in the conflicting app.
- **Minimize is unavailable.** Check the separate Accessibility setting. If a locally rebuilt app is already selected but still shown as untrusted, remove its old Accessibility entry and add the current installed copy.
- **Remove AppHotkeys.** Turn off Open at Login or remove the manual Login Item, then quit the menu bar app and delete `AppHotkeys.app`. You can also revoke Accessibility and remove the local settings described in the [privacy notice](PRIVACY.md).

For help, [open a GitHub issue](https://github.com/candy-Tong/AppHotkeys/issues/new/choose). For a vulnerability, follow the [security policy](SECURITY.md). See [CONTRIBUTING](CONTRIBUTING.md) to help improve the project.

## License

[MIT](LICENSE) © 2026 candy-Tong.
