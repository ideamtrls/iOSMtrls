import SwiftUI
import iOSMtrls

struct SecureFieldPage: View {
    static let entry = ComponentEntry(
        id: "secureField",
        category: .inputs,
        title: "Secure Field",
        summary: "Password input with a show/hide toggle",
        systemImage: "lock.rectangle",
        keywords: ["IMSecureField", "SecureField", "password", "reveal", "eye", "secure entry", "frosted", "frost", "IMSurfaceFill"]
    ) { SecureFieldPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewField()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedPasswordCard()

                ChangePasswordForm()
            }
        }
    }

}

private func updatePassword() {}

private struct PreviewField: View {
    @State private var password = ""

    var body: some View {
        IMSecureField(text: $password)
    }
}

/// A password over a photo: the field in a frosted card.
private struct FrostedPasswordCard: View {
    @State private var password = "correct horse"

    var body: some View {
        FrostedOverArt {
            IMSecureField(text: $password, placeholder: "Password")
                .imCard()
        }
    }
}

private struct ChangePasswordForm: View {
    @State private var current = "hunter2"
    @State private var password = "correct horse"
    @State private var confirmation = ""

    private var mismatch: Bool { !confirmation.isEmpty && confirmation != password }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                VStack(spacing: 0) {
                    IMSecureField(text: $current, placeholder: "Current password", showRevealButton: false)
                    IMDivider(inset: IMTheme.Spacing.lg)
                    IMSecureField(text: $password, placeholder: "New password")
                    IMDivider(inset: IMTheme.Spacing.lg)
                    IMSecureField(text: $confirmation, placeholder: "Confirm password", onSubmit: updatePassword)
                }
                .imCard()
                if mismatch {
                    Text("Passwords don't match")
                        .font(.footnote)
                        .foregroundStyle(IMTheme.Semantic.destructive)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                }
            }
            Button("Update Password", action: updatePassword)
                .buttonStyle(.imPrimary)
                .disabled(current.isEmpty || confirmation.isEmpty || mismatch)
        }
    }
}
