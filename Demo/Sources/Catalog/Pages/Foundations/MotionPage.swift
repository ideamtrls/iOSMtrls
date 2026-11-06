import SwiftUI
import iOSMtrls

struct MotionPage: View {
    static let entry = ComponentEntry(
        id: "motion",
        category: .foundations,
        title: "Motion",
        summary: "Shared springs, fades, and Reduce Motion",
        systemImage: "waveform.path",
        keywords: ["IMTheme.Motion", "IMTokens.Motion", "snapSpring", "presentSpring", "modalSpring", "overlayFade", "pressFade", "selectionFade", "dismissThreshold", "imInstantSwitch", "imCrossfade", "Reduce Motion", "animation", "resolved", "resolvedOrNil"]
    ) { MotionPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            MotionTokenTable()
        } loaded: {
            MotionPanel()
        }
    }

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
        FoundationsRowTable {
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
            Label(
                reduceMotion ? "Reduce Motion is on: springs soften to a fade" : "Reduce Motion is off: full springs",
                systemImage: "figure.walk.motion"
            )
            .font(.footnote.weight(.medium))
            .foregroundStyle(IMTheme.Text.secondary)
        }
    }
}

// MARK: - Replays

/// One panel of library components, each Replay restaging their motion:
/// the tabs underline (`snapSpring`), the crossfading sign-in row
/// (`overlayFade`), and the chip selection (`selectionFade`); the carousel
/// and its page indicator (`modalSpring`); the press (`pressFade`) and the
/// toast (`presentSpring`).
private struct MotionPanel: View {
    struct Story: Identifiable {
        let id: Int
        let title: String
    }

    struct Genre: Identifiable {
        let id: String
        var label: String { id }
    }

    private let stories = [
        Story(id: 1, title: "Morning Light"),
        Story(id: 2, title: "Harbor Walk"),
        Story(id: 3, title: "Night Market"),
    ]
    private let genres = ["Jazz", "Folk", "Ambient", "Soul"].map(Genre.init)

    @State private var tab = "posts"
    @State private var isSignedIn = false
    @State private var selectedGenres: Set<String> = ["Jazz"]
    @State private var storyIndex = 0
    @State private var toast: IMToast.Item?

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                IMTabs(selection: $tab) {
                    IMTab(id: "posts", label: "Posts") {
                        Text("Posts").frame(maxWidth: .infinity, minHeight: 56)
                    }
                    IMTab(id: "replies", label: "Replies") {
                        Text("Replies").frame(maxWidth: .infinity, minHeight: 56)
                    }
                }
                IMDivider(inset: IMTheme.Spacing.lg)
                Group {
                    if isSignedIn {
                        Label("Welcome back, Ada", systemImage: "person.crop.circle.badge.checkmark")
                    } else {
                        Label("Sign in to continue", systemImage: "person.crop.circle")
                    }
                }
                .font(.headline)
                .imRowPadding()
                .imCrossfade(value: isSignedIn)
                IMDivider(inset: IMTheme.Spacing.lg)
                IMChipGroup(genres, label: \.label, selection: $selectedGenres)
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .imCard()

            Button("Replay") {
                tab = tab == "posts" ? "replies" : "posts"
                isSignedIn.toggle()
                selectedGenres = selectedGenres.contains("Jazz") ? ["Folk", "Soul"] : ["Jazz"]
            }
            .buttonStyle(.imSecondary)

            IMCarousel(stories, currentIndex: $storyIndex) { story in
                Text(story.title)
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 88)
                    .imCard()
            }
            .frame(height: 120)

            IMPageIndicator(count: stories.count, currentIndex: storyIndex)
                .frame(maxWidth: .infinity)

            Button("Replay") {
                storyIndex = (storyIndex + 1) % stories.count
            }
            .buttonStyle(.imSecondary)

            HStack(spacing: IMTheme.Spacing.md) {
                Button("Press and hold", action: save)
                    .buttonStyle(.imPrimary)
                Button("Replay") {
                    toast = IMToast.Item(text: "Copied to clipboard", systemImage: "doc.on.doc")
                }
                .buttonStyle(.imSecondary)
            }
        }
        // Room under the buttons for the toast to land in, rather than on
        // them: the pill (about 40 pt) over its `spacing.xl` bottom inset,
        // with a gap above.
        .padding(.bottom, 88)
        // On the panel, not the button, so the toast has the demo's width.
        .imToast(item: $toast)
    }
}
