---
scope: Building and running the iOSMtrls package and Demo app (SwiftPM, XcodeGen, simulators), the motion-policy grep, the DocC catalog, the README, and where the web collection page lives.
globs: [Package.swift, Demo/project.yml, README.md, Site/index.html, Sources/iOSMtrls.docc/FloatingActions.md, Sources/iOSMtrls.docc/GettingStarted.md, Sources/iOSMtrls.docc/Motion.md, Sources/iOSMtrls.docc/Theming.md, Sources/iOSMtrls.docc/iOSMtrls.md]
keywords: [build, swift build, no such module UIKit, xcodebuild, xcode, xcodegen, project.yml, simulator, ios 26, swift 6.2, strict concurrency, demo, motion-policy, scripts, docc, docbuild, Topics, symbol links, documentation, readme, web collection, Site]
updated: 2026-11-05
---

# Build

How to build, run, and document the SPM package and its Demo catalog app.

## Where things live
- Package manifest: `Package.swift`. Demo project spec: `Demo/project.yml`, which generates the gitignored `Demo/Demo.xcodeproj/`.
- Human docs: `README.md`; the DocC catalog `Sources/iOSMtrls.docc/` — `iOSMtrls.md` (landing page and `## Topics` index) and the articles `GettingStarted.md`, `Theming.md`, `FloatingActions.md`, `Motion.md`.
- The motion primitives the demo may use: `Sources/Foundations/Motion.swift`.
- Web collection: `Site/index.html`, a static page outside the package and the Demo, with one picture per component in `Site/shots/`. Ten strips, black up through graphite, one per category; a tapped strip jumps up under the header and lists its components, and a component's row opens in place into one wide picture that scrolls sideways: its catalog page's screens side by side, light on the top row and dark below. Nothing on the page animates. Nested rows size from the room under the open strip, tightening only to fit. Neither the sheet nor an open strip scrolls past its ends. The pictures are `Site/shots/<key>.jpg` (key `a01` is the category letter and position), built from iPhone 17 Pro screenshots. A picture shows its widget: an overlay component (Banner, Toast, Loading Overlay, Sheet, Alert, Actions Overlay) has one screen per example with the overlay open and no launcher pages; any other component has its catalog page, top down to Parameters, then its open state where it has one (menu, date and color pickers, swiped row, FAB menu, pushed panel, a day held on the calendar, a row or card mid-drag, the row list in Edit mode, the full-screen demos). Motion has frames across each replay, taken from a screen recording.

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
  on `iOSMtrls` and Point-Free `swift-snapshot-testing` (`from: "1.19.0"`);
  SwiftPM's target-based resolution means library consumers never fetch it.

## Building / running — `swift build` does NOT work on a macOS host

`swift build` from the repo root **fails on a macOS host**: a clean build
errors with `no such module 'UIKit'`.
The sources `import UIKit` for the UIViewRepresentable text bridges
(`TextFieldBridge.swift`) and `UIVisualEffectView` blur, and the package targets
iOS exclusively, so SPM compiling for the macOS host cannot find UIKit. This is
expected, not a misconfiguration — do not try to "fix" it.

(Note: a *stale* `.build` ModuleCache can also error with `missing required
module 'SwiftShims'` / a wrong module-cache path if the repo was moved on disk.
`rm -rf .build` clears that; the underlying UIKit failure remains.)

Canonical way to build/run:

- Open the package in **Xcode 26 or later** and build against an **iOS 26 simulator**
  (Requirements per README: iOS 26+, Xcode 26+, Swift 6.2). Xcode picks the iOS
  SDK, so UIKit resolves and it compiles.
