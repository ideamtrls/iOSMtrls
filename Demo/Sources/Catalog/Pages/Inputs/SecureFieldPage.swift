import SwiftUI
import iOSMtrls

struct SecureFieldPage: View {
    static let entry = ComponentEntry(
        id: "secureField",
        category: .inputs,
        title: "Secure Field",
        summary: "Password input with a show/hide toggle",
        systemImage: "lock.rectangle",
        keywords: ["IMSecureField", "SecureField", "password", "reveal", "eye", "secure entry"],
        related: ["textField", "fieldLabel", "accountScene"]
    ) { SecureFieldPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewField()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewField()
                .imCard()
        } playground: {
            SecureFieldPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair {
                    FlatField()
                } card: {
                    CardField()
                }
            }

            ExampleGroup("Variants") {
                Example("Custom placeholder") {
                    PinField()
                }
                Example("Without the reveal button") {
                    NoRevealField()
                }
            }

            ExampleGroup("Composition") {
                Example("Sign-in form") {
                    SignInForm()
                }
                Example("Confirm a new password") {
                    NewPasswordForm()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("text", type: "Binding<String>", "The password being edited. The field writes every keystroke back."),
        .init("placeholder", type: "String", default: "\"Password\"", "Hint shown while the field is empty. Also how VoiceOver names the field, filled or empty."),
        .init(
            "autofocus", type: "IMTextFieldAutofocus", default: ".off",
            "`.off` waits for a tap. `.caretAtEnd` focuses on appear and raises the keyboard; `.caretAtStart` does too, with the caret before any pre-filled text. The same type `IMTextField` takes."
        ),
        .init(
            "showRevealButton", type: "Bool", default: "true",
            "`true` shows an eye button that flips dots and letters in place. `false` shows the clear button instead while there is text."
        ),
        .init(
            "onSubmit", type: "() -> Void", default: "{}",
            "Runs when the return key (labeled Done) is tapped. The keyboard closes."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("A secure text field. Filled, it reads its placeholder as its name, then the masked text; empty, it reads the placeholder. The eye button is spoken as “Show password” or “Hide password” to match what a tap will do; without it, the clear button is spoken as “Clear”."),
        .dynamicType("Text uses the body style and scales with text size. The row keeps 22 pt above and below the text and grows with it."),
        .touchTarget("The whole row focuses the field when tapped. The eye and clear buttons take taps across 44 × 44 pt around their glyphs, reaching into the row's padding."),
        .reduceMotion("No motion."),
    ]
}

private func signIn() {}

private struct PreviewField: View {
    @State private var password = ""

    var body: some View {
        IMSecureField(text: $password)
    }
}

// example: Flat
private struct FlatField: View {
    @State private var password = ""

    var body: some View {
        IMSecureField(text: $password)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Card
private struct CardField: View {
    @State private var password = ""

    var body: some View {
        IMSecureField(text: $password)
            .imCard()
    }
}
// end example

// example: Custom placeholder
private struct PinField: View {
    @State private var passcode = ""

    var body: some View {
        IMSecureField(text: $passcode, placeholder: "Passcode")
            .imCard()
    }
}
// end example

// example: Without the reveal button
private struct NoRevealField: View {
    @State private var password = "hunter2"

    var body: some View {
        IMSecureField(text: $password, showRevealButton: false)
            .imCard()
    }
}
// end example

// example: Sign-in form
private struct SignInForm: View {
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            VStack(spacing: 0) {
                IMTextField(
                    text: $email,
                    placeholder: "Email",
                    keyboard: .emailAddress,
                    autocapitalization: .none,
                    returnKey: .next
                )
                .autocorrectionDisabled()
                IMDivider(inset: IMTheme.Spacing.lg)
                IMSecureField(text: $password, onSubmit: signIn)
            }
            .imCard()
            Button("Sign In", action: signIn)
                .buttonStyle(.imPrimary)
                .disabled(email.isEmpty || password.isEmpty)
        }
    }
}
// end example

// example: Confirm a new password
private struct NewPasswordForm: View {
    @State private var password = ""
    @State private var confirmation = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            VStack(spacing: 0) {
                IMSecureField(text: $password, placeholder: "New password")
                IMDivider(inset: IMTheme.Spacing.lg)
                IMSecureField(text: $confirmation, placeholder: "Confirm password")
            }
            .imCard()
            if !confirmation.isEmpty && confirmation != password {
                Text("Passwords don't match")
                    .font(.footnote)
                    .foregroundStyle(IMTheme.Semantic.destructive)
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}
// end example

/// Placeholder and reveal button, live.
private struct SecureFieldPlayground: View {
    @State private var text = ""
    @State private var placeholder = "Password"
    @State private var showsReveal = true

    var body: some View {
        Playground {
            IMSecureField(text: $text, placeholder: placeholder, showRevealButton: showsReveal)
                .imCard()
        } controls: {
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Placeholder")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $placeholder, placeholder: "Placeholder text", autocapitalization: .words)
            }
            Toggle("Reveal button", isOn: $showsReveal)
                .toggleStyle(.imRow)
        } code: {
            "IMSecureField("
            "    text: $password,"
            if showsReveal {
                "    placeholder: \(placeholder.swiftLiteral)"
            } else {
                "    placeholder: \(placeholder.swiftLiteral),"
                "    showRevealButton: false"
            }
            ")"
            ".imCard()"
        }
    }
}
