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
struct Example<Content: View>: View {
    let title: String
    let code: String
    let content: Content

    @State private var showsCode = LaunchOptions.showsCode

    init(
        _ title: String,
        file: String = #filePath,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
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
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .padding(.vertical, IMTheme.Spacing.xl)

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
        .id(title)
    }
}

/// The canvas a component renders on: the page substrate, framed by a
/// hairline. Components sit exactly where an app would put them — surfaces
/// float on the page, widgets inside the container their example gives them.
struct Stage<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity)
            .padding(IMTheme.Spacing.xl)
            .stageFrame()
    }
}

/// A page section: inset `IMSectionHeader` over inset content, the same
/// header placement `IMSection` uses. Ids itself with its lowercased title
/// so `-catalogScrollTo` can find it.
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
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .id(title.lowercased())
    }
}

extension View {
    /// The separator hairline around stages and examples. Nothing is clipped,
    /// so component shadows fall naturally onto the page.
    func stageFrame() -> some View {
        imHairline(
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous),
            color: IMTheme.separator
        )
    }
}
