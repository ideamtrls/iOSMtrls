import SwiftUI
import iOSMtrls

struct MotionPage: View {
    static let entry = ComponentEntry(
        id: "motion",
        category: .foundations,
        title: "Motion",
        summary: "Shared springs, fades, and Reduce Motion",
        systemImage: "waveform.path",
        keywords: ["IMTheme.Motion", "IMTokens.Motion", "snapSpring", "presentSpring", "modalSpring", "overlayFade", "pressFade", "selectionFade", "dismissThreshold", "imInstantSwitch", "imCrossfade", "Reduce Motion", "animation", "resolved", "resolvedOrNil"],
        related: ["theming", "tabs", "toast", "carousel", "chipGroup", "sheet"]
    ) { MotionPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .fullBleed) {
            MotionTokenTable()
                .foundationsStrip()
        } examples: {
            ExampleGroup("Springs") {
                Example("snapSpring: tabs underline") {
                    SnapSpringDemo()
                }
                Example("presentSpring: toast") {
                    PresentSpringDemo()
                }
                Example("modalSpring: carousel paging") {
                    ModalSpringDemo()
                }
            }

            ExampleGroup("Fades") {
                Example("selectionFade: chip selection") {
                    SelectionFadeDemo()
                }
                Example("pressFade: button press") {
                    // example: pressFade: button press
                    Button("Press and hold", action: save)
                        .buttonStyle(.imPrimary)
                    // end example
                }
                Example("overlayFade: crossfade") {
                    CrossfadeDemo()
                }
            }

            ExampleGroup("Primitives") {
                Example("Instant switch") {
                    InstantSwitchDemo()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("tokens.motion.snapSpring", type: "Animation", default: ".spring(response: 0.32, dampingFraction: 0.86)", "Settle and commit: tabs underline, a partial drag returning home, search-field focus, swipe rows, alerts."),
        .init("tokens.motion.presentSpring", type: "Animation", default: ".spring(response: 0.35, dampingFraction: 0.85)", "A transient surface entering or leaving: banner and toast."),
        .init("tokens.motion.modalSpring", type: "Animation", default: ".spring(response: 0.42, dampingFraction: 0.86)", "Surfaces that travel far: sheet slide-in, carousel paging, and the page indicator that follows it."),
        .init("tokens.motion.overlayFade", type: "Animation", default: ".easeInOut(duration: 0.18)", "Full-screen layers (actions and loading overlays), `.imCrossfade`, and the Reduce Motion fallback for springs."),
        .init("tokens.motion.pressFade", type: "Animation", default: ".easeOut(duration: 0.12)", "Press feedback on button styles and glyph buttons."),
        .init("tokens.motion.selectionFade", type: "Animation", default: ".easeInOut(duration: 0.15)", "Selecting or deselecting a chip."),
        .init("tokens.motion.dismissThreshold", type: "CGFloat", default: "60", "Drag distance that commits a dismiss for sheets and the actions overlay."),
        .init("tokens.motion.dismissThresholdCompact", type: "CGFloat", default: "30", "The same for edge-anchored banners and toasts, which have less travel."),
        .init("resolved(_:reduceMotion:)", type: "(Animation, Bool) -> Animation", "Returns the full spring, or `overlayFade` under Reduce Motion. For custom components that should still animate, gently."),
        .init("resolvedOrNil(_:reduceMotion:)", type: "(Animation, Bool) -> Animation?", "Returns the full spring, or `nil` under Reduce Motion, for motion that should simply snap."),
        .init("imInstantSwitch(_:)", type: "() -> Void", "Runs the state change with animations disabled, so a scene's root content swaps like a tab bar."),
        .init(".imCrossfade(value:)", type: "some Hashable", "Crossfades the view whenever `value` changes, using `overlayFade`; instant under Reduce Motion."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes any motion token for a subtree. Animations are `Equatable`, not `Hashable`, so `IMTokens` is too."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Motion isn't announced. Overlays that appear (toast, banner, alert) are the ones to confirm VoiceOver users can reach."),
        .dynamicType("Not affected."),
        .reduceMotion("With Reduce Motion on, `resolved` swaps a spring for the gentle `overlayFade`, so sheets, banners, toasts, carousels, and the search field's Cancel still settle but without bounce or travel; the chip selection fade routes through it too. `resolvedOrNil` drops the animation: the tabs underline and `.imCrossfade` snap. Press and overlay fades are already short eases and don't change. Live drag tracking follows the finger as usual."),
    ]
}

// Stand-in for your own action.
private func save() {}

// MARK: - Token table

/// Each token, its value, and what uses it, plus the live Reduce Motion state.
private struct MotionTokenTable: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let rows: [(name: String, value: String, users: String)] = [
        ("snapSpring", "spring 0.32 / 0.86", "Tabs underline, search focus, drag return, swipe rows, alert"),
        ("presentSpring", "spring 0.35 / 0.85", "Banner, toast"),
        ("modalSpring", "spring 0.42 / 0.86", "Sheet, carousel, page indicator"),
        ("overlayFade", "ease 0.18 s", "Actions and loading overlays, crossfade"),
        ("pressFade", "ease-out 0.12 s", "Button styles, icon and card buttons"),
        ("selectionFade", "ease 0.15 s", "Chip group"),
        ("dismissThreshold", "60 pt", "Sheet, actions overlay"),
        ("dismissThresholdCompact", "30 pt", "Banner, toast"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            ForEach(rows, id: \.name) { row in
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(row.name)
                            .font(.subheadline.monospaced().weight(.semibold))
                            .foregroundStyle(IMTheme.Text.primary)
                        Spacer(minLength: IMTheme.Spacing.sm)
                        Text(row.value)
                            .font(.caption.monospaced())
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    Text(row.users)
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                .accessibilityElement(children: .combine)
            }
            IMDivider()
            Label(
                reduceMotion ? "Reduce Motion is on: springs soften to a fade" : "Reduce Motion is off: full springs",
                systemImage: "figure.walk.motion"
            )
            .font(.footnote.weight(.medium))
            .foregroundStyle(IMTheme.Text.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Replays

// example: snapSpring: tabs underline
private struct SnapSpringDemo: View {
    @State private var selection = "posts"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMTabs(selection: $selection) {
                IMTab(id: "posts", label: "Posts") {
                    Text("Posts").frame(maxWidth: .infinity, minHeight: 56)
                }
                IMTab(id: "replies", label: "Replies") {
                    Text("Replies").frame(maxWidth: .infinity, minHeight: 56)
                }
            }
            .frame(height: 100)
            .imCard()

            Button("Replay") {
                selection = selection == "posts" ? "replies" : "posts"
            }
            .buttonStyle(.imSecondary)
        }
    }
}
// end example

// example: presentSpring: toast
private struct PresentSpringDemo: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Replay") {
            toast = IMToast.Item(text: "Copied to clipboard", systemImage: "doc.on.doc")
        }
        .buttonStyle(.imSecondary)
        .imToast(item: $toast)
    }
}
// end example

