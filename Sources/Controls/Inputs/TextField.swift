import SwiftUI
import UIKit

/// Single-line input widget — sits flat inside the caller's card, section, or
/// sheet. Wraps a `UITextField` (not SwiftUI's `TextField`) so the caret can
/// land at the *start* of pre-filled text on first appearance — SwiftUI's
/// `TextField` always parks it at the end with no public override.
///
/// Focus is opt-in via `autofocus:`. The default (false) lets the field sit
/// quietly until the user taps it — important when several fields or other
/// controls share the screen. Set `autofocus: true` for the URL-editor-sheet
/// pattern where the field should grab focus immediately on appear.
/// `caretAtStart` only takes effect when `autofocus` is also true.
public struct IMTextField: View {
    @Binding public var text: String
    public let placeholder: String
    public let keyboard: UIKeyboardType
    public let autocapitalization: UITextAutocapitalizationType
    public let autocorrection: UITextAutocorrectionType
    public let returnKey: UIReturnKeyType
    public let autofocus: Bool
    public let caretAtStart: Bool
    public let onSubmit: () -> Void

    /// Creates a text field. Keyboard knobs (`keyboard`, `autocapitalization`,
    /// `autocorrection`, `returnKey`) map straight onto the underlying
    /// `UITextField`; `onSubmit` fires when the return key is tapped.
    public init(
        text: Binding<String>,
        placeholder: String,
        keyboard: UIKeyboardType = .default,
        autocapitalization: UITextAutocapitalizationType = .sentences,
        autocorrection: UITextAutocorrectionType = .default,
        returnKey: UIReturnKeyType = .default,
        autofocus: Bool = false,
        caretAtStart: Bool = false,
        onSubmit: @escaping () -> Void = {}
    ) {
        self._text = text
        self.placeholder = placeholder
        self.keyboard = keyboard
        self.autocapitalization = autocapitalization
        self.autocorrection = autocorrection
        self.returnKey = returnKey
        self.autofocus = autofocus
        self.caretAtStart = caretAtStart
        self.onSubmit = onSubmit
    }

    /// Bumped on every outer-row tap. `IMUITextFieldRepresentable` watches this
    /// and calls `becomeFirstResponder()` whenever the token changes, so taps
    /// in the surrounding padding (not just on the text itself) put focus on
    /// the field.
    @State private var focusToken: Int = 0

    @Environment(\.imTokens) private var tokens

    public var body: some View {
        row
            .imInputRow()
            // Whole-row tap target — tap anywhere in the row to focus
            // the field, not just the text itself. The Button inside `row`
            // intercepts its own taps so clearing still works without also
            // re-focusing.
            .onTapGesture { focusToken &+= 1 }
    }

    private var row: some View {
        HStack(spacing: tokens.spacing.sm) {
            IMUITextFieldRepresentable(
                text: $text,
                placeholder: placeholder,
                config: IMUITextFieldConfig(
                    keyboard: keyboard,
                    autocapitalization: autocapitalization,
                    autocorrection: autocorrection,
                    returnKey: returnKey
                    // resignOnReturn defaults to false: Return submits but keeps
                    // the keyboard up so multi-field forms can advance.
                ),
                autofocus: autofocus,
                caretAtStart: caretAtStart,
                focusToken: focusToken,
                onSubmit: onSubmit
            )
            .padding(.vertical, tokens.spacing.md)

            if !text.isEmpty {
                IMInputClearButton(text: $text)
            }
        }
    }

}

// MARK: - Previews

private struct TextFieldPreviewContent: View {
    @Binding var empty: String
    @Binding var filled: String

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Inputs are widgets — the card supplies the surface.
            VStack(spacing: IMTheme.Spacing.md) {
                IMTextField(text: $empty, placeholder: "Empty · with clear button")
                IMTextField(text: $filled, placeholder: "Title")
                IMTextField(
                    text: $empty,
                    placeholder: "https://example.com",
                    keyboard: .URL,
                    autocapitalization: .none,
                    autocorrection: .no,
                    returnKey: .go
                )
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("TextField") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "Quarterly planning notes"
    TextFieldPreviewContent(empty: $empty, filled: $filled)
}

#Preview("TextField · Dark") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "Quarterly planning notes"
    TextFieldPreviewContent(empty: $empty, filled: $filled)
        .preferredColorScheme(.dark)
}
