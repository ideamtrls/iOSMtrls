import SwiftUI
import UIKit

/// Shared helpers for the three `UITextField` bridges that back `IMTextField`,
/// `IMSecureField`, and `IMSearchField`. Wrapping `UITextField` (rather than
/// SwiftUI's `TextField`) lets these primitives put the caret at position 0
/// on first appearance and respond to outer-row tap-to-focus — neither of
/// which SwiftUI exposes on its native primitive. Keeping the shared bits in
/// one place means the three inputs stay in visual lockstep.
@MainActor
enum IMTextFieldBridge {
    /// Height contributed for an empty field whose intrinsic content size has
    /// not resolved yet — roughly one line of `.body` text.
    private static let emptyFieldFallbackHeight: CGFloat = 24

    /// Applies the baseline configuration. Caller fills in kind-specific knobs
    /// (keyboard type, return key, secure entry, etc.) afterward.
    static func configure(
        _ tf: UITextField,
        text: String,
        placeholder: String
    ) {
        tf.placeholder = placeholder
        tf.accessibilityLabel = accessibilityLabel(text: text, placeholder: placeholder)
        tf.text = text
        tf.font = .preferredFont(forTextStyle: .body)
        tf.adjustsFontForContentSizeCategory = true
        tf.textColor = .label
        tf.smartQuotesType = .no
        tf.smartDashesType = .no
        tf.clearButtonMode = .never  // SwiftUI renders our × button
        // Without these, a long string blows the field past the HStack edge.
        tf.setContentHuggingPriority(.defaultLow, for: .horizontal)
        tf.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }

    /// The field's VoiceOver label: its placeholder once it holds text, so a
    /// filled field is named by its purpose ("Email, ada@example.com"), not
    /// by its text alone. An empty field takes none: UIKit already reports
    /// the placeholder as its value, and a label would repeat it.
    static func accessibilityLabel(text: String, placeholder: String) -> String? {
        text.isEmpty ? nil : placeholder
    }

    /// Applies an `IMTextFieldAutofocus` on first appearance: `.off` does
    /// nothing; otherwise the field becomes first responder, and
    /// `.caretAtStart` then pins the caret at position 0. The async hop is
    /// needed because selecting before becoming first responder is silently
    /// ignored — UIKit needs a runloop tick to finish installing the field in
    /// its window.
    static func scheduleAutofocus(_ tf: UITextField, _ autofocus: IMTextFieldAutofocus) {
        guard autofocus != .off else { return }
        Task { @MainActor in
            tf.becomeFirstResponder()
            if autofocus == .caretAtStart {
                let start = tf.beginningOfDocument
                tf.selectedTextRange = tf.textRange(from: start, to: start)
            }
        }
    }

    /// Bumps focus when the outer view's `focusToken` increments. Comparing
    /// against the coordinator's stored `lastToken` keeps the first
    /// `updateUIView` after appearance from force-focusing.
    static func applyFocusToken(
        _ tf: UITextField,
        newToken: Int,
        lastToken: inout Int
    ) {
        guard newToken != lastToken else { return }
        lastToken = newToken
        requestFocus(tf)
    }

    /// Applies an `.imFocused` binding when it changes, the way
    /// `applyFocusToken` applies a row tap: the binding coming to name the
    /// field focuses it, and the binding clearing while the field is focused
    /// resigns it. Acting only on a change from `lastFocused` (the
    /// coordinator's) leaves a field the user focused some other way alone.
    /// The binding moving to another field leaves this one to that field's
    /// `becomeFirstResponder()`, so the keyboard stays up between them. A
    /// binding that already names the field when it appears focuses it.
    ///
    /// A request doesn't record `lastFocused`: the field does, when it
    /// begins editing. A request that didn't take (the field not yet in its
    /// window) is made again by the next update. The deferred change checks
    /// the binding again, so one that has moved on in between wins.
    static func applyFocusBinding(
        _ tf: UITextField,
        _ focus: IMFieldFocus?,
        lastFocused: inout Bool
    ) {
        guard let focus, focus.isFocused != lastFocused else { return }
        if focus.isFocused {
            guard !tf.isFirstResponder else { return }
            Task { @MainActor in
                guard focus.namesField() else { return }
                tf.becomeFirstResponder()
            }
        } else {
            lastFocused = false
            if focus.isCleared, tf.isFirstResponder {
                Task { @MainActor in
                    guard focus.namesNoField() else { return }
                    tf.resignFirstResponder()
                }
            }
        }
    }

