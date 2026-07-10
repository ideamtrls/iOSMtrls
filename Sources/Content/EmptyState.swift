import SwiftUI

/// Themed wrapper around iOS 17+ `ContentUnavailableView`. Renders a centered
/// icon + title + optional description, with two action affordances:
///
/// - **`action:` init** — supply a single `Action` value; the button is
///   rendered with `.buttonStyle(.imPrimary)` automatically.
/// - **`actions:` init** — supply an arbitrary `@ViewBuilder` block of action
///   buttons. Button styles are **not** forced to `.imPrimary`; the caller
///   chooses the treatment, mirroring `ContentUnavailableView`'s own `actions`
///   slot.
///
/// Composing on `ContentUnavailableView` keeps the system accessibility story
/// (large icon, dynamic type, VoiceOver focus order) and adds the iOSMtrls
/// action affordance on top.
public struct IMEmptyState<Actions: View>: View {
    /// Single call-to-action for the `action:` convenience init — title,
    /// optional SF Symbol, and the closure to run on tap.
    public struct Action: Sendable {
        /// Button title.
        public let title: String
        /// Optional SF Symbol rendered before the title.
        public let systemImage: String?
        /// Closure invoked when the button is tapped. Main-actor isolated — it
        /// only ever runs from the empty state's button, so callers can touch
        /// their view state directly.
        public let perform: @MainActor () -> Void

        /// Creates an action for the empty state's primary button.
        public init(title: String, systemImage: String? = nil, perform: @MainActor @escaping () -> Void) {
            self.title = title
            self.systemImage = systemImage
            self.perform = perform
        }
    }

    /// Headline shown under the icon.
    public let title: String
    /// SF Symbol rendered large above the title.
    public let systemImage: String
    /// Optional supporting copy below the title.
    public let description: String?
    /// Action buttons rendered beneath the unavailable-content block.
    @ViewBuilder public let actions: Actions

    @Environment(\.imTokens) private var tokens

    /// Creates an empty state with a `@ViewBuilder` actions slot. Buttons
    /// supplied by the caller are **not** forced into `.imPrimary` — the
    /// caller owns their style, matching `ContentUnavailableView`'s own
    /// `actions` slot convention.
    public init(
        title: String,
        systemImage: String,
        description: String? = nil,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
        self.actions = actions()
    }

    public var body: some View {
        // Feed the buttons into `ContentUnavailableView`'s own `actions:` slot
        // so the system owns their layout, spacing, and VoiceOver ordering
        // rather than a sibling VStack approximating it.
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            if let description {
                Text(description)
            }
        } actions: {
            actions
        }
        .padding(.vertical, tokens.spacing.xl)
    }
}

// MARK: - Action-based convenience

extension IMEmptyState where Actions == AnyView {
    /// Creates an empty state with an optional single `Action`. The action
    /// button is rendered with `.buttonStyle(.imPrimary)` automatically. Use
    /// this for the common one-button case; use the `actions:` init when the
    /// empty state needs multiple buttons or caller-chosen styles.
    public init(
        title: String,
        systemImage: String,
        description: String? = nil,
        action: Action? = nil
    ) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
        if let action {
            self.actions = AnyView(
                Button {
                    action.perform()
                } label: {
                    HStack {
                        if let img = action.systemImage {
                            Image(systemName: img)
                        }
                        Text(action.title)
                    }
                }
                .buttonStyle(.imPrimary)
                .fixedSize(horizontal: true, vertical: false)
            )
        } else {
            self.actions = AnyView(EmptyView())
        }
    }
}

// MARK: - Previews

private struct EmptyStatePreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // With a primary action.
            IMEmptyState(
                title: "No Results",
                systemImage: "magnifyingglass",
                description: "Try a different search term.",
                action: .init(title: "Clear Search", systemImage: "xmark") {}
            )

            IMDivider()

            // Without an action.
            IMEmptyState(
                title: "Nothing Saved",
                systemImage: "tray",
                description: "Items you save will appear here."
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMEmptyState") {
    EmptyStatePreviewContent()
}

#Preview("IMEmptyState · Dark") {
    EmptyStatePreviewContent()
        .preferredColorScheme(.dark)
}
