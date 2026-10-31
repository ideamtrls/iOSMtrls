import SwiftUI
import iOSMtrls

/// A titled group of examples ("Variants", "Sizes", "States", …) — one
/// `IMSectionHeader` over its examples.
struct ExampleGroup<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        PageSection(title) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                content
            }
        }
    }
}

/// One live example and the exact code that renders it.
///
/// The `title` is also the id of the example's code region in the same page
/// file — the lines between `// example: <title>` and `// end example`.
/// Usually the region sits inside the content closure itself:
///
/// ```swift
/// Example("Primary") {
///     // example: Primary
///     Button("Save", action: save)
///         .buttonStyle(.imPrimary)
///     // end example
/// }
/// ```
///
/// Stateful examples render a small example view instead, and the region
/// wraps that view's declaration. The code sits behind a "Code" disclosure,
/// collapsed by default.
///
/// `layout` decides how the live content sits in the frame (`StageLayout`):
/// padded by default, `.fullBleed` for flat strips that run edge to edge,
/// `.fill` for content that is itself a small screen.
struct Example<Content: View>: View {
    let title: String
    let layout: StageLayout
    let code: String
    let content: Content

    @State private var showsCode = LaunchOptions.showsCode

    init(
        _ title: String,
        layout: StageLayout = .padded,
        file: String = #filePath,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.layout = layout
        self.code = SourceRegions.code(title, in: file)
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)

            VStack(spacing: 0) {
                content
                    .staged(
                        layout,
                        horizontal: IMTheme.Spacing.lg,
                        vertical: IMTheme.Spacing.xl,
                        clip: UnevenRoundedRectangle(
                            topLeadingRadius: IMTheme.Radius.lg,
                            topTrailingRadius: IMTheme.Radius.lg,
                            style: .continuous
                        )
                    )
                    .environment(\.catalogTarget, title)

                IMDivider()

                DisclosureGroup(isExpanded: $showsCode) {
                    CodeBlock(code)
                } label: {
                    Label("Code", systemImage: "chevron.left.forwardslash.chevron.right")
                        .font(.subheadline.weight(.medium))
                }
                .disclosureGroupStyle(.imCard)
                // The example frame is the surface; the disclosure contributes
                // only its header row and its animated reveal.
                .imSurfaceStyle(.flat)
                .background(
                    IMTheme.Surface.primary,
                    in: UnevenRoundedRectangle(
                        bottomLeadingRadius: IMTheme.Radius.lg,
                        bottomTrailingRadius: IMTheme.Radius.lg,
                        style: .continuous
                    )
                )
            }
            .stageFrame()
        }
        .id(title.lowercased())
    }
}

/// How a stage — the Preview, the Playground's preview, an example's live
/// area — lays out its content inside the hairline frame.
enum StageLayout: Sendable {
    /// Centered, padded on every side. Surfaces (buttons, cards) float on the
    /// page substrate the way an app places them.
    case padded
    /// No horizontal padding: a flat strip (a bare field row, an action grid
    /// with its own side insets) runs edge to edge of the frame, the way it
    /// spans a screen. Vertical padding stays.
    case fullBleed
    /// No padding: content that is itself a small screen (a floating action
    /// hub's scene, an action grid's area) fills the frame and is clipped to
    /// it, so the frame is the screen's edge rather than a box around a box.
    case fill
}

/// The canvas a component renders on: the page substrate, framed by a
/// hairline. Components sit exactly where an app would put them — surfaces
/// float on the page, widgets inside the container their example gives them.
struct Stage<Content: View>: View {
    let layout: StageLayout
    let content: Content

    init(_ layout: StageLayout = .padded, @ViewBuilder content: () -> Content) {
        self.layout = layout
        self.content = content()
    }

    var body: some View {
        content
            .staged(
                layout,
                horizontal: IMTheme.Spacing.xl,
                vertical: IMTheme.Spacing.xl,
                clip: RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
            )
            .stageFrame()
    }
}

/// A page section: inset `IMSectionHeader` over inset content, the same
/// header placement `IMSection` uses. Ids itself with its lowercased title
/// so `-catalogScrollTo` can find it, and names itself as the
/// `-catalogPresent` target of the demos inside it (examples override that
/// with their own titles).
struct PageSection<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader(title)
            content
                .environment(\.catalogTarget, title.lowercased())
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .id(title.lowercased())
    }
}

extension View {
    /// The separator hairline around stages and examples. Nothing is clipped
    /// (except `.fill` stages), so component shadows fall naturally onto the
    /// page.
    func stageFrame() -> some View {
        imHairline(
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous),
            color: IMTheme.separator
        )
    }

    /// Lays out stage content per `layout`: full width, padded by
    /// `horizontal`/`vertical` (`.padded`), vertically only (`.fullBleed`),
    /// or not at all and clipped to `clip` (`.fill`).
    @ViewBuilder
    fileprivate func staged(
        _ layout: StageLayout,
        horizontal: CGFloat,
        vertical: CGFloat,
        clip: some Shape
    ) -> some View {
        switch layout {
        case .padded:
            frame(maxWidth: .infinity)
                .padding(.horizontal, horizontal)
                .padding(.vertical, vertical)
        case .fullBleed:
            frame(maxWidth: .infinity)
                .padding(.vertical, vertical)
        case .fill:
            frame(maxWidth: .infinity)
                .clipShape(clip)
        }
    }
}

extension EnvironmentValues {
    /// What `-catalogPresent` matches for the demos in this subtree: the
    /// enclosing example's title, else the enclosing section's lowercased
    /// title (`preview`, `playground`, a group).
    @Entry var catalogTarget = ""
}
