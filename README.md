# AppHotkeys

[简体中文](README.zh-CN.md)

AppHotkeys runs with its icon in your Mac’s menu bar. Press **⌥1 through ⌥9** to open or switch to the first nine pinned Dock apps, and **⌥0** for the tenth. Rearrange those apps in the Dock and each key follows the new order automatically.

![AppHotkeys control window showing numbered shortcuts and their current Dock apps](docs/assets/control-window.png)

## Download and install

**[Download AppHotkeys for Mac](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.3.0/AppHotkeys-0.3.0-universal.zip)** · [SHA-256 checksum](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.3.0/AppHotkeys-0.3.0-universal.zip.sha256)

1. Unzip the download and drag **AppHotkeys.app** into **Applications**.
2. Open **AppHotkeys.app**. All ten shortcuts are enabled by default on first launch.

This preview uses an ad hoc signature. If macOS cannot verify the developer on first launch, confirm the download came from this repository and follow Apple's instructions for **Open Anyway** in **Privacy & Security**. [Apple's Gatekeeper guide](https://support.apple.com/en-us/102445)

## Use the shortcuts

Hold Option and press **1** through **9** on the number row for the corresponding pinned app, or **0** for the tenth. Press its shortcut again while the app is in front to minimize its windows. Press again to restore them. Drag an app to a different position in the Dock to change which key opens it.

The positions count pinned apps, skipping Finder, files, folders, stacks, and recent or temporary apps. If a position is empty, its key has no target. While the shortcuts are installed, macOS reserves the combinations.

## Menu bar

- Close or minimize the control window to return AppHotkeys to the menu bar. The shortcuts remain active. Choose **Control Panel…** from the AppHotkeys menu to see the current targets again.
- To stop AppHotkeys for the current session, choose **Quit AppHotkeys** from the menu bar.

## Uninstall shortcuts

Click **Uninstall Shortcuts** in the upper-right corner of the control window to release all ten combinations. They stay uninstalled when you reopen AppHotkeys or sign in again. **Install Shortcuts** turns all ten back on from the same spot.

## Permissions

Open **Control Panel…** from the menu bar. **Permissions** shows **OK** for ready features or **Needed** with a button to request access.

- **Accessibility.** Opening and switching apps works without Accessibility or Input Monitoring. If permission is missing, AppHotkeys asks macOS for Accessibility access the first time a shortcut would minimize a window in each session. Until you grant permission, pressing the frontmost app’s shortcut hides it. Choose **Allow Accessibility…** to request access or open the macOS approval pane. [Apple’s Accessibility guide](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac)
- **Login Startup.** AppHotkeys sets up login startup when you first open it. If needed, use **Enable Login Startup…** or **Open Login Items…** to complete setup. To turn it off, remove or disable AppHotkeys in macOS Login Items. If automatic setup is unavailable on macOS 11–12, open **System Preferences → Users & Groups → Login Items**. [Apple’s login items guide](https://support.apple.com/en-au/guide/mac-help/mh15189/27/mac/27)

AppHotkeys stores its shortcut state locally. See the [privacy notice](PRIVACY.md).

## Compatibility

| Item | Support and verification |
| --- | --- |
| CPU | A Universal app contains native `arm64` (Apple silicon) and `x86_64` (Intel) executables. CI is configured to test both architectures on GitHub's macOS 15 runners. |
| Minimum deployment target | macOS 11 Big Sur. Big Sur and Monterey require separate interactive validation. See the [test plan](docs/testing.md) for the hardware and system versions to check. |
| macOS 15.0–15.1 | The system can reject the Option shortcuts with `-9868`. Update macOS to 15.2 or later. [Apple Developer Forums](https://developer.apple.com/forums/thread/763878) |

## Troubleshooting and uninstalling

- **Shortcut does not work.** Confirm AppHotkeys is running and the shortcuts are installed. Check the current target and registration status in the control window. Pin the app among the first ten, or release the combination in the conflicting app.
- **Minimize is unavailable.** Choose **Allow Accessibility…** in the control panel and grant access to the installed copy of AppHotkeys.
- **Remove AppHotkeys.** Choose **Uninstall Shortcuts**, remove AppHotkeys from macOS Login Items, then quit the app and move **AppHotkeys.app** to the Trash. To revoke Accessibility access, see the [privacy notice](PRIVACY.md).

For help, [open a GitHub issue](https://github.com/candy-Tong/AppHotkeys/issues/new/choose). For a vulnerability, follow the [security policy](SECURITY.md). See [CONTRIBUTING](CONTRIBUTING.md) to help improve the project.

## License

[MIT](LICENSE) © 2026 candy-Tong.
