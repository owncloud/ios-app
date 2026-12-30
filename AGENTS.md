# AGENTS.md

## Read first

This repository contains the ownCloud iOS and iPadOS app, its shared frameworks
and its system extensions. Start with `README.md`, the affected Xcode target
and the nearest subsystem README. Check current code and tests for exact behavior.

Before changing account, file, sync or extension behavior, read
`ios-sdk/doc/ARCHITECTURE_OVERVIEW.md` and `ios-sdk/AGENTS.md`. The SDK's
public headers describe its contracts. Treat `ios-sdk/doc/concepts/` as
historical context.

Keep changes focused. Preserve unrelated work, including work inside the
`ios-sdk` Git submodule. Avoid incidental formatting, project file churn and
dependency upgrades. Get approval before adding third-party dependencies.

## Choose the owning layer

| Location 		                                     | Responsibility 					 |
| ---------------------------------------------------------- | ------------------------------------------------- |
| `ownCloud/`                                                | App lifecycle, scene composition, app-specific actions, viewers, settings and integrations |
| `ownCloudAppShared/`                                       | Reusable Swift client behavior and UIKit components shared with extensions |
| `ownCloudAppFramework/`                                    | The `ownCloudApp` framework, including Objective-C APIs for branding, licensing, search, VFS and File Provider services |
| `ownCloud File Provider/` and `ownCloud File Provider UI/` | Files integration, enumeration and provider UI |
| Share, Action and Intents targets                          | Host-specific entry points, request handling and completion |
| `ios-sdk/`                                                 | Reusable account, connection, query, sync, persistence and resource APIs |

- Keep dependencies flowing from host targets into reusable frameworks.
  `ownCloudAppShared` can use `ownCloudApp`. Keep both extension-safe.
  Check target membership, imports and resource bundles when moving code.
- Prefer existing protocols, categories, Swift extensions and registrations.
  Keep app-specific policy in this repository. Change the SDK only when its
  existing APIs cannot support the required behavior. Do not reach into the
  SDK's internal structures.
- For SDK changes, follow its own guidance and keep the SDK change and app
  submodule update separately reviewable. CI checks out the pinned revision.

## Account and scene ownership

Read `ownCloudAppShared/Client/Account/README.md`. Two windows can browse the
same account while showing different drives, folders and selections.

- `SceneDelegate` creates a `ClientContext` for its `AppRootViewController`.
  Pass that context or derive a child context for the initiating scene.
  Avoid global lookups for the current window, presenter or account.
- Reuse `AccountConnectionPool.shared` for shared client connections. Attach
  and remove `AccountConnectionConsumer` instances with their owners. Closing
  one view must leave other consumers of the same bookmark working.
- A context can outlive its core. Before applying asynchronous results, check
  that the scene, account and item still match. Remove observers, queries
  and event handlers when their owner stops using them.
- Where `OCCore` access is needed, whenever possible avoid strong references
  to it. Instead use `ClientContext` and its weak `OCCore` reference.  
- Where direct core access is necessary, go through `OCCoreManager` and balance
  requests and returns through `OCCoreManager`. Dispatch before requesting or
  returning a core from a request completion handler to avoid deadlock. Keep
  long-lived core references weak.
- Use `OCBookmarkManager` for stored accounts.

## Files, synchronization and recovery

- Use `OCCore` commands for file operations, sharing and offline changes.
  Reserve `OCConnection` for setup, authentication and protocol-level work.
  Keep database, sync journal, sync queue and vault mutations behind SDK
  APIs. Do not try to circumvent SDK APIs and do not interact with these
  directly.
- Scope item identity to the bookmark and use `OCLocalID` across offline
  creation, rename, move and relaunch as it remains stable for the lifetime
  of an item. A provisional `OCFileID` can change after upload. Preserve 
  drive and bookmark context in `OCLocation`. Reserve `OCVaultLocation` for 
  VFS and File Provider work.
- Use `OCQuery`, coalesced change sets and `OCDataSource` transformations for
  live content. Reuse resource jobs and caches. Avoid polling, duplicate
  queries and full list rebuilds for incremental changes.
- Use `OCIssue` for immediate decisions such as certificate approval. Route
  persistent `OCSyncIssue` instances through the core delegate or message
  queue. Preserve retry, progress and cancellation behavior.
