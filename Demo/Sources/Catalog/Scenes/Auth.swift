import SwiftUI
import iOSMtrls

/// Three-phase sign-in flow: sign in form → 2FA → welcome. Demonstrates the
/// form-input cluster (IMTextField, IMSecureField), the full button-style trio
/// (.imPrimary / .imSecondary / .imGhost), and the transient overlay primitives
/// (IMLoadingOverlay, IMBanner, IMToast) inside a single continuous user flow.
public struct AuthScene: View {
    @State private var phase: AuthPhase = .signIn
    @State private var email: String = "ada@example.com"
    @State private var password: String = ""
    @State private var otp: String = ""
    @State private var attempts: Int = 0
    @State private var loading: Bool = false
    @State private var banner: IMBanner.Item?
    @State private var toast: IMToast.Item?
    @State private var resendSecondsLeft: Int = 30
    @State private var resendTimer: Task<Void, Never>?
    @State private var showActions: Bool = false
    @State private var fabOffset: CGSize = .zero
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        ZStack {
            IMTheme.Surface.page.ignoresSafeArea()

            VStack(spacing: 0) {
                IMToolbar(
                    leading: { leadingToolbarSlot }
                )

                ZStack {
                    switch phase {
                    case .signIn:   signInView
                    case .twoFA:    twoFAView
                    case .welcome:  welcomeView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .imCrossfade(value: phase)
            }

        }
        .imBanner(item: $banner)
        .imToast(item: $toast)
        .imLoadingOverlay(isPresented: $loading, message: "Signing in…")
        // The floating hub guarantees the FAB rule: overlays take the user's
        // attention, so the button fades out of the way whenever the banner,
        // toast, loading overlay, or its own menu is up.
        .imFloatingActions(
            isPresented: $showActions,
            offset: $fabOffset,
            accessibilityLabel: "Actions"
        ) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "arrow.counterclockwise", title: "Start Over") {
                        showActions = false
                        startOver()
                    },
                    IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                        dismiss()
                    }
                )
            }
        }
        .onDisappear {
            resendTimer?.cancel()
            resendTimer = nil
        }
    }

    // MARK: - Toolbar slots

    @ViewBuilder
    private var leadingToolbarSlot: some View {
        if phase != .signIn {
            IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back") {
                goBack()
            }
        }
    }

    /// Resets the whole flow back to the sign-in phase — exercised from the
    /// FAB actions overlay so the demo can be replayed without leaving.
    private func startOver() {
        phase = .signIn
        password = ""
        otp = ""
        attempts = 0
        loading = false
        banner = nil
        toast = nil
        resendTimer?.cancel()
        resendTimer = nil
        resendSecondsLeft = 30
    }

    // MARK: - Phase: sign in

    private var signInView: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Spacer(minLength: 0)

            VStack(spacing: IMTheme.Spacing.sm) {
                IMPageHeader("Sign in")
                Text("Welcome back. Enter your credentials to continue.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(IMTheme.Spacing.lg)

            VStack(spacing: IMTheme.Spacing.md) {
                IMTextField(
                    text: $email,
                    placeholder: "Email",
                    keyboard: .emailAddress,
                    autocapitalization: .none,
                    returnKey: .next
                )
                .autocorrectionDisabled()
                IMSecureField(text: $password, placeholder: "Password")
            }
            .imCard()

            VStack(spacing: IMTheme.Spacing.sm) {
                Button("Sign In") { attemptSignIn() }
                    .buttonStyle(.imPrimary)
                HStack {
                    Button("Create account") {
                        toast = IMToast.Item(text: "Account creation isn't part of this demo")
                    }
                    .buttonStyle(.imGhost)
                    Spacer()
                    Button("Forgot password?") {
                        toast = IMToast.Item(text: "Password reset isn't part of this demo")
                    }
                    .buttonStyle(.imGhost)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, IMTheme.Spacing.lg)
    }

    // MARK: - Phase: 2FA

    private var twoFAView: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Spacer(minLength: 0)

            VStack(spacing: IMTheme.Spacing.sm) {
                IMPageHeader("Two-factor")
                Text("We sent a six-digit code to your phone. Enter it to continue.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(IMTheme.Spacing.lg)

            IMTextField(
                text: $otp,
                placeholder: "123456",
                keyboard: .numberPad,
                autocapitalization: .none,
                returnKey: .done
            )
            .autocorrectionDisabled()
            .imCard()

            VStack(spacing: IMTheme.Spacing.sm) {
                Button("Verify") { advance(to: .welcome) }
                    .buttonStyle(.imPrimary)
                Button(resendButtonTitle) { resetResendCountdown() }
                    .buttonStyle(.imGhost)
                    .disabled(resendSecondsLeft > 0)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, IMTheme.Spacing.lg)
        .onAppear { startResendCountdown() }
    }

    private var resendButtonTitle: String {
        resendSecondsLeft > 0
            ? String(format: "Resend code (0:%02d)", resendSecondsLeft)
            : "Resend code"
    }

    // MARK: - Phase: welcome

    private var welcomeView: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMAvatar(url: nil, initials: "AL", size: .lg)
                VStack(spacing: IMTheme.Spacing.sm) {
                    IMPageHeader("Welcome back, Ada")
                    Text("You're all set.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)

            Button("Continue") { advance(to: .signIn) }
                .buttonStyle(.imPrimary)
                .padding(.horizontal, IMTheme.Spacing.xl)

            Spacer(minLength: 0)
        }
        .padding(.vertical, IMTheme.Spacing.lg)
        .onAppear {
            toast = IMToast.Item(text: "Signed in", systemImage: "checkmark.circle.fill")
        }
    }

    // MARK: - Flow

    private func advance(to next: AuthPhase) {
        if next == .signIn {
            // Returning to sign-in from welcome — clear prior session state.
            email = "ada@example.com"
            password = ""
            otp = ""
            attempts = 0
            resendTimer?.cancel()
            resendTimer = nil
            resendSecondsLeft = 30
        }
        phase = next
    }

    private func goBack() {
        switch phase {
        case .signIn:   break
        case .twoFA:
            resendTimer?.cancel()
            resendTimer = nil
            resendSecondsLeft = 30
            phase = .signIn
        case .welcome:  phase = .twoFA
        }
    }

    /// Sign-in is mocked: every third tap takes the failure branch so the
    /// banner path is reachable inside the demo without typing a wrong password.
    private func attemptSignIn() {
        attempts += 1
        if attempts % 3 == 0 {
            banner = IMBanner.Item(
                title: "Wrong password",
                message: "Check your password and try again.",
                style: .destructive
            )
            return
        }

        loading = true
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1500))
            loading = false
            phase = .twoFA
        }
    }

    private func startResendCountdown() {
        resendTimer?.cancel()
        resendSecondsLeft = 30
        resendTimer = Task { @MainActor in
            while resendSecondsLeft > 0 {
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
                resendSecondsLeft -= 1
            }
        }
    }

    private func resetResendCountdown() {
        toast = IMToast.Item(text: "Code re-sent")
        startResendCountdown()
    }
}

// MARK: - Private types

private enum AuthPhase: Hashable {
    case signIn
    case twoFA
    case welcome
}

#Preview {
    AuthScene()
}
