import SwiftUI

/// Themed wrapper around iOS 17+ `ContentUnavailableView`. Renders a centered
/// icon + title + optional description, in the same three shapes as
/// `ContentUnavailableView`'s own initializers:
///
/// - **No actions** — `IMEmptyState("No Results", systemImage: "magnifyingglass")`.
/// - **`action:` init** — supply a single `IMEmptyState.Action`; the button is
///   rendered with `.buttonStyle(.imPrimary)` automatically.
/// - **`actions:` init** — supply an arbitrary `@ViewBuilder` block of action
///   buttons. Button styles are **not** forced to `.imPrimary`; the caller
///   chooses the treatment, mirroring `ContentUnavailableView`'s own `actions`
///   slot.
///
/// Composing on `ContentUnavailableView` keeps the system accessibility story
/// (large icon, dynamic type, VoiceOver focus order) and adds the iOSMtrls
/// action affordance on top. Its text takes `IMTheme.Text.primary` and
/// `.secondary`, so an empty state on frost or on art reads there with no
/// variant: on art it takes the art's colors.
public struct IMEmptyState<Actions: View>: View {
    /// Single call-to-action for the `action:` convenience init. Short
    /// spelling of `IMEmptyStateAction`, which lives top-level because a
    /// nested type of a generic can't be named without its type argument.
    public typealias Action = IMEmptyStateAction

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
    ///
    /// - Parameters:
    ///   - title: Headline shown under the icon.
    ///   - systemImage: SF Symbol rendered large above the title.
    ///   - description: Optional supporting copy below the title.
    ///   - actions: The action buttons rendered beneath the block.
    public init(
        _ title: String,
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
        // The system view draws its title in the primary style and its glyph
        // and description in the secondary, so both follow what the empty
        // state sits on: the page, frost, or art in its tone.
        .foregroundStyle(IMTheme.Text.primary, IMTheme.Text.secondary)
        .padding(.vertical, tokens.spacing.xl)
    }
}

// MARK: - No-action convenience

extension IMEmptyState where Actions == EmptyView {
    /// Creates an empty state with no action — icon, title, and optional
    /// description only. Mirrors `ContentUnavailableView(_:systemImage:description:)`.
    ///
    /// - Parameters:
    ///   - title: Headline shown under the icon.
    ///   - systemImage: SF Symbol rendered large above the title.
    ///   - description: Optional supporting copy below the title.
    public init(
        _ title: String,
        systemImage: String,
        description: String? = nil
    ) {
        self.init(title, systemImage: systemImage, description: description) {
            EmptyView()
        }
    }
}

// MARK: - Action-based convenience

/// Single call-to-action for `IMEmptyState`'s `action:` init — title,
/// optional SF Symbol, and the closure to run on tap. Usually spelled
/// `IMEmptyState.Action` (or `.init(…)` in argument position).
public struct IMEmptyStateAction: Sendable {
    /// Button title.
    public let title: String
    /// Optional SF Symbol rendered before the title.
    public let systemImage: String?
    /// Closure invoked when the button is tapped. Main-actor isolated — it
    /// only ever runs from the empty state's button, so callers can touch
    /// their view state directly.
    public let action: @MainActor () -> Void

    /// Creates an action for the empty state's primary button. Mirrors
    /// `Button(_:systemImage:action:)`, so the closure reads as a trailing
    /// closure at the call site.
    ///
    /// - Parameters:
    ///   - title: Button title.
    ///   - systemImage: Optional SF Symbol rendered before the title.
    ///   - action: Called when the button is tapped.
    public init(title: String, systemImage: String? = nil, action: @MainActor @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }
}

/// The `.imPrimary` button the `action:` init renders for its
/// `IMEmptyStateAction`. Public only so that init's constraint can name it —
/// it has no public initializer; reach for
/// `IMEmptyState(_:systemImage:description:action:)`, which builds it.
public struct IMEmptyStateActionButton: View {
    /// The action whose title, glyph, and closure the button renders.
    let action: IMEmptyStateAction

    /// Not for direct construction — `IMEmptyState`'s `action:` init builds it.
    init(_ action: IMEmptyStateAction) {
        self.action = action
    }

    public var body: some View {
        Button {
            action.action()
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
    }
}

extension IMEmptyState where Actions == IMEmptyStateActionButton {
    /// Creates an empty state with a single `Action`. The action button is
    /// rendered with `.buttonStyle(.imPrimary)` automatically. Use this for
    /// the common one-button case; use the `actions:` init when the empty
    /// state needs multiple buttons or caller-chosen styles.
    ///
    /// - Parameters:
    ///   - title: Headline shown under the icon.
    ///   - systemImage: SF Symbol rendered large above the title.
    ///   - description: Optional supporting copy below the title.
    ///   - action: The call-to-action rendered as an `.imPrimary` button.
    public init(
        _ title: String,
        systemImage: String,
        description: String? = nil,
        action: Action
    ) {
        self.init(title, systemImage: systemImage, description: description) {
            IMEmptyStateActionButton(action)
        }
    }
}

// MARK: - Previews

struct EmptyStatePreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // With a primary action.
            IMEmptyState(
                "No Results",
                systemImage: "magnifyingglass",
                description: "Try a different search term.",
                action: .init(title: "Clear Search", systemImage: "xmark") {}
            )

            IMDivider()

            // Without an action.
            IMEmptyState(
                "Nothing Saved",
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