// example: modalSpring: carousel paging
private struct ModalSpringDemo: View {
    struct Story: Identifiable {
        let id: Int
        let title: String
    }

    private let stories = [
        Story(id: 1, title: "Morning Light"),
        Story(id: 2, title: "Harbor Walk"),
        Story(id: 3, title: "Night Market"),
    ]
    @State private var index = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCarousel(stories, currentIndex: $index) { story in
                Text(story.title)
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 88)
                    .imCard()
            }
            .frame(height: 120)

            IMPageIndicator(count: stories.count, currentIndex: index)
                .frame(maxWidth: .infinity)
                .imCard(padding: .imBlock)

            Button("Replay") {
                index = (index + 1) % stories.count
            }
            .buttonStyle(.imSecondary)
        }
    }
}
// end example

// example: selectionFade: chip selection
private struct SelectionFadeDemo: View {
    struct Genre: Identifiable {
        let id: String
        var label: String { id }
    }

    private let genres = ["Jazz", "Folk", "Ambient", "Soul"].map(Genre.init)
    @State private var selection: Set<String> = ["Jazz"]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMChipGroup(genres, label: \.label, selection: $selection)

            Button("Replay") {
                selection = selection.contains("Jazz") ? ["Folk", "Soul"] : ["Jazz"]
            }
            .buttonStyle(.imSecondary)
        }
    }
}
// end example

// example: overlayFade: crossfade
private struct CrossfadeDemo: View {
    @State private var isSignedIn = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Group {
                if isSignedIn {
                    Label("Welcome back, Ada", systemImage: "person.crop.circle.badge.checkmark")
                } else {
                    Label("Sign in to continue", systemImage: "person.crop.circle")
                }
            }
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 56)
            .imCrossfade(value: isSignedIn)
            .imCard()

            Button("Replay") {
                isSignedIn.toggle()
            }
            .buttonStyle(.imSecondary)
        }
    }
}
// end example

// example: Instant switch
private struct InstantSwitchDemo: View {
    @State private var showsSettings = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Group {
                if showsSettings {
                    Label("Settings", systemImage: "gearshape")
                } else {
                    Label("Home", systemImage: "house")
                }
            }
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 56)
            .imCard()

            Button("Switch Root") {
                imInstantSwitch { showsSettings.toggle() }
            }
            .buttonStyle(.imSecondary)
        }
    }
}
// end example
