# Release runbook

The preview distributes a prebuilt Universal app and a SHA-256 checksum. An ad hoc-signed preview may require Apple's **Open Anyway** approval on the first launch. Use the Developer ID distribution gate below for a notarized release. [Apple's Gatekeeper guidance](https://support.apple.com/en-us/102445)

## Prebuilt preview gate

1. Review the changes and history for private configuration, credentials, or personal data. Open each README in GitHub and check the screenshot, commands, and links.
2. Run `./scripts/test.sh`, `./scripts/build-app.sh`, and `./scripts/verify-app.sh dist/AppHotkeys.app` from a fresh checkout. Confirm the [CI workflow](../.github/workflows/ci.yml) passes `Tests (Apple silicon)`, `Tests (Intel)`, and `Universal app` on the release commit.
3. Complete the interactive checks that the release claims to support. Record macOS version, architecture, and unverified cases in the release notes. The [test plan](testing.md) lists what to check.
4. Update the app version, download links in both READMEs, and [changelog](../CHANGELOG.md) together. Create a version tag for the reviewed commit and prepare a GitHub draft. Describe the user-visible changes, install path, macOS requirements, signature, and compatibility evidence.
5. Package the verified app with the commands below. Attach the ZIP and checksum to the draft. Download the exact assets and verify the checksum, bundle, and first launch. Record any unverified cases in the release notes.
6. Enable immutable releases before publication. Publish with **This is a pre-release** selected. Open both user guides and verify the download and checksum links.

```sh
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' dist/AppHotkeys.app/Contents/Info.plist)
archive="AppHotkeys-$version-universal.zip"
ditto -c -k --keepParent dist/AppHotkeys.app "dist/$archive"
(cd dist && shasum -a 256 "$archive" > "$archive.sha256")
```

To verify the downloaded assets, save both files in the same folder and run `shasum -a 256 -c AppHotkeys-<version>-universal.zip.sha256` there, using the version in the filename. After extracting the ZIP, use `./scripts/verify-app.sh` with the path to the extracted app. Test the downloaded app separately on clean machines to check Gatekeeper.

Use the [SemVer](https://semver.org/) format when tagging. The initial `0.x` series is considered a preview. Publish fixes under new tags so a version always identifies the same source. See [GitHub's immutable releases guidance](https://docs.github.com/en/code-security/how-tos/secure-your-supply-chain/establish-provenance-and-integrity/prevent-release-changes).

## Developer ID distribution gate

1. Check out the reviewed version tag. Install a valid **Developer ID Application** identity and set up a `notarytool` keychain profile using your Apple developer account. See [Apple's notarization workflow](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow).
2. Run the release script with the full named identity and keychain profile. The script builds the Universal app, signs it with Hardened Runtime and a secure timestamp, submits it for notarization, staples and validates the ticket, and assesses the app with Gatekeeper. It writes `AppHotkeys-<version>-universal.zip` and its `.sha256` companion to `dist/`.
3. Attach the ZIP and its checksum to the draft. Download the ZIP through a browser on clean target machines. Verify its SHA-256, the normal Finder first launch, both CPU architectures, and the supported minimum macOS. Follow the [interactive smoke test](testing.md#interactive-smoke-test).
4. If a trusted GitHub workflow built the release, attest the final ZIP and document `gh attestation verify`. Publish after the draft checks pass. For an immutable published asset, verify the download with `gh release verify-asset`. See [artifact attestations](https://docs.github.com/en/actions/how-tos/secure-your-work/use-artifact-attestations/use-artifact-attestations) and [release verification](https://docs.github.com/en/code-security/how-tos/secure-your-supply-chain/secure-your-dependencies/verify-release-integrity).

```sh
APPHOTKEYS_SIGN_IDENTITY='Developer ID Application: NAME (TEAMID)' \
APPHOTKEYS_NOTARY_PROFILE=apphotkeys \
./scripts/notarize-release.sh
```

Store signing and notarization credentials in the macOS Keychain or the restricted release environment. Keep signing jobs isolated from pull requests, and restrict publishing credentials to release jobs for reviewed versions.

## Repository maintenance

- Keep private vulnerability reporting enabled and monitor advisories. Direct issues, contribution review, and security disclosures through their documented channels.
- Require pull requests and the three CI checks before merging to `main` once those checks have run on GitHub. Prevent force pushes and branch deletion. Review every change to a workflow or to the app's permissions before merging. See [GitHub rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets).
- Review Dependabot's action updates and confirm that pinned SHAs belong to the upstream action. When macOS runner labels or SDK support changes, retest both CPU architectures and the prior minimum macOS before changing compatibility documentation.
