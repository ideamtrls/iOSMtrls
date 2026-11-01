import SwiftUI
import UIKit

/// Single-line input widget — sits flat inside the caller's card, section, or
/// sheet. Wraps a `UITextField` (not SwiftUI's `TextField`) so the caret can
/// land at the *start* of pre-filled text on first appearance — SwiftUI's
/// `TextField` always parks it at the end with no public override.
///
/// VoiceOver names the field by its placeholder, filled or empty: an empty
/// field reads its placeholder, and a filled one reads it as the label
/// before the text ("Email, ada@example.com"). Write placeholders that name
/// the field.
///
/// Focus is opt-in via `autofocus:`. The default (`.off`) lets the field sit
/// quietly until the user taps it — important when several fields or other
/// controls share the screen. Pass `.caretAtEnd` or `.caretAtStart` to grab
/// focus immediately on appear; `.caretAtStart` is the URL-editor-sheet
/// pattern. To move focus from code — Return advancing a form to its next
/// field — bind it with `.imFocused(_:equals:)`, this field's counterpart to
/// SwiftUI's `.focused(_:equals:)`.
///
/// Autocorrection follows SwiftUI's `.autocorrectionDisabled(_:)` modifier,
/// read from the environment exactly as a stock `TextField` reads it. The
/// keyboard type, autocapitalization, and return key are init parameters
/// instead: SwiftUI's `.keyboardType(_:)`, `.textInputAutocapitalization(_:)`,
/// and `.submitLabel(_:)` publish no readable environment value, so the
/// UIKit bridge can't honor them.
///
/// ```swift
/// IMTextField(
///     text: $email,
///     placeholder: "Email",
///     keyboard: .emailAddress,
///     autocapitalization: .none,
///     returnKey: .next
/// )
/// .autocorrectionDisabled()
/// ```
public struct IMTextField: View {
    @Binding public var text: String
    public let placeholder: String
    public let keyboard: UIKeyboardType
    public let autocapitalization: UITextAutocapitalizationType
    public let returnKey: UIReturnKeyType
    public let autofocus: Autofocus
    public let onSubmit: () -> Void

    /// Creates a text field. `keyboard`, `autocapitalization`, and `returnKey`
    /// map straight onto the underlying `UITextField`; `autofocus` decides
    /// whether the field takes focus on appear and where the caret lands;
    /// `onSubmit` fires when the return key is tapped.
    public init(
        text: Binding<String>,
        placeholder: String,
        keyboard: UIKeyboardType = .default,
        autocapitalization: UITextAutocapitalizationType = .sentences,
        returnKey: UIReturnKeyType = .default,
        autofocus: Autofocus = .off,
        onSubmit: @escaping () -> Void = {}
    ) {
        self._text = text
        self.placeholder = placeholder
        self.keyboard = keyboard
        self.autocapitalization = autocapitalization
        self.returnKey = returnKey
        self.autofocus = autofocus
        self.onSubmit = onSubmit
    }

    /// Bumped on every outer-row tap. `IMUITextFieldRepresentable` watches this
    /// and calls `becomeFirstResponder()` whenever the token changes, so taps
    /// in the surrounding padding (not just on the text itself) put focus on
    /// the field.
    @State private var focusToken: Int = 0

    @Environment(\.imTokens) private var tokens
    @Environment(\.autocorrectionDisabled) private var autocorrectionDisabled
    @Environment(\.imFieldFocus) private var focus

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
                    autocorrection: autocorrectionDisabled ? .no : .default,
                    returnKey: returnKey
                    // resignOnReturn defaults to false: Return submits but keeps
                    // the keyboard up so multi-field forms can advance.
                ),
                autofocus: autofocus,
                focusToken: focusToken,
                focus: focus,
                onSubmit: onSubmit
            )

            if !text.isEmpty {
                IMInputClearButton(text: $text)
            }
        }
    }

}

// MARK: - Autofocus

/// Whether a single-line text input — `IMTextField`, `IMSecureField`, or
/// `IMSearchField` — takes focus as it appears, and where the caret lands in
/// pre-filled text when it does. One value rather than two `Bool`s, so "caret
/// at start without focus" — which has no effect — can't be written. All three
/// fields take this one type and hand it to the shared UIKit bridge.
public enum IMTextFieldAutofocus: Sendable, Hashable {
    /// Sits quietly until the user taps it. The default, so several fields
    /// can share a screen without fighting over the keyboard.
    case off
    /// Focuses on appear with the caret at the end of any pre-filled text.
    case caretAtEnd
    /// Focuses on appear with the caret at the start of pre-filled text —
    /// the URL-editor-sheet pattern, where the start of the value is what
    /// the user came to read or edit.
    case caretAtStart
}

extension IMTextField {
    /// The field's autofocus behavior — `IMTextFieldAutofocus`, shared with
    /// `IMSecureField` and `IMSearchField`.
    public typealias Autofocus = IMTextFieldAutofocus
}

// MARK: - Previews

struct TextFieldPreviewContent: View {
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
                    returnKey: .go
                )
                .autocorrectionDisabled()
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
