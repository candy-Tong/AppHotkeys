# Contribute to AppHotkeys

Documentation, reproducible bug reports, keyboard layout or compatibility testing, and code changes are welcome. Read the [code of conduct](CODE_OF_CONDUCT.md) and use the [private security reporting channel](SECURITY.md) for a vulnerability.

## Get a local build

Fork and clone the repository. Automated tests use Swift Testing and require a Swift 6 toolchain with Swift Testing support, such as Xcode 16 or compatible Command Line Tools. Run these checks from the repository root before submitting a pull request.

```sh
./scripts/test.sh
./scripts/build-app.sh
./scripts/verify-app.sh dist/AppHotkeys.app
```

The build uses Swift 5.9 or later and has no external Swift packages. Install the developer tools with `xcode-select --install` if needed. Use a macOS SDK that supports a macOS 11 deployment target, such as the SDK in Xcode 16.4. Local bundles use an ad hoc signature. [Apple SDK and system requirements](https://developer.apple.com/xcode/system-requirements/)

Open a development build with its own shortcut settings and login changes disabled.

```sh
preview_settings=$(mktemp -d "${TMPDIR:-/tmp}/apphotkeys-settings.XXXXXX")
open -n dist/AppHotkeys.app --args --settings-directory "$preview_settings" --show-settings
```

The preview reads the login status for its bundle and registers the global shortcuts. Run a single instance when testing shortcut combinations, or use a separate macOS account. For login registration and opt-out tests, launch the installed bundle normally in a test account.

Use the [manual test plan](docs/testing.md) for behavior that depends on a desktop session, such as actual global-key registration, Dock changes, accessibility consent, and login items. We especially welcome results from macOS 11–12 on Intel and Apple silicon. Include the macOS version, architecture, keyboard layout, commit, and the cases you ran.

## Propose a change

1. Check existing issues and pull requests. AppHotkeys opens the first ten pinned Dock apps with ⌥1 through ⌥9 and ⌥0. For changes that affect shortcut behavior, permissions, or minimum macOS, open an issue first.
2. Keep unrelated changes out of the same pull request. For a regression in settings or Dock discovery, use a small synthetic fixture beside the existing tests. Keep real account data and app paths local.
3. Update both READMEs when user instructions change. Include before and after screenshots for visual changes, with personal apps and paths removed.
4. Open a pull request and describe the tests you actually ran, including any platforms that still need verification.

By submitting a contribution, you agree to license it under the project's [MIT license](LICENSE). Keep dependency additions explicit. Releases and compatibility claims follow the [maintainer runbook](docs/releasing.md).
