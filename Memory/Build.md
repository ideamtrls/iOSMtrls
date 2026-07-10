---
scope: Building, running, documenting, and testing the iOSMtrls package and Demo app.
globs:
  - Package.swift
  - Demo/project.yml
keywords: [build, swift build, xcode, xcodegen, simulator, ios 26, tests, ci, swift 6.2, strict concurrency, demo, lint, motion-policy, no scripts]
updated: 2026-07-06
---

# Build

How to build, run, document, and test the SPM package and its Demo catalog app.

## The package (Package.swift)

- swift-tools-version `6.2`. Single library product **`iOSMtrls`** built from one
  target named `iOSMtrls` whose `path` is `"Sources"` (sources live directly
  under `Sources/`, not `Sources/iOSMtrls/`).
- Platform: **`.iOS(.v26)` only** — there is no macOS platform.
- swiftSettings: `.swiftLanguageMode(.v6)` and
  `.enableExperimentalFeature("StrictConcurrency")`. Treat the whole module as
  Swift 6 strict-concurrency: new code must be `Sendable`-clean / actor-correct.
- No external dependencies.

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

- Open the package in **Xcode 26** and build against an **iOS 26 simulator**
  (Requirements per README: iOS 26+, Xcode 26, Swift 6.2). Xcode picks the iOS
  SDK, so UIKit resolves and it compiles.
- To compile the library from the command line, target the simulator SDK rather
  than the host, e.g.
  `xcodebuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator' build`
  (or a concrete `-destination 'platform=iOS Simulator,name=...,OS=26.0'`).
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

Then run the **Demo** scheme on an iOS 26 simulator. Key facts from
`project.yml`: deployment target iOS 26.0; the `Demo` app target sources the
`Demo/Sources` tree and depends on the local `iOSMtrls` package (`path: ..`);
also ships `Demo/Resources/Audio` as a blue-folder resources reference (not a
group), so the built app carries a real `Demo.app/Audio/` directory of MP3s that
the catalog's Music scene scans at launch — drop a file into
`Demo/Resources/Audio` and it appears next launch, no `xcodegen generate`
needed since folder references sync at build time; universal
(`TARGETED_DEVICE_FAMILY "1,2"`); automatic code signing
(`CODE_SIGN_STYLE: Automatic`) — simulator builds need no signing team; bundle id
`com.ideamtrls.iosmtrls.demo`; `Info.plist` at `Demo/Sources/Info.plist`;
`SWIFT_VERSION: "6.0"` (language mode 6 for the app target);
`LM_SKIP_METADATA_EXTRACTION: YES` — the app has no App Intents, so metadata
extraction is skipped to keep the build log free of the
`appintentsmetadataprocessor` warning. After adding/removing files under
`Demo/Sources`, re-run `xcodegen generate`.

The Demo app's Music scene imports **AVFoundation** for local audio playback
(`Demo/Sources/Catalog/Scenes/Music/MusicData.swift`,
`Demo/Sources/Catalog/Scenes/Music/NowPlaying.swift`). The package itself stays
platform-pure — `grep -rn AVFoundation Sources/` is empty — since AVFoundation
is a demo-only concern, not a design-system dependency.

## Motion-policy check — a one-line grep, no script

**This repo carries no `Scripts/` directory or shell-script tooling, by owner decision — do not add one.** To verify the motion policy (apps never hand-roll animation — see `Conventions.md`), run the check directly from the repo root:

```bash
grep -rnE 'withAnimation|\.animation\(|\.transition\(|withTransaction\(' Demo/Sources | grep -v 'TimelineView(\.animation'
```

No output = the demo is clean. The second grep filters the one sanctioned pattern, the `TimelineView(.animation…)` schedule (a clock source, not the animation modifier). The only motion an app is allowed is native containers and the two `Sources/Tokens/Motion.swift` primitives (`imInstantSwitch`, `.imCrossfade`), none of which match the banned patterns.

## Documentation — agent-only, no human docs

**No human-facing docs (DocC, guides, articles) belong in this repo.** Only AI
agents consume this library; `Memory/` is the single source of truth for
system-level context. Do not add a DocC catalog or similar documentation
surface. `///` doc comments in source are the per-symbol documentation — keep
them current.

## Tests & CI — none yet

**There are zero tests.** No test target exists in `Package.swift` and no
`Tests/` directory. Planned work, in rough priority order:

- **Unit tests** for the logic-bearing pieces first: `IMCardStack` gesture math,
  `IMChipGroup`'s `FlowLayout`, `IMCarousel` paging, the avatar hue hash, and
  `IMTokens` resolution.
- **Snapshot tests** via `swift-snapshot-testing` — each component in light/dark
  and key states; the `#Preview` content structs are the ready-made subjects.
- **CI** via GitHub Actions: build package + demo, run the motion-policy grep (above, inline in the workflow — no script files in this repo), and run tests on PRs.

When adding the first test target, remember the iOS-only constraint above: tests
must run on an iOS 26 simulator destination, not the macOS host.

## See also
- `Demo.md` — catalog app structure (Pages/registry) and adding components to it.
- `DemoScenes.md` — the demo's realistic scenes (the motion lint gates their code).