- The app and extensions can run concurrently in different processes.
  Preserve File Provider identifiers, domain boundaries and sync anchors.
  Use `OCKeyValueStore`, `OCLockManager` and `OCSignalManager` for shared
  state, locking and signaling. In-memory singletons are process-local.
- Keep background work recoverable after termination. Persist identifiers
  and securely codable context. Keep closures and UI references transient.
  Complete each request exactly once, including cancellation and error paths.
  Keep blocking work off the main thread and SDK queues.

## UIKit and extension points

- Update UIKit on the main thread. Support compact and regular layouts,
  multiple scenes, keyboard navigation, VoiceOver and Dynamic Type.
- Prefer UIKit and existing infrastructure for new UI. Do not use SwiftUI
  unless it offers scalable, UIKit-level performance, deterministic layout
  and rendering across OS versions and a significant advantage over a UIKit-
  based implementation.
- For item commands, follow `CreateFolderAction` in
  `ownCloudAppShared/Client/Actions/Implementations/`. Centralize applicability,
  permissions and supported locations in the action. Register it through
  `OCExtensionManager` in each relevant host. The Share extension has its
  own setup and does not run the app's `AppDelegate`.
- For viewers, read `ownCloud/Client/Viewer/README.md`. Reuse
  `DisplayViewController` for item observation, downloads and temporary claims.
  Check what happens when the user pages away or the item disappears.
- Use `NavigationContent` for competing navigation items, navigation revocation
  for disappearing selections and `AppStateAction` for scene restoration.
  See the respective READMEs under `ownCloudAppShared/`.
- Use the existing theme and CSS selectors for styling. Check light, dark
  and branded appearances. Follow nearby uses of `OCLocalizedString` and
  `OCLocalizedFormat` so automatic `xcstrings` management (by Xcode), bundle
  lookup, placeholders and managed overrides keep working. Translation changes
  go through Transifex.

## Configuration, privacy and maintainability

- Define configurable behavior through `OCClassSettings` with defaults,
  metadata and validation. Preserve the precedence of branding, managed
  configuration and other sources. See `doc/BUILD_CUSTOMIZATION.md` for
  compile-time options.
- Preserve app lock, certificate handling, Keychain access and policies on
  sharing and exporting data across every affected entry point. Never log
  credentials or tokens. Use `Log.mask` in Swift and `OCLogPrivate` in
  Objective-C for sensitive diagnostic values.
- Match the surrounding Swift or Objective-C style, tabs, section markers,
  Apache-2.0 headers and `.swiftlint.yml`. Keep Objective-C interfaces
  Swift-friendly. Check public header visibility and the framework umbrella
  header when exposing a new API.
- Change the source of generated content. Generate configuration docs from
  settings metadata with `tools/GenerateDocs/generate_docs.sh` from its own
  directory. Use `tools/MakeTVG/` for generated icons and
  `.github/workflows/generate-sbom.yml` for both SBOMs. Review `NOTICE`,
  `REUSE.toml` and bundled licenses when dependencies or assets change.

## Verification and handoff

- Use `ownCloud.xcodeproj`, the SDK revision pinned by the app and the Xcode
  version in `.xcode-version`. Respect each target's deployment settings.
  The main app supports iOS 15.4. Guard newer APIs and exercise the fallback.
- Build the affected scheme and add focused XCTest coverage for behavior
  changes. Use `ownCloud` for the integrated app and `ownCloudApp` for the
  framework. Tests in `ownCloudAppFrameworkTests/` belong to the
  `ownCloudAppTests` target. The metadata documentation test in
  `ownCloudTests/` can rewrite `doc/CONFIGURATION.json`.
- Choose an installed simulator. For example, to run the search tests from
  the repository root, set `SIMULATOR_UDID` and run

  ```sh
  xcodebuild test -project ownCloud.xcodeproj -scheme ownCloudApp \
    -destination "platform=iOS Simulator,id=$SIMULATOR_UDID" \
    -only-testing:ownCloudAppTests/SearchSegmentationTests
  ```

- Exercise the failure boundary relevant to the change. Examples include
  switching accounts during a request, restoring a second window, reconnecting
  after an offline rename and enumerating changes in Files after an app edit.
- Run `git diff --check` and inspect both repository statuses. Report what
  was verified, what could not run and any remaining device-only checks.
- For user-visible fixes, follow the examples in `changelog/unreleased/`.
  When preparing commits or PRs, follow the signing, DCO and rebase guidance
  in `README.md` and the checklist in `.github/pull_request_template.md`.

