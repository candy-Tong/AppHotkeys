# AppHotkeys

[English](README.md)

按 **⌥1 到 ⌥9**，打开或切换到 Mac 程序坞中对应的前九个固定 App。按 **⌥0** 打开或切换到第十个。拖动图标调整顺序，快捷键会自动跟随。

![AppHotkeys 控制窗口显示数字快捷键及其当前对应的程序坞 App](docs/assets/control-window.png)

## 下载和安装

**[下载 AppHotkeys Mac 版](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.2.0/AppHotkeys-0.2.0-universal.zip)** · [SHA-256 校验文件](https://github.com/candy-Tong/AppHotkeys/releases/download/v0.2.0/AppHotkeys-0.2.0-universal.zip.sha256)

1. 解压下载的文件，把 **AppHotkeys.app** 拖到 **应用程序** 文件夹。
2. 打开 **AppHotkeys.app**。全新安装默认启用十个快捷键。

此预览版使用临时签名。如果 macOS 在首次启动时提示无法验证开发者，确认文件来自本仓库后，按 Apple 的说明在 **隐私与安全性** 中选择 **仍要打开**。[Apple 打开 App 的指引](https://support.apple.com/zh-cn/102445)

## 使用快捷键

按住 Option，再按键盘数字行的 **1 到 9**，打开对应位置的固定 App，或按 **0** 打开第十个。点击菜单栏图标打开控制窗口，查看各快捷键当前对应的 App。要改变顺序，直接拖动程序坞里的图标。

程序坞位置只数固定 App，跳过访达、文件、文件夹、堆栈和最近使用或临时出现的 App。位置为空时，按键不会触发操作。快捷键启用时，macOS 会占用这些组合键。要输入它们原本对应的字符，例如美式键盘布局下 ⌥1 对应的 `¡`，可以先暂停快捷键。

## 暂停或卸载快捷键

- 在菜单栏选择 **Pause Shortcuts（暂停快捷键）**，释放十个组合键。需要时选择 **Resume Shortcuts（恢复快捷键）**。
- 在控制窗口点击 **Uninstall Shortcuts（卸载快捷键）**，一次释放全部组合键，重新打开 App 后也保持卸载状态。点击 **Install Shortcuts（安装快捷键）** 可以重新启用。是否在登录时启动 AppHotkeys 由 **Open at login（登录时打开）** 单独控制。

## 权限和登录启动

- **打开或切换 App** 无需辅助功能和输入监控权限。只需要启动或切换时，选择这一模式即可。
- 开启 **Minimize on repeat** 后，十个快捷键都可以最小化和恢复窗口。可在应用内发起授权，或打开 **系统设置 → 隐私与安全性 → 辅助功能**。macOS 11–12 的路径是 **系统偏好设置 → 安全性与隐私 → 隐私 → 辅助功能**。开启该模式但尚未授权时，再按一次会隐藏前台 App。
- **登录时打开** 是可选功能。macOS 13 起可在 AppHotkeys 里管理。macOS 11–12 可前往 **系统偏好设置 → 用户与群组 → 登录项** 手动添加。如果 macOS 要求批准，到系统设置里确认。

设置保存在本机。详见[隐私说明](PRIVACY.md)和 [Apple 辅助功能授权指引](https://support.apple.com/zh-cn/guide/mac-help/mh43185/mac)。

## 兼容性

| 项目 | 支持与验证情况 |
| --- | --- |
| 处理器 | Universal 构建包含 Apple 芯片的 `arm64` 和 Intel 的 `x86_64` 原生可执行文件。GitHub CI 配置在 macOS 15 的两种架构上测试。 |
| 最低构建目标 | macOS 11 Big Sur。Big Sur 和 Monterey 需要单独做实际运行验证，所需机器和系统版本见[测试计划](docs/testing.md)。 |
| macOS 15.0–15.1 | 系统可能拒绝注册这些 Option 快捷键，显示 `-9868`。请升级到 macOS 15.2 或更高版本，或在升级前暂停快捷键。 [Apple 开发者论坛](https://developer.apple.com/forums/thread/763878) |

## 排查和卸载

- **按了没有反应。** 确认 AppHotkeys 正在运行，且快捷键已安装、未暂停。在控制窗口里检查当前目标和注册状态。将目标 App 放在程序坞前十个固定 App 之内，或在发生冲突的应用中释放组合键。
- **最小化行为不生效。** 打开辅助功能设置，检查当前安装的 AppHotkeys 是否已获授权。
- **移除 AppHotkeys。** 选择 **Uninstall Shortcuts（卸载快捷键）**，关闭登录启动或移除手动添加的登录项，退出后把 **AppHotkeys.app** 移到废纸篓。如需撤销权限或清除设置，可参阅[隐私说明](PRIVACY.md)。

使用问题可[提交 GitHub Issue](https://github.com/candy-Tong/AppHotkeys/issues/new/choose)。安全漏洞请按[安全政策](SECURITY.md)私下报告。欢迎阅读[贡献指南](CONTRIBUTING.md)参与改进。

## 许可证

[MIT](LICENSE) © 2026 candy-Tong。
