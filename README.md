# ownCloud iOS App

<!-- OSPO-managed README | Generated: 2026-04-16 | v2 -->

[![License](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE) [![ownCloud OSPO](https://img.shields.io/badge/OSPO-ownCloud-blue)](https://kiteworks.com/opensource)

The official native iOS and iPadOS client for ownCloud, providing seamless file sync and sharing functionality, Files app integration, support for multiple windows, multiple accounts, drag-and-drop, sophisticated TLS certificate management and deep OS integration via extensions for cross-app collaboration.

## Highlights
* built from the ground up for iOS and iPadOS with a native UIKit UI
* written in Swift and Objective-C with maximum performance, memory efficiency, modularity, configurability, extensibility and security in mind
* full support for iPadOS features like multiple, resizable windows, drag and drop, context menus and more
* powerful search with support for scopes, filters, real-time updates, saved searches, search templates and offline capabilities
* file lists supporting sorting and multiple different list and grid views
* seamless integration with the iOS Files.app
* powerful sharing and collaboration features
* built-in viewers for many common file formats
* built-in document scanner producing compressed PDFs, JPEGs and PNGs
* built-in PDF markup feature
* support for oCIS web apps
* TLS certificate management - including rule-based user warnings and a certificate viewer with diff support
* highly configurable, with strong MDM support
* CSS-like themeing system with dark and light mode support
* optional support for UI watermarking and screenshot protection
* free on the App Store
* localized in many languages

## Getting Started

Follow the steps below to build the iOS app from source.

### Prerequisites

- Xcode (latest stable)
- iOS 15.4+ deployment target
- SwiftLint (optional)

### Build &amp; Run

To build this app in Xcode on your Mac and run it in the iOS Simulator:

1. Clone this repository

```bash
# Clone with submodules (includes ios-sdk)
git clone --recursive https://github.com/owncloud/ios-app.git
```

2. Open ownCloud.xcodeproj

```bash
cd ios-app
open ownCloud.xcodeproj
```

3. Wait for Xcode to resolve all SwiftPM dependencies

4. Hit Run (`Cmd` + `R`). An ownCloud demo server is available at [demo.owncloud.com](https://demo.owncloud.com).

## Documentation

- [iOS App Documentation](https://doc.owncloud.com/ios-app/)
- [Docs & Guides](https://owncloud.com/docs-guides/)

## Part of the ownCloud Mobile Ecosystem

This is the native iOS client for [ownCloud](https://owncloud.com). It connects to both ownCloud Infinite Scale (oCIS) and ownCloud Server 10 instances.

Available as a free download on the [App Store](https://apps.apple.com/app/id1359583808).

## Community & Support

**[Star](https://github.com/owncloud/ios-app)** this repo and **Watch** for release notifications!

- [ownCloud Website](https://owncloud.com)
- [Community Discussions](https://github.com/orgs/owncloud/discussions)
- [Matrix Chat](https://app.element.io/#/room/#owncloud:matrix.org)
- [Documentation](https://doc.owncloud.com)
- [Enterprise Support](https://owncloud.com/contact-us/)
- [OSPO Home](https://kiteworks.com/opensource)

## Contributing

We welcome contributions! Please read the [Contributing Guidelines](CONTRIBUTING.md)
and our [Code of Conduct](CODE_OF_CONDUCT.md) before getting started.

### Workflow

- **Rebase Early, Rebase Often!** We use a rebase workflow. Always rebase on the target branch before submitting a PR.
- **Dependabot**: Automated dependency updates are managed via Dependabot. Review and merge dependency PRs promptly.
- **Signed Commits**: All commits **must** be PGP/GPG signed. See [GitHub's signing guide](https://docs.github.com/en/authentication/managing-commit-signature-verification).
- **DCO Sign-off**: Every commit must carry a `Signed-off-by` line:
  ```
  git commit -s -S -m "your commit message"
  ```
- **GitHub Actions Policy**: Workflows may only use actions that are (a) owned by `owncloud`, (b) created by GitHub (`actions/*`), or (c) verified in the GitHub Marketplace.

## Translations

Help translate this project on Transifex:
**<https://explore.transifex.com/owncloud-org/owncloud-ios/>**

Please submit translations via Transifex -- do not open pull requests for translation changes.

## Security

**Do not open a public GitHub issue for security vulnerabilities.**

Report vulnerabilities at **<https://security.owncloud.com>** -- see [SECURITY.md](SECURITY.md).

Bug bounty: [YesWeHack ownCloud Program](https://yeswehack.com/programs/owncloud-bug-bounty-program)

## License

This project is licensed under the [Apache-2.0](LICENSE).

## About the ownCloud OSPO

The [Kiteworks Open Source Program Office](https://kiteworks.com/opensource), operating under
the [ownCloud](https://owncloud.com) brand, launched on May 5, 2026, to steward the open source
ecosystem around ownCloud's products. The OSPO ensures transparent governance, license compliance,
community health, and sustainable collaboration between the open source community and
[Kiteworks](https://www.kiteworks.com), which acquired ownCloud in 2023.

- **OSPO Home**: <https://kiteworks.com/opensource>
- **GitHub**: <https://github.com/owncloud>
- **ownCloud**: <https://owncloud.com>

For questions about the OSPO or licensing, contact ospo@kiteworks.com.
