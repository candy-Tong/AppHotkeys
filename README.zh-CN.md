# AppHotkeys

[English](README.md)

按 **⌥1、⌥2、⌥3 或 ⌥4**，打开或切换到 Mac 程序坞中前四个固定的 App。拖动图标调整顺序，快捷键会自动跟随。

![AppHotkeys 控制窗口显示 Option 1 到 Option 4 当前对应的程序坞 App](docs/assets/control-window.png)

## 开始使用

首个预览版通过 [GitHub Releases](https://github.com/candy-Tong/AppHotkeys/releases) 提供源码。请在装有 Xcode 15 或兼容的命令行工具、Swift 5.9 或更新版本的 Mac 上构建。Apple 的开发工具可能要求比 App 更高的 macOS 版本。见[从源码构建](#从源码构建)。

1. 打开 **AppHotkeys.app**，四个快捷键默认启用。
2. 按 **⌥1** 打开第一个固定 App，**⌥2** 打开第二个，**⌥3** 打开第三个，**⌥4** 打开第四个。
3. 点击菜单栏图标打开控制窗口，查看四个键当前对应的 App。要改变顺序，直接拖动程序坞里的图标。菜单栏可以一起暂停或恢复四个快捷键，也可以退出应用。

程序坞位置只数固定 App，跳过访达、文件、文件夹、堆栈和最近使用或临时出现的 App。位置为空时，按键不会触发操作。快捷键启用时，macOS 会占用这些组合键。要输入它们原本对应的字符，例如美式键盘布局下 ⌥1 对应的 `¡`，可以先暂停快捷键。

## 权限和登录启动

- **打开或切换 App** 无需辅助功能和输入监控权限。只需要启动或切换时，选择这一模式即可。
- 开启 **Minimize on repeat** 后，四个快捷键都可以最小化和恢复窗口。可在应用内发起授权，或打开 **系统设置 → 隐私与安全性 → 辅助功能**。macOS 11–12 的路径是 **系统偏好设置 → 安全性与隐私 → 隐私 → 辅助功能**。开启该模式但尚未授权时，再按一次会隐藏前台 App。
- **登录时打开** 是可选功能。macOS 13 起可在 AppHotkeys 里管理。macOS 11–12 可前往 **系统偏好设置 → 用户与群组 → 登录项** 手动添加。如果 macOS 要求批准，到系统设置里确认。

设置保存在本机。详见[隐私说明](PRIVACY.md)和 [Apple 辅助功能授权指引](https://support.apple.com/zh-cn/guide/mac-help/mh43185/mac)。

## 兼容性

| 项目 | 支持与验证情况 |
| --- | --- |
| 处理器 | Universal 构建包含 Apple 芯片的 `arm64` 和 Intel 的 `x86_64` 原生可执行文件。GitHub CI 配置在 macOS 15 的两种架构上测试。 |
| 最低构建目标 | macOS 11 Big Sur。Big Sur 和 Monterey 需要单独做实际运行验证，所需机器和系统版本见[测试计划](docs/testing.md)。 |
| macOS 15.0–15.1 | 系统可能拒绝注册这四个 Option 快捷键，显示 `-9868`。请升级到 macOS 15.2 或更高版本，或在升级前暂停快捷键。 [Apple 开发者论坛](https://developer.apple.com/forums/thread/763878) |

## 从源码构建

需要 Swift 5.9 或更新版本及 macOS SDK。尚未安装命令行开发工具时，可先运行 `xcode-select --install`。如果未来的 SDK 提高最低构建目标，请选用仍支持 macOS 11 的工具链，例如 Xcode 16.4。 [Apple SDK 和系统要求](https://developer.apple.com/xcode/system-requirements/)

```sh
git clone https://github.com/candy-Tong/AppHotkeys.git
cd AppHotkeys
./scripts/build-app.sh
./scripts/verify-app.sh dist/AppHotkeys.app
open dist/AppHotkeys.app
```

项目没有第三方 Swift 依赖。长期使用或启用登录启动前，建议将 App 移到 `/Applications` 或 `~/Applications`，再从该位置打开。本地构建使用临时签名，重新构建后可能需要在辅助功能里重新选中 App。

## 从旧脚本迁移

检测到旧版 AppHotkeys 仍在运行时，新版会等待。运行下方命令停用旧登录代理后，新版会接管四个快捷键。将新 App 放在 `/Applications` 或与旧 App 不同的目录，方便保留旧版以备回退。

```sh
legacy_agent="gui/$(id -u)/com.candy.apphotkeys"
launchctl disable "$legacy_agent"
if launchctl print "$legacy_agent" >/dev/null 2>&1; then
  launchctl bootout "$legacy_agent"
fi
```

要切回旧版，先关闭新版的登录启动并退出，再运行 `launchctl enable "gui/$(id -u)/com.candy.apphotkeys"`。注销并重新登录后，旧版代理会再次启动。

## 排查和卸载

- **按了没有反应。** 确认 AppHotkeys 正在运行且快捷键没有暂停。在控制窗口里检查当前目标和注册状态。将目标 App 固定在程序坞前四个位置，或在发生冲突的应用中释放组合键。
- **最小化行为不生效。** 检查辅助功能里的授权。如果本地重建后仍显示未授权，删除旧授权条目并添加当前安装的 App。
- **卸载。** 先关闭登录启动或移除手动添加的登录项，再退出菜单栏 App 并删除 `AppHotkeys.app`。也可以撤销辅助功能授权，按[隐私说明](PRIVACY.md)清除本地设置。

使用问题可[提交 GitHub Issue](https://github.com/candy-Tong/AppHotkeys/issues/new/choose)。安全漏洞请按[安全政策](SECURITY.md)私下报告。欢迎阅读[贡献指南](CONTRIBUTING.md)参与改进。

## 许可证

[MIT](LICENSE) © 2026 candy-Tong。
