import SwiftUI
import iOSMtrls

struct TextFieldPage: View {
    static let entry = ComponentEntry(
        id: "textField",
        category: .inputs,
        title: "Text Field",
        summary: "Single-line input with a clear button",
        systemImage: "character.cursor.ibeam",
        keywords: ["IMTextField", "TextField", "input", "keyboard", "autofocus", "caret", "autocorrectionDisabled", "clear", "imFocused", "focus", "next field", "frosted", "frost", "IMSurfaceFill"]
    ) { TextFieldPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewField()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedContactCard()

                ContactForm()
            }
        }
    }

}

private struct PreviewField: View {
    @State private var name = ""

    var body: some View {
        IMTextField(text: $name, placeholder: "Full name", autocapitalization: .words)
    }
}

/// Name and email over a photo: the fields in a frosted card.
private struct FrostedContactCard: View {
    @State private var name = "Ada Lovelace"
    @State private var email = ""

    var body: some View {
        FrostedOverArt {
            VStack(spacing: 0) {
                IMTextField(text: $name, placeholder: "Full name", autocapitalization: .words)
                IMDivider(inset: IMTheme.Spacing.lg)
                IMTextField(text: $email, placeholder: "Email", keyboard: .emailAddress, autocapitalization: .none)
            }
            .imCard()
        }
    }
}

private struct ContactForm: View {
    enum Field { case name, email, phone, website }

    @State private var name = "Ada Lovelace"
    @State private var email = ""
    @State private var phone = ""
    @State private var website = ""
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
                returnKey: .next,
                onSubmit: { focus = .phone }
            )
            .imFocused($focus, equals: .email)
            .autocorrectionDisabled()
            IMDivider(inset: IMTheme.Spacing.lg)
            IMTextField(
                text: $phone,
                placeholder: "Phone number",
                keyboard: .phonePad,
                returnKey: .next,
                onSubmit: { focus = .website }
            )
            .imFocused($focus, equals: .phone)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMTextField(
                text: $website,
                placeholder: "Website",
                keyboard: .URL,
                autocapitalization: .none,
                returnKey: .done,
                onSubmit: { focus = nil }
            )
            .imFocused($focus, equals: .website)
            .autocorrectionDisabled()
        }
        .imCard()
    }
}
