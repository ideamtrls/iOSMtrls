---
scope: Building and running the iOSMtrls package and the Demo app (Package.swift, XcodeGen and project.yml, schemes, simulator destinations), the motion-policy grep, the DocC catalog and its symbol links, and the README and its screenshots.
globs: [Package.swift, Demo/project.yml, README.md, Screenshots/**, Sources/iOSMtrls.docc/FloatingActions.md, Sources/iOSMtrls.docc/GettingStarted.md, Sources/iOSMtrls.docc/Motion.md, Sources/iOSMtrls.docc/Theming.md, Sources/iOSMtrls.docc/iOSMtrls.md]
keywords: [build, swift build, no such module UIKit, SwiftShims, xcodebuild, scheme, destination, Package.resolved, swift-snapshot-testing, xcodegen, project.yml, Info.plist, DemoUITests, simulator, iOS 26.5, swift 6.2, strict concurrency, AVFoundation, motion-policy grep, scripts, docc, docbuild, doccarchive, Topics, symbol links, SwiftUICore, disambiguation hash, README, Screenshots, screenshot, picture, prefers-color-scheme, sips]
updated: 2026-11-17
---

# Build

How to build, run, and document the SPM package and its Demo catalog app.

## Where things live
- Package manifest: `Package.swift`. Demo project spec: `Demo/project.yml`, which generates the gitignored `Demo/Demo.xcodeproj/`.
- Human docs: `README.md`, with its screenshots in `Screenshots/`; the DocC catalog `Sources/iOSMtrls.docc/` — `iOSMtrls.md` (landing page and `## Topics` index) and the articles `GettingStarted.md`, `Theming.md`, `FloatingActions.md`, `Motion.md`.
- The motion primitives the demo may use: `Sources/Foundations/Motion.swift` (`imInstantSwitch(_:)`, `.imCrossfade(value:)`).

## The package (Package.swift)

- swift-tools-version `6.2`. Single library product **`iOSMtrls`** built from one
  target named `iOSMtrls` whose `path` is `"Sources"` (sources live directly
  under `Sources/`, not `Sources/iOSMtrls/`).
- Platform: **`.iOS(.v26)` only** — there is no macOS platform.
- swiftSettings: `.swiftLanguageMode(.v6)` and
  `.enableExperimentalFeature("StrictConcurrency")`. Treat the whole module as
  Swift 6 strict-concurrency: new code must be `Sendable`-clean / actor-correct.
- The library target has no dependencies. The test target `iOSMtrlsTests`
  (`Tests/iOSMtrlsTests`, same Swift 6 / strict-concurrency settings) depends
  on `iOSMtrls` and `swift-snapshot-testing` (`from: "1.19.0"`, product
  `SnapshotTesting`), whose off-screen window the unit tests host views in
  (`Testing.md`); SwiftPM's target-based resolution means library consumers
  never fetch it. `Package.resolved` is gitignored, so each checkout resolves
  the newest 1.x (it pulls in `swift-custom-dump`, `swift-syntax` and
  `swift-issue-reporting` transitively).

## Building / running — `swift build` does NOT work on a macOS host

`swift build` from the repo root **fails on a macOS host**: a clean build
errors with `no such module 'UIKit'`. The sources import UIKit throughout —
the text-field bridges (`Sources/Internal/TextFieldBridge.swift`), the
`UIVisualEffectView` blur (`Sources/Overlays/BackdropBlur.swift`), the image
pipeline, gesture recognizers, the theme's dynamic colors — and the package
targets iOS exclusively, so SPM compiling for the macOS host cannot find UIKit.
This is expected, not a misconfiguration — do not try to "fix" it.

A *stale* `.build` ModuleCache (the repo moved on disk) errors differently,
with `missing required module 'SwiftShims'` or a wrong module-cache path;
`rm -rf .build` clears that, and the UIKit failure remains.

Canonical way to build/run:

- Open the package in **Xcode 26 or later** and build against an **iOS 26 simulator**
  (Requirements per README: iOS 26+, Xcode 26+, Swift 6.2). Xcode picks the iOS
  SDK, so UIKit resolves and it compiles.
- To compile the library from the command line, target the simulator SDK rather
  than the host, e.g.
  `xcodebuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator' build`
  (or a concrete `-destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'`,
  the destination README uses: the floor's runtime; `Testing.md` targets the same
  simulator by `id=<udid>` because its accessibility step needs the UDID).
  `iOSMtrls` is the repo root's only scheme; `Demo` exists only in the generated
  project.
- Per-component `#Preview` blocks (light + dark) make the Xcode canvas the
  fastest build-and-look loop for a single component.

## Demo app (XcodeGen)

The Demo is a catalog app under `Demo/`. **`Demo/project.yml` is the tracked
source of truth; `Demo/Demo.xcodeproj/` is generated and gitignored** (see
`.gitignore` — "recreate with `xcodegen generate` inside Demo/"). Never edit the
`.xcodeproj` by hand; regenerate it.

```bash
brew install xcodegen      # once, if not installed
cd Demo
xcodegen generate         # writes Demo.xcodeproj from project.yml
open Demo.xcodeproj
```

Then run the **Demo** scheme on an iOS 26 simulator, or build it from `Demo/`
with `xcodebuild -project Demo.xcodeproj -scheme Demo -destination 'platform=iOS Simulator,id=<sim>' build`.
After adding or removing files under `Demo/Sources` or `Demo/UITests`, re-run
`xcodegen generate`.

Key facts from `project.yml`:
- Deployment target iOS 26.0; `bundleIdPrefix: com.ideamtrls.iosmtrls`.
- `Demo` app target: sources the `Demo/Sources` tree and depends on the local
  `iOSMtrls` package (`path: ..`); bundle id `com.ideamtrls.iosmtrls.demo`;
  universal (`TARGETED_DEVICE_FAMILY "1,2"`); automatic code signing
  (`CODE_SIGN_STYLE: Automatic`), so simulator builds need no signing team;
  `SWIFT_VERSION: "6.0"` (language mode 6 for the app target);
  `LM_SKIP_METADATA_EXTRACTION: YES` — the app has no App Intents, so metadata
  extraction is skipped to keep the build log free of the
  `appintentsmetadataprocessor` warning.
- `Demo/Sources/Info.plist` is written by XcodeGen from the target's
  `info.properties` (display name `iOSMtrls`, an empty `UILaunchScreen`, a
  single scene), so change its keys in `project.yml`.
- The app bundles no media beyond its app icon — the Music scene streams its
  songs and loads its art from jmsdnns.com.
- `DemoUITests` UI-test bundle: sources `Demo/UITests/`, bundle id
  `com.ideamtrls.iosmtrls.demo.uitests`, `TEST_TARGET_NAME: Demo`, a generated
  Info.plist, and the app's signing, Swift version and metadata setting.
- The `Demo` scheme builds `DemoUITests` for testing only, and its test action
  runs that bundle (`Testing.md`); run, test and analyze use Debug, profile
  and archive Release.

The Demo app's Music scene imports **AVFoundation**
(`Demo/Sources/Catalog/Scenes/Music/MusicModel.swift` streams the site's MP3s
with `AVPlayer`; `MusicData.swift` reads their embedded covers with `AVURLAsset`).
The package itself is platform-pure — `grep -rn AVFoundation Sources/` is
empty — since AVFoundation is a demo-only concern, not a design-system
dependency.

## Motion-policy check — a one-line grep, no script

**A script earns its place only for real multi-step work, such as screenshot capture or shipping the Demo to TestFlight; a one-line check stays a one-liner.** The repo has no `Scripts/` directory. To verify the motion policy (apps never hand-roll animation — see `Conventions.md`), run the check directly from the repo root:

```bash
grep -rnE 'withAnimation|\.animation\(|\.transition\(|withTransaction\(' Demo/Sources | grep -v 'TimelineView(\.animation'
```

No output = the demo is clean. The second grep exempts the one sanctioned pattern, the `TimelineView(.animation…)` schedule (a clock source, not the animation modifier); `Demo/Sources` has none, so the exemption filters nothing. The two `Motion.swift` primitives are what an app uses instead, and neither call matches the banned patterns.

## Documentation — DocC catalog, README, `///` comments

The package ships human-facing docs alongside `Digest/` (the agent-facing source
of system-level context):

- **DocC catalog** (inside the target's `path`, so SwiftPM picks it up with no
  manifest change). `iOSMtrls.md` is the landing page: the signature-look and
  surface-setting overview plus a `## Topics` index that curates the public
  symbols into Essentials (the four articles) and the ten source categories,
  one group per `Sources/` folder (Foundations … Data Display; `Internal/` has
  none). A new public symbol gets a line in its category's Topics group. DocC
  files an uncurated symbol under its default groups **without a warning**, so
  a missed line only shows by diffing the public declarations against the
  index.
- **`README.md`** — the human-facing front page, plain and built around
  screenshots: a one-line pitch; the six demo apps; what sets the library
  apart (the + and the remote of tiles it opens, overlays that blur and
  surfaces that frost, 64 pt rows); then requirements, install, a quick start,
  a token override, running the demo, and the test command. It holds no API
  reference; the symbols live in the DocC catalog and the `///` comments.
  Its screenshots live in `Screenshots/`, a light and a dark copy of each
  (`<name>.jpg` and `<name>-dark.jpg`, scaled to 1200 px tall with
  `sips -Z 1200 -s formatOptions 80`), captured from the demo's scenes. Each
  shows as a `<picture>` that follows the reader's light or dark appearance,
  three to a row for the apps and two for each idea.
- **`///` doc comments are the per-symbol docs** — keep them current; DocC
  renders them as each symbol's page.

Build: `xcodebuild docbuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator'`
(output `iOSMtrls.doccarchive` under the derived data's `Build/Products/Debug-iphonesimulator/`;
its diagnostics land in `iOSMtrls-diagnostics.json` under
`Build/Intermediates.noindex/iOSMtrls.build/Debug-iphonesimulator/iOSMtrls-t.build/`).
The build is warning-free; keep it that way. Link syntax: `View`, `EdgeInsets`,
and `EnvironmentValues` extensions live under **`SwiftUICore`**
(`SwiftUICore/View/imCard(padding:radius:elevation:)`), while style-protocol
statics stay under `SwiftUI` (`SwiftUI/ButtonStyle/imPrimary`). Overloads are
told apart by their full argument labels; the two `imTokens(_:)` overloads share
one, so they take `-(IMTokens)` for the token-set form and the hash `-3f3pw` for
the transform-closure form. Code samples in the README and articles compile
against the current API — check them by compiling a throwaway copy inside the
target before changing them.

## See also
- `Testing.md` — running the unit and UI tests, the shared test pins, and the hostless window.
- `Conventions.md` — the motion policy the grep enforces, and the strict-concurrency rules.
- `Demo.md` — catalog app structure (Pages/registry) and adding components to it.
