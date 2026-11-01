import SwiftUI
import UIKit

/// Search input widget — sits flat inside the caller's card, section, or
/// sheet. Adds: leading `magnifyingglass` SF Symbol, a "Cancel" text button
/// that springs in/out alongside focus changes, and the URL-keyboard-style
/// argument defaults that match search-bar conventions (no autocaps, no
/// autocorrect).
///
/// Visual only beyond focus tracking — caller decides what submit/cancel mean
/// via the `onSubmit` / `onCancel` callbacks. The Cancel button also clears
/// `text` when tapped, matching iOS's stock search-bar idiom.
///
/// As with `IMTextField`, VoiceOver names the field by its placeholder,
/// filled or empty, and `.imFocused(_:equals:)` binds its focus.
///
/// Shadows nothing — `IMSearchField` is not in the SwiftUI namespace.
public struct IMSearchField: View {
    @Binding public var text: String
    public let placeholder: String
    public let autofocus: IMTextFieldAutofocus
    public let onSubmit: () -> Void
    public let onCancel: () -> Void

    @State private var isFocused: Bool = false
    @State private var focusToken: Int = 0

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.imFieldFocus) private var focus

    /// Creates a search field. `autofocus` decides whether the field takes
    /// focus on appear and where the caret lands (the same
    /// `IMTextFieldAutofocus` as `IMTextField`); `onSubmit` fires on the
    /// search return key; `onCancel` fires when the Cancel button is tapped
    /// (after the field clears its own text).
    public init(
        text: Binding<String>,
        placeholder: String = "Search",
        autofocus: IMTextFieldAutofocus = .off,
        onSubmit: @escaping () -> Void = {},
        onCancel: @escaping () -> Void = {}
    ) {
        self._text = text
        self.placeholder = placeholder
        self.autofocus = autofocus
        self.onSubmit = onSubmit
        self.onCancel = onCancel
    }

    public var body: some View {
        HStack(spacing: tokens.spacing.sm) {
            fieldRow

            if isFocused {
                Button {
                    text = ""
                    onCancel()
                    // Resign first responder by dismissing the keyboard via
                    // UIResponder. SwiftUI's @FocusState doesn't have a
                    // first-class bridge to a UIViewRepresentable, so we use
                    // the responder chain — matches the stock search-bar idiom.
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil, from: nil, for: nil
                    )
                } label: {
                    Text("Cancel")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                        // 44 pt tall to tap, inside the row's padding.
                        .imMinimumHitArea()
                }
                // Slides in from the trailing edge; a plain fade under
                // Reduce Motion.
                .transition(.imPresentationEdge(.trailing, reduceMotion: reduceMotion))
            }
        }
        // Snap spring through the Reduce-Motion resolver — softened to the
        // gentle `overlayFade` under RM.
        .animation(tokens.motion.resolved(tokens.motion.snapSpring, reduceMotion: reduceMotion), value: isFocused)
        // Shared input row chrome (the row recipe + full-row hit shape).
        .imInputRow()
        // Whole-row tap target focuses the field. The Cancel and clear
        // buttons intercept their own taps; a tap beside Cancel lands while
        // the field is already focused, where re-focusing is a no-op.
        .onTapGesture { focusToken &+= 1 }
    }

    /// The inner search field row: magnifying glass icon, text input, and
    /// optional clear button. No insets of its own — the row recipe on the
    /// outer stack supplies them.
    private var fieldRow: some View {
        HStack(spacing: tokens.spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(IMTheme.Icon.muted)

            // `onFocusChange` mirrors the field's begin/end-editing into the
            // `isFocused` state that springs the Cancel button in and out.
            IMUITextFieldRepresentable(
                text: $text,
                placeholder: placeholder,
                config: IMUITextFieldConfig(
                    autocapitalization: .none,
                    autocorrection: .no,
                    returnKey: .search,
                    resignOnReturn: true
                ),
                autofocus: autofocus,
                focusToken: focusToken,
                focus: focus,
                onFocusChange: { isFocused = $0 },
                onSubmit: onSubmit
            )

            if !text.isEmpty {
                IMInputClearButton(text: $text)
            }
        }
    }

}

// MARK: - Previews

struct SearchFieldPreviewContent: View {
    @Binding var empty: String
    @Binding var filled: String

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Inputs are widgets — the card supplies the surface.
            VStack(spacing: IMTheme.Spacing.md) {
                IMSearchField(text: $empty)
                IMSearchField(text: $filled)
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("SearchField") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "design tokens"
    SearchFieldPreviewContent(empty: $empty, filled: $filled)
}

#Preview("SearchField · Dark") {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "design tokens"
    SearchFieldPreviewContent(empty: $empty, filled: $filled)
        .preferredColorScheme(.dark)
}
