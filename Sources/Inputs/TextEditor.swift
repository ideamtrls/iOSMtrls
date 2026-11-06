import SwiftUI

/// Multiline text input widget — sits flat inside the caller's card, section,
/// or sheet. Wraps SwiftUI's `TextEditor` (the caret-at-0 problem that drove
/// `IMTextField` to UIKit is single-line specific — multiline editing doesn't
/// suffer from it). Adds a placeholder overlay that disappears once text
/// exists, and an auto-grow height between `minHeight` and `maxHeight` —
/// content scrolls past the cap.
///
/// VoiceOver names the editor by its placeholder, filled or empty; with no
/// placeholder, pair it with an `IMFieldLabel`.
public struct IMTextEditor: View {
    /// `TextEditor`'s internal leading inset — the placeholder pads by this
    /// much to sit over the first character.
    private let editorInternalLeadingInset: CGFloat = 5

    /// `TextEditor`'s internal top inset that the placeholder must clear to
    /// line up with the first line of text.
    private let editorInternalTopInset: CGFloat = 8

    /// The editor's vertical breathing room — one source for both the outer
    /// block padding and the inner editor padding, with the placeholder offset
    /// derived from it (`editorVerticalInset + editorInternalTopInset`) so the
    /// placeholder stays coupled to the editor's own inset rather than matching
    /// it by coincidence.
    private var editorVerticalInset: CGFloat { tokens.spacing.sm }

    @Binding public var text: String
    public let placeholder: String
    public let minHeight: CGFloat
    public let maxHeight: CGFloat
    public let autofocus: Bool

    @FocusState private var isFocused: Bool

    @Environment(\.imTokens) private var tokens

    /// Creates a multiline text editor. The editor auto-grows between
    /// `minHeight` and `maxHeight`; content scrolls once the cap is reached.
    /// Set `autofocus: true` to focus the editor and raise the keyboard as soon
    /// as it appears (e.g. a compose sheet).
    nonisolated public init(
        text: Binding<String>,
        placeholder: String = "",
        minHeight: CGFloat = 100,
        maxHeight: CGFloat = 240,
        autofocus: Bool = false
    ) {
        self._text = text
        self.placeholder = placeholder
        self.minHeight = minHeight
        self.maxHeight = maxHeight
        self.autofocus = autofocus
    }

    public var body: some View {
        content
            // Inputs own their interior spacing (canonical wrap is a bare
            // `.imCard()`). Horizontal lands the first character at the row
            // recipe's side inset (`spacing.lg`) once TextEditor's internal
            // leading inset is counted, lining up with the single-line fields
            // and every other row.
            .padding(.horizontal, tokens.spacing.lg - editorInternalLeadingInset)
            .padding(.vertical, editorVerticalInset)
            .contentShape(Rectangle())
            // Tap anywhere — text area, placeholder, or padding — focuses the editor.
            .onTapGesture { isFocused = true }
            // Defer a runloop tick so the editor is installed in its window
            // before becoming first responder — an immediate focus is ignored.
            .onAppear {
                if autofocus {
                    Task { @MainActor in isFocused = true }
                }
            }
    }

    private var content: some View {
        ZStack(alignment: .topLeading) {
            // The height comes from an invisible copy of the text laid out with
            // TextEditor's own insets, clamped to `minHeight...maxHeight`, and
            // the editor fills it. A TextEditor sizes to its proposal, not its
            // text, so in a scroll view (no height proposed) it would sit at
            // `minHeight` and scroll its text instead of growing.
            sizingText
                .padding(.vertical, editorVerticalInset)
                .frame(minHeight: minHeight, maxHeight: maxHeight, alignment: .top)
                .overlay {
                    TextEditor(text: $text)
                        // SwiftUI's TextEditor draws its own background — clear it so
                        // the surface fill underneath shows through.
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .font(.body)
                        .foregroundStyle(IMTheme.Text.primary)
                        .padding(.vertical, editorVerticalInset)
                        .focused($isFocused)
                        // Named by its placeholder, filled or empty, like the text fields.
                        .imNamed(placeholder)
                }

            if text.isEmpty && !placeholder.isEmpty {
                Text(placeholder)
                    .font(.body)
                    .foregroundStyle(IMTheme.Icon.muted)
                    // TextEditor adds an internal 5pt leading inset that the
                    // placeholder needs to clear.
                    .padding(.horizontal, editorInternalLeadingInset)
                    // Derived from the editor's own vertical inset so the
                    // placeholder's first line tracks the editor's first line:
                    // editor top = editorVerticalInset + [TextEditor's intrinsic
                    // top]; the placeholder adds editorInternalTopInset to model
                    // that intrinsic top explicitly.
                    .padding(.vertical, editorVerticalInset + editorInternalTopInset)
                    .allowsHitTesting(false)
                    // The editor's label already says it: one element, not two.
                    .accessibilityHidden(true)
            }
        }
    }

    /// The text as the editor lays it out — the same font, wrapped inside
    /// TextEditor's internal insets — drawn invisibly to size the editor. The
    /// trailing space keeps a final empty line (after a return) counted.
    private var sizingText: some View {
        Text(text + " ")
            .font(.body)
            .padding(.horizontal, editorInternalLeadingInset)
            .padding(.vertical, editorInternalTopInset)
            .frame(maxWidth: .infinity, alignment: .leading)
            .hidden()
            .accessibilityHidden(true)
    }

}

private extension View {
    /// Names the view for VoiceOver; an empty `label` adds none.
    @ViewBuilder
    func imNamed(_ label: String) -> some View {
        if label.isEmpty { self } else { accessibilityLabel(label) }
    }
}

// MARK: - Previews

struct TextEditorPreviewContent: View {
    @Binding var empty: String
    @Binding var filled: String

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Inputs are widgets — the card supplies the surface.
            VStack(spacing: IMTheme.Spacing.md) {
                IMTextEditor(text: $empty, placeholder: "Add a description…")
                IMTextEditor(text: $filled, placeholder: "Add a description…")
                IMTextEditor(text: $empty, placeholder: "Compact min-height", minHeight: 60)
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("TextEditor") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "Multiline content grows the editor between its min and max heights, then scrolls past the cap."
    TextEditorPreviewContent(empty: $empty, filled: $filled)
}

#Preview("TextEditor · Dark") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "Multiline content grows the editor between its min and max heights, then scrolls past the cap."
    TextEditorPreviewContent(empty: $empty, filled: $filled)
        .preferredColorScheme(.dark)
}
