import SwiftUI

/// A micro-label placed above an input that can't label itself — a plain
/// `IMTextField`, `IMTextEditor`, or `IMSegmentedControl` in a form. Once such a
/// field is filled its placeholder is gone, so a standing label keeps it
/// identifiable.
///
/// Renders in `IMSectionHeader` typography, leading-aligned across the full
/// width, with horizontal padding equal to the row recipe's side inset
/// (`tokens.spacing.lg`) — the inset every input takes — so the label's first
/// glyph sits directly above the field's first character and tracks it
/// automatically if spacing is re-tuned via `.imTokens`.
///
/// ```swift
/// VStack(alignment: .leading, spacing: tokens.spacing.xs) {
///     IMFieldLabel("Title")
///     IMTextField(text: $draft.title, placeholder: "Title")
/// }
/// ```
public struct IMFieldLabel: View {
    private let text: String

    @Environment(\.imTokens) private var tokens

    /// Creates a field label from a string title.
    nonisolated public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        IMSectionHeader(text)
            // A field label names one input; it isn't a heading, so it stays
            // out of VoiceOver's headings rotor.
            .accessibilityRemoveTraits(.isHeader)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, tokens.spacing.lg)
    }
}

// MARK: - Previews

struct FieldLabelPreviewContent: View {
    @State private var title = ""
    @State private var note = "A filled field keeps its label."

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Title")
                IMTextField(text: $title, placeholder: "Title")
            }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Notes")
                IMTextField(text: $note, placeholder: "Notes")
            }
        }
        .padding(.vertical, IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMFieldLabel") {
    FieldLabelPreviewContent()
}

#Preview("IMFieldLabel · Dark") {
    FieldLabelPreviewContent()
        .preferredColorScheme(.dark)
}
