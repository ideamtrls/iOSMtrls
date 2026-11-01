import SwiftUI

extension View {
    /// Ties a text field's focus to `focus`, the way SwiftUI's
    /// `.focused(_:equals:)` ties a native control's — for `IMTextField`,
    /// `IMSecureField`, and `IMSearchField`, whose UIKit text field SwiftUI's
    /// focus state can't reach.
    ///
    /// Setting `focus` to `value` makes the field first responder, and
    /// setting it to `nil` while the field is focused dismisses the keyboard.
    /// The field writes back what the user does: beginning editing sets
    /// `focus` to `value`, and ending editing sets it to `nil` while it still
    /// equals `value`. Give each field in a form its own value of one binding
    /// so Return can move to the next field:
    ///
    /// ```swift
    /// enum Field { case name, email }
    /// @State private var focus: Field?
    ///
    /// IMTextField(text: $name, placeholder: "Full name", returnKey: .next) {
    ///     focus = .email
    /// }
    /// .imFocused($focus, equals: .name)
    ///
    /// IMTextField(text: $email, placeholder: "Email", returnKey: .done) {
    ///     focus = nil
    /// }
    /// .imFocused($focus, equals: .email)
    /// ```
    ///
    /// Apply it to the field itself. A field without it focuses only when
    /// tapped or through its `autofocus`. `IMTextEditor` is a SwiftUI
    /// `TextEditor`, so it takes SwiftUI's own `.focused(_:equals:)`.
    ///
    /// - Parameters:
    ///   - focus: The focused field's value, or `nil` when none of the bound
    ///     fields is focused.
    ///   - value: The value that names this field.
    public func imFocused<Value: Hashable>(_ focus: Binding<Value?>, equals value: Value) -> some View {
        modifier(IMFocusedModifier(focus: focus, value: value))
    }
}

/// Hands the field below one value of a focus binding through the
/// environment, where the bridged text fields read it.
private struct IMFocusedModifier<Value: Hashable>: ViewModifier {
    let focus: Binding<Value?>
    let value: Value

    func body(content: Content) -> some View {
        content.environment(\.imFieldFocus, IMFieldFocus(focus, equals: value))
    }
}

/// A bridged text field's `.imFocused` binding, with its value type erased so
/// the field can read it from the environment. `IMUITextFieldRepresentable`
/// applies it: it focuses or resigns the `UITextField` as the binding changes,
/// and reports the field's editing back through `editingChanged(_:)`.
struct IMFieldFocus {
    /// The binding names this field.
    let isFocused: Bool
    /// The binding names no field, so a focused field resigns.
    let isCleared: Bool
    /// Whether the binding names this field right now — read live, unlike
    /// `isFocused`, which is what it named when this value was made. A
    /// deferred focus change checks it so a binding that has since moved on
    /// isn't overridden.
    let namesField: () -> Bool
    /// Whether the binding names no field right now (read live).
    let namesNoField: () -> Bool
    private let write: (_ isEditing: Bool) -> Void

    init<Value: Hashable>(_ focus: Binding<Value?>, equals value: Value) {
        let current = focus.wrappedValue
        isFocused = current == value
        isCleared = current == nil
        namesField = { focus.wrappedValue == value }
        namesNoField = { focus.wrappedValue == nil }
        write = { isEditing in
            if isEditing {
                if focus.wrappedValue != value { focus.wrappedValue = value }
            } else if focus.wrappedValue == value {
                focus.wrappedValue = nil
            }
        }
    }

    /// Writes the field's editing into the binding: beginning names this
    /// field; ending clears the binding only while it still names this field,
    /// so a field handing focus to the next one doesn't clear the next one's
    /// value.
    func editingChanged(_ isEditing: Bool) {
        write(isEditing)
    }
}

extension EnvironmentValues {
    /// The `.imFocused` binding the bridged text field below applies, if any.
    @Entry var imFieldFocus: IMFieldFocus? = nil
}
