# AppHotkeys

[English](README.md)

AppHotkeys 的图标默认只显示在 Mac 右上角菜单栏。按 **⌥1 到 ⌥9** 打开或切换到程序坞中对应的前九个固定 App，按 **⌥0** 打开或切换到第十个。拖动图标调整顺序，快捷键会自动跟随。

![AppHotkeys 控制窗口显示数字快捷键及其当前对应的程序坞 App](docs/assets/control-window.png)

## 下载和安装

**[下载 AppHotkeys Mac 版](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.3.0/AppHotkeys-0.3.0-universal.zip)** · [SHA-256 校验文件](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.3.0/AppHotkeys-0.3.0-universal.zip.sha256)

1. 解压下载的文件，把 **AppHotkeys.app** 拖到 **应用程序** 文件夹。
2. 打开 **AppHotkeys.app**。全新安装默认启用十个快捷键。

此预览版使用临时签名。如果 macOS 在首次启动时提示无法验证开发者，确认文件来自本仓库后，按 Apple 的说明在 **隐私与安全性** 中选择 **仍要打开**。[Apple 打开 App 的指引](https://support.apple.com/zh-cn/102445)

## 使用快捷键

按住 Option，再按键盘数字行的 **1 到 9** 打开对应位置的固定 App，或按 **0** 打开第十个。该 App 在前台时，再按同一个快捷键即可最小化窗口，再按一次可恢复窗口。要改变顺序，直接拖动程序坞里的图标。

程序坞位置只数固定 App，跳过访达、文件、文件夹、堆栈和最近使用或临时出现的 App。位置为空时，按键不会触发操作。快捷键已安装时，macOS 会占用这些组合键。

## 菜单栏

- 关闭或最小化控制窗口后，AppHotkeys 会留在菜单栏，快捷键照常使用。点击菜单栏图标并选择 **Control Panel…（控制面板）**，即可查看各键对应的 App。
- 如果只想停止本次运行，请从菜单栏选择 **Quit AppHotkeys（退出 AppHotkeys）**。

## 卸载快捷键

点击控制窗口右上角的 **Uninstall Shortcuts（卸载快捷键）**，即可释放全部十个组合键。重新打开 App 或再次登录后仍保持卸载。点击同一位置的 **Install Shortcuts（安装快捷键）**，即可重新启用全部十个快捷键。

## 权限

从菜单栏打开 **Control Panel…（控制面板）**。**Permissions（权限）** 会显示 **OK**，或显示 **Needed（需要授权）** 和对应的操作按钮。

- **辅助功能。** 打开或切换 App 无需辅助功能和输入监控权限。每次运行期间，首次需要最小化窗口而又尚未授权时，AppHotkeys 会向 macOS 请求辅助功能权限。在授权前，对前台 App 再按一次对应快捷键会将它隐藏。点击 **Allow Accessibility…（允许辅助功能）** 可请求授权或打开 macOS 授权页面。[Apple 辅助功能授权指引](https://support.apple.com/zh-cn/guide/mac-help/mh43185/mac)
- **登录启动。** 首次打开时 AppHotkeys 会设置登录启动。需要确认时，可用 **Enable Login Startup…（启用登录启动）** 或 **Open Login Items…（打开登录项）** 完成设置。要关闭它，请在 macOS 登录项中停用或移除 AppHotkeys。macOS 11–12 如果无法自动设置，请前往 **系统偏好设置 → 用户与群组 → 登录项**。[Apple 登录项指引](https://support.apple.com/zh-cn/guide/mac-help/mh15189/27/mac/27)

快捷键状态保存在本机。详见[隐私说明](PRIVACY.md)。

## 兼容性

| 项目 | 支持与验证情况 |
| --- | --- |
| 处理器 | Universal 构建包含 Apple 芯片的 `arm64` 和 Intel 的 `x86_64` 原生可执行文件。GitHub CI 配置在 macOS 15 的两种架构上测试。 |
| 最低构建目标 | macOS 11 Big Sur。Big Sur 和 Monterey 需要单独做实际运行验证，所需机器和系统版本见[测试计划](docs/testing.md)。 |
| macOS 15.0–15.1 | 系统可能拒绝注册这些 Option 快捷键，显示 `-9868`。请升级到 macOS 15.2 或更高版本。 [Apple 开发者论坛](https://developer.apple.com/forums/thread/763878) |

## 排查和卸载

- **按了没有反应。** 确认 AppHotkeys 正在运行，且快捷键已安装。在控制窗口里检查当前目标和注册状态。将目标 App 放在程序坞前十个固定 App 之内，或在发生冲突的应用中释放组合键。
- **最小化行为不生效。** 在控制面板点击 **Allow Accessibility…（允许辅助功能）**，为当前安装的 AppHotkeys 授权。
- **移除 AppHotkeys。** 选择 **Uninstall Shortcuts（卸载快捷键）**，从 macOS 登录项中移除 AppHotkeys，退出后把 **AppHotkeys.app** 移到废纸篓。撤销辅助功能权限的步骤见[隐私说明](PRIVACY.md)。

使用问题可[提交 GitHub Issue](https://github.com/candy-Tong/AppHotkeys/issues/new/choose)。安全漏洞请按[安全政策](SECURITY.md)私下报告。欢迎阅读[贡献指南](CONTRIBUTING.md)参与改进。

## 许可证

[MIT](LICENSE) © 2026 candy-Tong。