    /// Makes `tf` first responder on the next main-actor turn: the change
    /// reports back through the delegate (`onFocusChange`, the focus binding),
    /// which writes SwiftUI state, so it can't run inside `updateUIView`.
    private static func requestFocus(_ tf: UITextField) {
        guard !tf.isFirstResponder else { return }
        Task { @MainActor in tf.becomeFirstResponder() }
    }

    /// Take the proposal's width as-is; contribute the field's intrinsic
    /// content height, with a fallback for empty fields.
    static func sizeThatFits(
        proposal: ProposedViewSize,
        uiView: UITextField
    ) -> CGSize? {
        let height = uiView.intrinsicContentSize.height
        return CGSize(
            width: proposal.width ?? 0,
            height: height > 0 ? height : emptyFieldFallbackHeight
        )
    }
}

/// Row chrome shared by the text input primitives: the row recipe
/// (`.imRowPadding()` — 16 sides, 22 top/bottom), so an input's
/// first character sits at the same inset as every other row's text, plus a
/// full-row `contentShape` so taps anywhere in the row reach the focus
/// gesture. Inputs own ALL of their interior spacing, so the canonical wrap
/// is a bare `.imCard()` (no `padding:`). They still carry no surface of
/// their own: no fill, no shadow — the caller's card, section, or sheet
/// supplies that.
private struct IMInputRow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .imRowPadding()
            .contentShape(Rectangle())
    }
}

extension View {
    /// Apply the shared text input row treatment. Used by `IMTextField`,
    /// `IMSecureField`, and `IMSearchField`.
    func imInputRow() -> some View {
        modifier(IMInputRow())
    }
}

/// The trailing `×` clear button shared by the text input primitives — clears
/// the bound text, muted glyph, "Clear" spoken label. Call sites keep the
/// `if !text.isEmpty { … }` gate so it appears only when there's text to clear.
struct IMInputClearButton: View {
    @Binding var text: String

    var body: some View {
        Button {
            text = ""
        } label: {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(IMTheme.Icon.muted)
                // A 44 × 44 pt hit area around the small glyph, inside the
                // row's padding.
                .imMinimumHitArea()
        }
        .accessibilityLabel("Clear")
    }
}

// MARK: - Unified UITextField representable

/// Per-field `UITextField` knobs the three input primitives set differently —
/// keyboard/return/capitalization/correction, secure entry, content type, and
/// whether Return resigns first responder. Bundled into one value so a single
/// `IMUITextFieldRepresentable` can back all three inputs.
struct IMUITextFieldConfig {
    var keyboard: UIKeyboardType = .default
    var autocapitalization: UITextAutocapitalizationType = .sentences
    var autocorrection: UITextAutocorrectionType = .default
    var returnKey: UIReturnKeyType = .default
    var isSecure: Bool = false
    var textContentType: UITextContentType? = nil
    /// `true` for Secure/Search (Return dismisses the keyboard); `false` for
    /// `IMTextField` (Return submits but keeps the keyboard up — see the
    /// coordinator's `textFieldShouldReturn`).
    var resignOnReturn: Bool = false
}

