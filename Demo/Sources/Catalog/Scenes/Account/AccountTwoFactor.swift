import SwiftUI
import iOSMtrls

/// The two-factor step: the code field, Verify, and Resend Code with its
/// countdown. The code itself arrives a moment after the step opens, as a
/// banner the scene root shows; tapping it fills the field and verifies.
struct AccountTwoFactor: View {
    @Bindable var model: AccountModel

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            AccountStepHeader(
                "Two-Factor",
                subtitle: "We sent a six-digit code to your phone ending in 42."
            )

            VStack(spacing: IMTheme.Spacing.md) {
                codeCard
                Button("Verify", action: verify)
                    .buttonStyle(.imPrimary)
                    .disabled(!model.isCodeComplete)
                Button(resendTitle) { model.resendCode() }
                    .buttonStyle(.imGhost)
                    .disabled(model.resendSecondsLeft > 0)
            }
        }
    }

    /// The code field in a bare card, focused as the step opens so the number
    /// pad is up. Return on a hardware keyboard verifies.
    private var codeCard: some View {
        IMTextField(
            text: $model.code,
            placeholder: "Code",
            keyboard: .numberPad,
            autocapitalization: .none,
            autofocus: .caretAtEnd,
            onSubmit: verify
        )
        .autocorrectionDisabled()
        .imCard()
        .onChange(of: model.code) { model.trimCode() }
    }

    /// "Resend Code (0:30)" while the countdown runs, then "Resend Code".
    private var resendTitle: String {
        guard model.resendSecondsLeft > 0 else { return "Resend Code" }
        let wait = Duration.seconds(model.resendSecondsLeft).formatted(.time(pattern: .minuteSecond))
        return "Resend Code (\(wait))"
    }

    private func verify() {
        Task { await model.verify() }
    }
}
