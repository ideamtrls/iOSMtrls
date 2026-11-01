import SwiftUI
import iOSMtrls

struct TextFieldPage: View {
    static let entry = ComponentEntry(
        id: "textField",
        category: .inputs,
        title: "Text Field",
        summary: "Single-line input with a clear button",
        systemImage: "character.cursor.ibeam",
        keywords: ["IMTextField", "TextField", "input", "keyboard", "autofocus", "caret", "autocorrectionDisabled", "clear", "imFocused", "focus", "next field"],
        related: ["fieldLabel", "secureField", "searchField", "textEditor", "accountScene"]
    ) { TextFieldPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewField()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewField()
                .imCard()
        } playground: {
            TextFieldPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair {
                    FlatField()
                } card: {
                    CardField()
                }
            }

            ExampleGroup("Keyboards") {
                Example("Email address") {
                    EmailField()
                }
                Example("Numbers") {
                    PhoneField()
                }
                Example("Web address") {
                    WebsiteField()
                }
            }

            ExampleGroup("Composition") {
                Example("With a field label") {
                    LabeledNameField()
                }
                Example("Return advances a form") {
                    ContactForm()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("text", type: "Binding<String>", "The text being edited. The field writes every keystroke back."),
        .init("placeholder", type: "String", "Hint shown while the field is empty. Also how VoiceOver names the field: read alone while it's empty, and as the name before the text once it's filled."),
        .init(
            "keyboard", type: "UIKeyboardType", default: ".default",
            "Keyboard layout, such as `.emailAddress`, `.numberPad`, or `.URL`."
        ),
        .init(
            "autocapitalization", type: "UITextAutocapitalizationType", default: ".sentences",
            "What the keyboard capitalizes: `.sentences`, `.words`, `.allCharacters`, or `.none`."
        ),
        .init("returnKey", type: "UIReturnKeyType", default: ".default", "The return key's label, such as `.next`, `.go`, or `.done`."),
        .init(
            "autofocus", type: "IMTextFieldAutofocus", default: ".off",
            "`.off` waits for a tap. `.caretAtEnd` focuses on appear. `.caretAtStart` focuses with the caret before any pre-filled text. Shared with `IMSecureField` and `IMSearchField`; `IMTextField.Autofocus` is the same type."
        ),
        .init(
            "onSubmit", type: "() -> Void", default: "{}",
            "Runs when the return key is tapped. The keyboard stays up so a form can move to the next field."
        ),
        .init(
            ".autocorrectionDisabled(_:)", type: "Bool", default: "false",
            "SwiftUI's environment value, read like a stock `TextField`. `true` turns autocorrection off for the field and everything below it."
        ),
        .init(
            ".imFocused(_:equals:)", type: "Binding<Value?>",
            "Ties the field's focus to a binding, like SwiftUI's `.focused(_:equals:)`. Setting the binding to the field's value focuses it and `nil` dismisses the keyboard; the field writes its value when it gains focus and `nil` when it loses it. `IMSecureField` and `IMSearchField` take it too."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("A filled field reads its placeholder as its name, then the text (“Email, ada@example.com”); an empty field reads the placeholder. The clear button is a separate control spoken as “Clear”, and it appears only while there is text. In a form bound with `.imFocused`, Return moves to the next field with the keyboard still up, so the form fills in from the keyboard alone."),
        .dynamicType("Text uses the body style and scales with text size. The row keeps 22 pt above and below the text and grows with it."),
        .touchTarget("The whole row is the tap target: tapping the padding around the text focuses the field. The clear button takes taps across 44 × 44 pt around its glyph."),
        .reduceMotion("No motion."),
    ]
}

private func submit() {}

private struct PreviewField: View {
    @State private var name = ""

    var body: some View {
        IMTextField(text: $name, placeholder: "Full name", autocapitalization: .words)
    }
}

// example: Flat
private struct FlatField: View {
    @State private var name = ""

    var body: some View {
        IMTextField(text: $name, placeholder: "Full name")
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Card
private struct CardField: View {
    @State private var name = ""

    var body: some View {
        IMTextField(text: $name, placeholder: "Full name")
            .imCard()
    }
}
// end example

// example: Email address
private struct EmailField: View {
    @State private var email = ""

    var body: some View {
        IMTextField(
            text: $email,
            placeholder: "Email",
            keyboard: .emailAddress,
            autocapitalization: .none
        )
        .autocorrectionDisabled()
        .imCard()
    }
}
// end example

// example: Numbers
private struct PhoneField: View {
    @State private var phone = ""

    var body: some View {
        IMTextField(text: $phone, placeholder: "Phone number", keyboard: .phonePad)
            .imCard()
    }
}
// end example

// example: Web address
private struct WebsiteField: View {
    @State private var website = ""

    var body: some View {
        IMTextField(
            text: $website,
            placeholder: "https://example.com",
            keyboard: .URL,
            autocapitalization: .none,
            returnKey: .go,
            onSubmit: submit
        )
        .autocorrectionDisabled()
        .imCard()
    }
}
// end example

// example: With a field label
private struct LabeledNameField: View {
    @State private var title = "Weekly sync"

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel("Event title")
            IMTextField(text: $title, placeholder: "Title")
                .imCard()
        }
    }
}
// end example

// example: Return advances a form
private struct ContactForm: View {
    enum Field { case name, email }

    @State private var name = ""
    @State private var email = ""
    @State private var focus: Field?

    var body: some View {
        VStack(spacing: 0) {
            IMTextField(
                text: $name,
                placeholder: "Full name",
                autocapitalization: .words,
                returnKey: .next,
                onSubmit: { focus = .email }
            )
            .imFocused($focus, equals: .name)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMTextField(
                text: $email,
                placeholder: "Email",
                keyboard: .emailAddress,
                autocapitalization: .none,
                returnKey: .done,
                onSubmit: { focus = nil }
            )
            .imFocused($focus, equals: .email)
            .autocorrectionDisabled()
        }
        .imCard()
    }
}
// end example

/// Placeholder, keyboard, capitalization, return key, and autocorrection, live.
private struct TextFieldPlayground: View {
    @State private var text = ""
    @State private var placeholder = "Full name"
    @State private var keyboard = Keyboard.standard
    @State private var capitalization = Capitalization.sentences
    @State private var returnKey = ReturnKey.standard
    @State private var autocorrectionOff = false

    var body: some View {
        Playground {
            IMTextField(
                text: $text,
                placeholder: placeholder,
                keyboard: keyboard.value,
                autocapitalization: capitalization.value,
                returnKey: returnKey.value
            )
            .autocorrectionDisabled(autocorrectionOff)
            .imCard()
        } controls: {
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Placeholder")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $placeholder, placeholder: "Placeholder text", autocapitalization: .words)
            }
            IMMenuPicker("Keyboard", selection: $keyboard, options: Keyboard.allCases, display: \.title)
            IMMenuPicker("Capitalization", selection: $capitalization, options: Capitalization.allCases, display: \.title)
            IMMenuPicker("Return key", selection: $returnKey, options: ReturnKey.allCases, display: \.title)
            Toggle("Autocorrection off", isOn: $autocorrectionOff)
                .toggleStyle(.imRow)
        } code: {
            "IMTextField("
            for argument in arguments {
                "    \(argument)"
            }
            ")"
            if autocorrectionOff {
                ".autocorrectionDisabled()"
            }
            ".imCard()"
        }
    }

    /// Init arguments in source order, with defaults left out.
    private var arguments: [String] {
        var lines = ["text: $text", "placeholder: \(placeholder.swiftLiteral)"]
        if keyboard != .standard { lines.append("keyboard: \(keyboard.code)") }
        if capitalization != .sentences { lines.append("autocapitalization: \(capitalization.code)") }
        if returnKey != .standard { lines.append("returnKey: \(returnKey.code)") }
        return lines.enumerated().map { $0.offset < lines.count - 1 ? $0.element + "," : $0.element }
    }

    enum Keyboard: CaseIterable {
        case standard, emailAddress, numberPad, url

        var title: String {
            switch self {
            case .standard: "Default"
            case .emailAddress: "Email address"
            case .numberPad: "Number pad"
            case .url: "URL"
            }
        }

        var value: UIKeyboardType {
            switch self {
            case .standard: .default
            case .emailAddress: .emailAddress
            case .numberPad: .numberPad
            case .url: .URL
            }
        }

        var code: String {
            switch self {
            case .standard: ".default"
            case .emailAddress: ".emailAddress"
            case .numberPad: ".numberPad"
            case .url: ".URL"
            }
        }
    }

    enum Capitalization: CaseIterable {
        case sentences, words, allCharacters, none

        var title: String {
            switch self {
            case .sentences: "Sentences"
            case .words: "Words"
            case .allCharacters: "All characters"
            case .none: "None"
            }
        }

        var value: UITextAutocapitalizationType {
            switch self {
            case .sentences: .sentences
            case .words: .words
            case .allCharacters: .allCharacters
            case .none: .none
            }
        }

        var code: String {
            switch self {
            case .sentences: ".sentences"
            case .words: ".words"
            case .allCharacters: ".allCharacters"
            case .none: ".none"
            }
        }
    }

    enum ReturnKey: CaseIterable {
        case standard, next, go, done

        var title: String {
            switch self {
            case .standard: "Default"
            case .next: "Next"
            case .go: "Go"
            case .done: "Done"
            }
        }

        var value: UIReturnKeyType {
            switch self {
            case .standard: .default
            case .next: .next
            case .go: .go
            case .done: .done
            }
        }

        var code: String {
            switch self {
            case .standard: ".default"
            case .next: ".next"
            case .go: ".go"
            case .done: ".done"
            }
        }
    }
}
