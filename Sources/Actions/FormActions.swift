import SwiftUI

/// The paired action row that closes a form sheet: a primary commit button
/// styled `.imPrimary` and — for edit-mode sheets — a destructive secondary
/// beside it, styled `.imSecondary`. Both fill the surface body of a filled
/// button style, so a single `HStack` splits them into equal widths, with the
/// destructive button leading and the primary trailing. Their surfaces follow
/// the app's surface setting (`IMTokens.surfaceFill`), as every filled
/// button's does: solid in a solid app; in a frosted app frosted on the page,
/// and tinted on frost (on a sheet); solid under Reduce Transparency.
///
/// You supply ordinary `Button`s and the row owns their arrangement and
/// styling. Each button keeps its own state, so disable one exactly as you
/// would any button: `.disabled(!canSave)` on Save leaves Delete live, while
/// `.disabled(_:)` on the whole row disables both. Give the destructive button
/// `role: .destructive` — the role tints its label.
///
/// ```swift
/// // Create — Save only, disabled while the title is blank:
/// IMFormActions {
///     Button("Save") { save() }
///         .disabled(!canSave)
/// }
///
/// // Edit — Delete + Save as equal-width buttons:
/// IMFormActions {
///     Button("Save") { save() }
///         .disabled(!canSave)
/// } destructive: {
///     Button("Delete", role: .destructive) { delete() }
/// }
/// ```
///
/// The row carries a small (`spacing.sm`) top inset so it sits off the fields
/// above it — drop it straight into a form `VStack` as the last element.
public struct IMFormActions<Primary: View, Destructive: View>: View {
    private let primary: Primary
    private let destructive: Destructive?
    private let elevation: IMElevation

    @Environment(\.imTokens) private var tokens

    /// A destructive-plus-primary action row — the edit-sheet case. The
    /// `destructive` button (a `Button(role: .destructive)`) renders on the
    /// leading side; the `primary` commit button trails it. Both are equal
    /// width. `elevation` sets both buttons' shadow (`.none` for flat buttons).
    public init(
        elevation: IMElevation = .low,
        @ViewBuilder primary: () -> Primary,
        @ViewBuilder destructive: () -> Destructive
    ) {
        self.primary = primary()
        self.destructive = destructive()
        self.elevation = elevation
    }

    public var body: some View {
        HStack(spacing: tokens.spacing.md) {
            if let destructive {
                destructive
                    .buttonStyle(.imSecondary(elevation: elevation))
            }
            primary
                .buttonStyle(.imPrimary(elevation: elevation))
        }
        .padding(.top, tokens.spacing.sm)
    }
}

extension IMFormActions where Destructive == EmptyView {
    /// A primary-only action row — the new/create-sheet case, with no
    /// destructive button. The single `primary` commit button spans the row.
    /// `elevation` sets the button's shadow (`.none` for a flat button).
    public init(
        elevation: IMElevation = .low,
        @ViewBuilder primary: () -> Primary
    ) {
        self.primary = primary()
        self.destructive = nil
        self.elevation = elevation
    }
}

// MARK: - Previews

struct FormActionsPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            // Create sheet — primary only, disabled while incomplete.
            IMFormActions {
                Button("Save") {}
                    .disabled(true)
            }

            // Edit sheet — destructive Delete beside an enabled Save.
            IMFormActions {
                Button("Save") {}
            } destructive: {
                Button("Delete", role: .destructive) {}
            }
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
