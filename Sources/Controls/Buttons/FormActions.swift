import SwiftUI

/// The paired action row that closes a form sheet: a primary commit button
/// (`.imPrimary`, disable-aware while the form is incomplete) and — for
/// edit-mode sheets — a destructive secondary beside it (`.imSecondary` with a
/// `.destructive` role tinting its label). Both fill the surface body of a
/// filled button style, so a single `HStack` splits them into equal widths.
///
/// New/create sheets use the primary-only initializer; edit sheets add the
/// destructive title and handler:
///
/// ```swift
/// // Create — Save only, disabled while the title is blank:
/// IMFormActions(primaryTitle: "Save", primaryDisabled: !canSave) { save() }
///
/// // Edit — Delete + Save as equal-width buttons:
/// IMFormActions(
///     destructiveTitle: "Delete",
///     primaryTitle: "Save",
///     primaryDisabled: !canSave,
///     onDestructive: { delete() },
///     onPrimary: { save() }
/// )
/// ```
///
/// The row carries a small (`spacing.sm`) top inset so it sits off the fields
/// above it — drop it straight into a form `VStack` as the last element.
public struct IMFormActions: View {
    private let destructiveTitle: String?
    private let primaryTitle: String
    private let primaryDisabled: Bool
    private let onDestructive: (() -> Void)?
    private let onPrimary: () -> Void

    @Environment(\.imTokens) private var tokens

    /// A primary-only action row — the new/create-sheet case, with no
    /// destructive button.
    public init(
        primaryTitle: String,
        primaryDisabled: Bool = false,
        onPrimary: @escaping () -> Void
    ) {
        self.destructiveTitle = nil
        self.primaryTitle = primaryTitle
        self.primaryDisabled = primaryDisabled
        self.onDestructive = nil
        self.onPrimary = onPrimary
    }

    /// A destructive-plus-primary action row — the edit-sheet case. The
    /// destructive button renders on the leading side with a `.destructive`
    /// role; the primary trails it. Both are equal width.
    public init(
        destructiveTitle: String,
        primaryTitle: String,
        primaryDisabled: Bool = false,
        onDestructive: @escaping () -> Void,
        onPrimary: @escaping () -> Void
    ) {
        self.destructiveTitle = destructiveTitle
        self.primaryTitle = primaryTitle
        self.primaryDisabled = primaryDisabled
        self.onDestructive = onDestructive
        self.onPrimary = onPrimary
    }

    public var body: some View {
        HStack(spacing: tokens.spacing.md) {
            if let destructiveTitle, let onDestructive {
                Button(destructiveTitle, role: .destructive, action: onDestructive)
                    .buttonStyle(.imSecondary)
            }
            Button(primaryTitle, action: onPrimary)
                .buttonStyle(.imPrimary)
                .disabled(primaryDisabled)
        }
        .padding(.top, tokens.spacing.sm)
    }
}

// MARK: - Previews

private struct FormActionsPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            // Create sheet — primary only, disabled while incomplete.
            IMFormActions(primaryTitle: "Save", primaryDisabled: true) {}

            // Edit sheet — destructive Delete beside an enabled Save.
            IMFormActions(
                destructiveTitle: "Delete",
                primaryTitle: "Save",
                onDestructive: {},
                onPrimary: {}
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMFormActions") {
    FormActionsPreviewContent()
}

#Preview("IMFormActions · Dark") {
    FormActionsPreviewContent()
        .preferredColorScheme(.dark)
}