/// The single `UITextField` bridge behind `IMTextField`, `IMSecureField`, and
/// `IMSearchField`. Wrapping `UITextField` (rather than SwiftUI's `TextField`)
/// pins the caret at position 0 on first appearance and answers outer-row
/// tap-to-focus — neither exposed on SwiftUI's native primitive. The three
/// public views keep their own distinct SwiftUI chrome (eye toggle, Cancel
/// button, magnifier) and differ only in the `config` they pass and whether
/// they supply `onFocusChange`; all three forward their public
/// `IMTextFieldAutofocus` and their `.imFocused` binding straight through.
/// Shared plumbing (`configure`, `scheduleAutofocus`, `applyFocusToken`,
/// `applyFocusBinding`, `sizeThatFits`) lives in `IMTextFieldBridge`.
struct IMUITextFieldRepresentable: UIViewRepresentable {
    @Binding var text: String
    let placeholder: String
    let config: IMUITextFieldConfig
    /// Whether the field focuses on appear and where the caret lands — applied
    /// once, in `makeUIView`, via `IMTextFieldBridge.scheduleAutofocus`.
    let autofocus: IMTextFieldAutofocus
    let focusToken: Int
    /// The field's `.imFocused` binding (`\.imFieldFocus`), or `nil` without
    /// one. Applied on every `updateUIView` through
    /// `IMTextFieldBridge.applyFocusBinding`; begin/end editing writes it back.
    var focus: IMFieldFocus? = nil
    /// Search supplies this to mirror begin/end editing into its `isFocused`
    /// state (drives the Cancel button); `nil` for the other two inputs.
    var onFocusChange: ((Bool) -> Void)? = nil
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self, initialFocusToken: focusToken) }

    func makeUIView(context: Context) -> UITextField {
        let tf = UITextField()
        IMTextFieldBridge.configure(tf, text: text, placeholder: placeholder)
        syncKeyboardTraits(tf)
        tf.isSecureTextEntry = config.isSecure
        tf.delegate = context.coordinator
        tf.addTarget(
            context.coordinator,
            action: #selector(Coordinator.editingChanged(_:)),
            for: .editingChanged
        )
        IMTextFieldBridge.scheduleAutofocus(tf, autofocus)
        return tf
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        // Fresh closures/config every pass, so a caller's `onSubmit` capturing
        // plain values (and `resignOnReturn`) never goes stale.
        context.coordinator.parent = self
        if uiView.text != text { uiView.text = text }
        if (uiView.placeholder ?? "") != placeholder { uiView.placeholder = placeholder }
        let accessibilityLabel = IMTextFieldBridge.accessibilityLabel(text: text, placeholder: placeholder)
        if uiView.accessibilityLabel != accessibilityLabel { uiView.accessibilityLabel = accessibilityLabel }
        // A live keyboard doesn't pick up trait changes until it reloads.
        if syncKeyboardTraits(uiView), uiView.isFirstResponder {
            uiView.reloadInputViews()
        }
        // Toggling isSecureTextEntry mid-edit can desync the caret on iOS; pin
        // it back to the end of the current text after the change so reveal
        // doesn't visibly jump. The mismatch guard makes this idempotent — and
        // a no-op for the non-secure fields, whose `config.isSecure` stays
        // false and so never differs from `uiView.isSecureTextEntry`.
        if uiView.isSecureTextEntry != config.isSecure {
            uiView.isSecureTextEntry = config.isSecure
            if uiView.isFirstResponder {
                let end = uiView.endOfDocument
                uiView.selectedTextRange = uiView.textRange(from: end, to: end)
            }
        }
        IMTextFieldBridge.applyFocusToken(
            uiView,
            newToken: focusToken,
            lastToken: &context.coordinator.lastFocusToken
        )
        IMTextFieldBridge.applyFocusBinding(
            uiView,
            focus,
            lastFocused: &context.coordinator.lastBoundFocus
        )
    }

    /// SwiftUI releases the coordinator — the field's delegate — as it
    /// removes the field, before UIKit resigns it, so a focused field being
    /// removed never reports ending editing. Release its focus binding here
    /// instead, deferred the same way.
    static func dismantleUIView(_ uiView: UITextField, coordinator: Coordinator) {
        guard uiView.isFirstResponder else { return }
        coordinator.releaseFocus(of: uiView)
    }

    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: UITextField,
        context: Context
    ) -> CGSize? {
        IMTextFieldBridge.sizeThatFits(proposal: proposal, uiView: uiView)
    }

    /// Writes each keyboard-affecting `config` knob that differs from the
    /// field — never an unchanged one — and reports whether any changed.
    @discardableResult
    private func syncKeyboardTraits(_ tf: UITextField) -> Bool {
        var changed = false
        if tf.keyboardType != config.keyboard {
            tf.keyboardType = config.keyboard
            changed = true
        }
        if tf.autocorrectionType != config.autocorrection {
            tf.autocorrectionType = config.autocorrection
            changed = true
        }
        if tf.autocapitalizationType != config.autocapitalization {
            tf.autocapitalizationType = config.autocapitalization
            changed = true
        }
        if tf.returnKeyType != config.returnKey {
            tf.returnKeyType = config.returnKey
            changed = true
        }
        if tf.textContentType != config.textContentType {
            tf.textContentType = config.textContentType
            changed = true
        }
        return changed
    }

    @MainActor
    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: IMUITextFieldRepresentable
        var lastFocusToken: Int
        /// Whether the `.imFocused` binding names this field as far as the
        /// field knows: what the last `updateUIView` saw, or what the field
        /// itself last wrote. The bridge acts only when the binding differs
        /// from it, so the field's own writes never read as requests.
        var lastBoundFocus = false

        init(_ parent: IMUITextFieldRepresentable, initialFocusToken: Int) {
            self.parent = parent
            self.lastFocusToken = initialFocusToken
        }

        @objc func editingChanged(_ sender: UITextField) {
            parent.text = sender.text ?? ""
        }

        // Focus tracking — only Search wires `onFocusChange`, and only a
        // field with `.imFocused` has a `focus`; without either, these are
        // no-ops.
        func textFieldDidBeginEditing(_ textField: UITextField) {
            notifyFocusChange(true)
            guard let focus = parent.focus else { return }
            lastBoundFocus = true
            focus.editingChanged(true)
        }

        func textFieldDidEndEditing(_ textField: UITextField) {
            notifyFocusChange(false)
            releaseFocus(of: textField)
        }

        /// Reports focus to `onFocusChange` one main-actor turn later, the
        /// deferral the binding writes use: a field removed during a SwiftUI
        /// update stops editing inside it, where a state write isn't allowed.
        /// Turns run in order, so a begin and end keep their order.
        private func notifyFocusChange(_ isFocused: Bool) {
            guard parent.onFocusChange != nil else { return }
            Task { @MainActor [weak self] in self?.parent.onFocusChange?(isFocused) }
        }

        /// Clears the `.imFocused` binding for a field that stopped editing —
        /// one main-actor turn later, never at once: a field removed by a
        /// sheet or an `if` stops editing during a SwiftUI update, where a
        /// state write isn't allowed. Beginning editing writes at once, so by
        /// the time this runs a handoff has already moved the binding to the
        /// next field and the still-names-this-field check leaves it alone; a
        /// field that began editing again in between keeps it. Until it runs,
        /// `lastBoundFocus` stays `true`, so an update that still sees the
        /// binding naming this field doesn't focus it again.
        func releaseFocus(of textField: UITextField) {
            guard let focus = parent.focus else { return }
            Task { @MainActor [weak self, weak textField] in
                guard textField?.isFirstResponder != true else { return }
                self?.lastBoundFocus = false
                focus.editingChanged(false)
            }
        }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            parent.onSubmit()
            if parent.config.resignOnReturn {
                textField.resignFirstResponder()
            }
            // Otherwise the keyboard stays up intentionally: for `IMTextField`,
            // Return means "submit without dismissing" so a multi-field form
            // can advance to the next field without the keyboard flickering.
            return true
        }
    }
}
