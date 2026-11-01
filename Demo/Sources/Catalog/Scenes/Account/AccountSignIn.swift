import SwiftUI
import iOSMtrls

/// The credentials screen, in sign-in or create-account mode: email and
/// password in one card, the primary button, and the ghost links.
struct AccountSignIn: View {
    let mode: CredentialsMode
    @Bindable var model: AccountModel

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            AccountStepHeader(mode.title, subtitle: mode.subtitle)

            VStack(spacing: IMTheme.Spacing.md) {
                credentialsCard
                Button(mode.submitTitle, action: submit)
                    .buttonStyle(.imPrimary)
                    .disabled(!model.canSubmitCredentials)
                links
            }
        }
    }

    private var credentialsCard: some View {
        VStack(spacing: 0) {
            IMTextField(
                text: $model.email,
                placeholder: "Email",
                keyboard: .emailAddress,
                autocapitalization: .none,
                returnKey: .next
            )
            .autocorrectionDisabled()
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSecureField(text: $model.password, placeholder: mode.passwordPlaceholder, onSubmit: submit)
        }
        .imCard()
    }

    @ViewBuilder
    private var links: some View {
        switch mode {
        case .signIn:
            HStack {
                Button("Forgot Password?") { model.showsForgotPassword = true }
                Spacer()
                Button("Create Account") { model.begin(.createAccount) }
            }
            .buttonStyle(.imGhost)
        case .createAccount:
            Button("I Have an Account") { model.begin(.signIn) }
                .buttonStyle(.imGhost)
        }
    }

    private func submit() {
        Task { await model.submitCredentials() }
    }
}

private extension CredentialsMode {
    var title: String {
        switch self {
        case .signIn: "Sign In"
        case .createAccount: "Create Account"
        }
    }

    var subtitle: String {
        switch self {
        case .signIn: "Welcome back. Your reading list is waiting."
        case .createAccount: "Start free, with 5 GB for everything you save."
        }
    }

    var submitTitle: String {
        switch self {
        case .signIn: "Sign In"
        case .createAccount: "Continue"
        }
    }

    var passwordPlaceholder: String {
        switch self {
        case .signIn: "Password"
        case .createAccount: "Create a password"
        }
    }
}

// MARK: - Forgot password

/// Sends a password reset link to the email on the account.
struct AccountForgotPasswordSheet: View {
    @Bindable var model: AccountModel

    private var canSend: Bool {
        !model.email.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: IMTheme.Spacing.sm) {
                Text("Reset Password")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .accessibilityAddTraits(.isHeader)
                Text("Enter the email on your account and we'll send a link to choose a new password.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, IMTheme.Spacing.sm)

            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Email")
                IMTextField(
                    text: $model.email,
                    placeholder: "Email",
                    keyboard: .emailAddress,
                    autocapitalization: .none,
                    returnKey: .send,
                    onSubmit: send
                )
                .autocorrectionDisabled()
            }

            IMFormActions {
                Button("Send Link", action: send)
                    .disabled(!canSend)
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    private func send() {
        guard canSend else { return }
        model.sendResetLink()
    }
}
