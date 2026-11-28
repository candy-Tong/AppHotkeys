# AppHotkeys

[简体中文](README.zh-CN.md)

Press **⌥1 through ⌥9** to open or switch to the first nine pinned apps in your Mac's Dock, and **⌥0** for the tenth. Rearrange those apps in the Dock and each key follows the new order automatically.

![AppHotkeys control window showing numbered shortcuts and their current Dock apps](docs/assets/control-window.png)

## Download and install

**[Download AppHotkeys for Mac](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.2.0/AppHotkeys-0.2.0-universal.zip)** · [SHA-256 checksum](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.2.0/AppHotkeys-0.2.0-universal.zip.sha256)

1. Unzip the download and drag **AppHotkeys.app** into **Applications**.
2. Open **AppHotkeys.app**. A fresh install enables all ten shortcuts by default.

This preview uses an ad hoc signature. If macOS cannot verify the developer on first launch, confirm the download came from this repository and follow Apple's instructions for **Open Anyway** in **Privacy & Security**. [Apple's Gatekeeper guide](https://support.apple.com/en-us/102445)

## Use the shortcuts

Hold Option and press **1** through **9** on the number row for the corresponding pinned app, or **0** for the tenth. Open the control window from the menu bar to see the current targets. Drag an app to a different position in the Dock to change which key opens it.

The positions count pinned apps, skipping Finder, files, folders, stacks, and recent or temporary apps. If a position is empty, its key has no target. While the shortcuts are active, macOS reserves the combinations. Pause them to type the characters they normally produce, such as `¡` for ⌥1 on a US keyboard layout.

## Pause or uninstall shortcuts

- Use **Pause Shortcuts** from the menu bar to release the ten key combinations, then **Resume Shortcuts** when you need them again.
- In the control window, click **Uninstall Shortcuts** to release all ten shortcuts at once and keep them uninstalled when AppHotkeys starts again. Click **Install Shortcuts** to enable them again. Use **Open at login** to manage whether AppHotkeys starts when you sign in.

## Permissions

- **Open or activate an app** works without Accessibility or Input Monitoring. Start with this action if you want the fewest permissions.
- Turn on **Minimize on repeat** to minimize or restore windows with any shortcut. Grant Accessibility from the app or go to **System Settings → Privacy & Security → Accessibility**. On macOS 11–12, open **System Preferences → Security & Privacy → Privacy → Accessibility**. Until you grant permission, repeating a shortcut with this mode enabled hides the active app.
- **Open at login** is optional. Use the setting on macOS 13 and later. On macOS 11–12, add the app in **System Preferences → Users & Groups → Login Items**. If macOS asks for approval, review the item in system settings.

AppHotkeys stores its settings locally. See the [privacy notice](PRIVACY.md) and [Apple's Accessibility permission guide](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac).

## Compatibility

| Item | Support and verification |
| --- | --- |
| CPU | A Universal app contains native `arm64` (Apple silicon) and `x86_64` (Intel) executables. CI is configured to test both architectures on GitHub's macOS 15 runners. |
| Minimum deployment target | macOS 11 Big Sur. Big Sur and Monterey require separate interactive validation. See the [test plan](docs/testing.md) for the hardware and system versions to check. |
| macOS 15.0–15.1 | The system can reject the Option shortcuts with `-9868`. Update macOS to 15.2 or later, or pause the shortcuts until you can update. [Apple Developer Forums](https://developer.apple.com/forums/thread/763878) |

## Troubleshooting and uninstalling

- **Shortcut does not work.** Confirm AppHotkeys is running and the shortcuts are installed and resumed. Check the current target and registration status in the control window. Pin the app among the first ten, or release the combination in the conflicting app.
- **Minimize is unavailable.** Open Accessibility settings and grant permission to the installed copy of AppHotkeys.
- **Remove AppHotkeys.** Choose **Uninstall Shortcuts**. Turn off **Open at login** or remove the manual Login Item, quit the app, and move **AppHotkeys.app** to the Trash. To remove app preferences or permissions, see the [privacy notice](PRIVACY.md).

For help, [open a GitHub issue](https://github.com/candy-Tong/AppHotkeys/issues/new/choose). For a vulnerability, follow the [security policy](SECURITY.md). See [CONTRIBUTING](CONTRIBUTING.md) to help improve the project.

## License

[MIT](LICENSE) © 2026 candy-Tong.
