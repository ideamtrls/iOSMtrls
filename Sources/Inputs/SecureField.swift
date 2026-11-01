import SwiftUI
import UIKit

/// Single-line password input widget — sits flat inside the caller's card,
/// section, or sheet. Same UIViewRepresentable wrapping as `IMTextField` so
/// the caret-at-0 / autofocus / × clear behavior carries over identically,
/// with `isSecureTextEntry = true` configured on the underlying `UITextField`.
/// Adds an optional trailing eye button that toggles secure entry on/off so
/// users can verify what they typed before submitting.
///
/// As with `IMTextField`, VoiceOver names the field by its placeholder,
/// filled or empty, and `.imFocused(_:equals:)` binds its focus.
///
/// The design system's counterpart to SwiftUI's `SecureField`.
public struct IMSecureField: View {
    @Binding public var text: String
    public let placeholder: String
    public let autofocus: IMTextFieldAutofocus
    public let showRevealButton: Bool
    public let onSubmit: () -> Void

    @State private var isRevealed: Bool = false
    @State private var focusToken: Int = 0

    @Environment(\.imTokens) private var tokens
    @Environment(\.imFieldFocus) private var focus

    /// Creates a secure field. `autofocus` decides whether the field takes
    /// focus on appear and where the caret lands (the same
    /// `IMTextFieldAutofocus` as `IMTextField`). `showRevealButton` swaps the
    /// trailing affordance: `true` shows the eye toggle, `false` falls back to
    /// the × clear button when text exists.
    public init(
        text: Binding<String>,
        placeholder: String = "Password",
        autofocus: IMTextFieldAutofocus = .off,
        showRevealButton: Bool = true,
        onSubmit: @escaping () -> Void = {}
    ) {
        self._text = text
        self.placeholder = placeholder
        self.autofocus = autofocus
        self.showRevealButton = showRevealButton
        self.onSubmit = onSubmit
    }

    public var body: some View {
        row
            .imInputRow()
            .onTapGesture { focusToken &+= 1 }
    }

    private var row: some View {
        HStack(spacing: tokens.spacing.sm) {
            // `isSecure: !isRevealed` re-renders on the eye toggle; the shared
            // representable re-pins the caret to the end when secure entry
            // flips mid-edit (see `IMUITextFieldRepresentable.updateUIView`).
            IMUITextFieldRepresentable(
                text: $text,
                placeholder: placeholder,
                config: IMUITextFieldConfig(
                    autocapitalization: .none,
                    autocorrection: .no,
                    returnKey: .done,
                    isSecure: !isRevealed,
                    textContentType: .password,
                    resignOnReturn: true
                ),
                autofocus: autofocus,
                focusToken: focusToken,
                focus: focus,
                onSubmit: onSubmit
            )

            if showRevealButton {
                Button {
                    isRevealed.toggle()
                } label: {
                    Image(systemName: isRevealed ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(IMTheme.Icon.muted)
                        // A 44 × 44 pt hit area around the small glyph,
                        // inside the row's padding.
                        .imMinimumHitArea()
                }
                .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
            } else if !text.isEmpty {
                IMInputClearButton(text: $text)
            }
        }
    }

}

// MARK: - Previews

struct SecureFieldPreviewContent: View {
    @Binding var empty: String
    @Binding var filled: String

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Inputs are widgets — the card supplies the surface.
            VStack(spacing: IMTheme.Spacing.md) {
                IMSecureField(text: $empty)
                IMSecureField(text: $filled)
                IMSecureField(text: $filled, showRevealButton: false)
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("SecureField") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "hunter2hunter2"
    SecureFieldPreviewContent(empty: $empty, filled: $filled)
}

#Preview("SecureField · Dark") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "hunter2hunter2"
    SecureFieldPreviewContent(empty: $empty, filled: $filled)
        .preferredColorScheme(.dark)
}