- To compile the library from the command line, target the simulator SDK rather
  than the host, e.g.
  `xcodebuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator' build`
  (or a concrete `-destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'`).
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
Key facts from
`project.yml`: deployment target iOS 26.0; the `Demo` app target sources the
`Demo/Sources` tree and depends on the local `iOSMtrls` package (`path: ..`);
the app bundles no media beyond its
app icon — the Music scene streams its songs and loads its art from jmsdnns.com;
universal (`TARGETED_DEVICE_FAMILY "1,2"`); automatic code signing
(`CODE_SIGN_STYLE: Automatic`) — simulator builds need no signing team; bundle id
`com.ideamtrls.iosmtrls.demo`; `Demo/Sources/Info.plist` is written by XcodeGen
from `info.properties`, so change its keys in `project.yml`;
`SWIFT_VERSION: "6.0"` (language mode 6 for the app target);
`LM_SKIP_METADATA_EXTRACTION: YES` — the app has no App Intents, so metadata
extraction is skipped to keep the build log free of the
`appintentsmetadataprocessor` warning. After adding/removing files under
`Demo/Sources`, re-run `xcodegen generate`.

The Demo app's Music scene imports **AVFoundation**
(`Demo/Sources/Catalog/Scenes/Music/MusicModel.swift` streams the site's MP3s
with `AVPlayer`; `MusicData.swift` reads their embedded covers with `AVURLAsset`).
The package itself is
platform-pure — `grep -rn AVFoundation Sources/` is empty — since AVFoundation
is a demo-only concern, not a design-system dependency.

## Motion-policy check — a one-line grep, no script

**A script earns its place by being really worthwhile or easy to collect, such as screenshot capture or shipping the Demo to TestFlight; a one-line check stays a one-liner.** The repo has no `Scripts/` directory today. To verify the motion policy (apps never hand-roll animation — see `Conventions.md`), run the check directly from the repo root:

```bash
grep -rnE 'withAnimation|\.animation\(|\.transition\(|withTransaction\(' Demo/Sources | grep -v 'TimelineView(\.animation'
```

No output = the demo is clean; CI runs this exact pipeline. The second grep exempts the one sanctioned pattern, the `TimelineView(.animation…)` schedule (a clock source, not the animation modifier). `Demo/Sources` has none, so the exemption filters nothing. The only motion an app is allowed is native containers and the two `Sources/Foundations/Motion.swift` primitives (`imInstantSwitch`, `.imCrossfade`), none of which match the banned patterns.

## Documentation — DocC catalog, README, `///` comments

The package ships human-facing docs alongside `Digest/` (the agent-facing source
of system-level context):

- **DocC catalog** (inside the target's `path`, so SwiftPM picks it up with no
  manifest change). `iOSMtrls.md` is the landing page: the signature-look
  overview plus a `## Topics` index that curates every public symbol into
  Essentials (the articles) and the ten source categories (Foundations … Data
  Display). A new public symbol gets a line in its category's Topics group.
- **`README.md`** — the human-facing front page: overview, requirements,
  installation, quick start, a component table by category, theming, the
  catalog app, testing, documentation.
- **`///` doc comments are the per-symbol docs** — keep them current; DocC
  renders them as each symbol's page.

Build: `xcodebuild docbuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator' -derivedDataPath <dd>`
(output `iOSMtrls.doccarchive` under `<dd>/Build/Products/Debug-iphonesimulator/`).
The build is warning-free; keep it that way. Link-syntax facts for the iOS 26
SDK: `View`, `EdgeInsets`, and `EnvironmentValues` extensions live under
**`SwiftUICore`** (`SwiftUICore/View/imCard(padding:radius:elevation:fill:)`),
while style-protocol statics stay under `SwiftUI`
(`SwiftUI/ButtonStyle/imPrimary`). The two `imTokens(_:)` overloads
need disambiguation: `-(IMTokens)` for the token-set form and the hash
`-3f3pw` for the transform-closure form. Code samples in the README and
articles compile against the current API — check them by compiling a
throwaway copy inside the target before changing them.

## See also
- `Testing.md` — the test suite, the snapshot harness, and CI.
- `Conventions.md` — the motion policy the grep enforces, and the strict-concurrency rules.
- `Demo.md` — catalog app structure (Pages/registry) and adding components to it.
