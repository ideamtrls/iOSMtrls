import SwiftUI
import Observation
import iOSMtrls

// MARK: - Flow types

/// Where the signed-out flow stands. The scene cross-fades between phases.
enum AccountPhase: Hashable {
    case intro
    case credentials(CredentialsMode)
    case twoFactor
    case setup
}

/// Whether the credentials screen signs in to an existing account or
/// creates a new one.
enum CredentialsMode: Hashable {
    case signIn
    case createAccount
}

/// The signed-in root views, swapped instantly from the FAB.
enum AccountView: Hashable {
    case profile
    case settings
}

/// The theme the Settings Appearance picker applies to the scene.
enum AccountAppearance: String, CaseIterable {
    case system
    case light
    case dark

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    /// The scheme the scene asks for; `nil` follows the device.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

// MARK: - Model

/// Owns the Account scene: the signed-out flow, the account it signs in to,
/// its settings, and every overlay the scene presents. Requests are stand-ins
/// (a short wait behind the loading overlay), so the flow runs with no
/// network.
@MainActor @Observable
final class AccountModel {
    // Flow
    var phase: AccountPhase = .intro
    var isSignedIn = false
    var currentView: AccountView = .profile

    // Account
    var email = "ada@example.com"
    var password = ""
    var code = ""
    var name = "Ada Lovelace"
    var interests: Set<String> = ["Science", "History", "Books"]

    // Settings
    var pushAlerts = true
    var emailDigest = false
    var mentionsOnly = false
    var appearance: AccountAppearance = .system
    var privateAccount = false
    var showActivity = true

    // Two-factor
    /// Seconds until Resend code is available again; zero when it is.
    private(set) var resendSecondsLeft = 0

    // Overlays
    var banner: IMBanner.Item?
    var toast: IMToast.Item?
    var isLoading = false
    /// What the loading overlay says while a request runs.
    private(set) var loadingMessage = ""
    var showsHelp = false
    var showsForgotPassword = false
    var showsEditProfile = false
    var alert: IMAlert.Item?

    /// The mode the credentials screen last ran in. Two-factor finishes
    /// differently for a new account (profile setup) than for a sign-in.
    private(set) var mode: CredentialsMode = .signIn

    /// Bumped by `cancelPendingWork()`. A request, code delivery, or
    /// countdown tick that wakes to a different value was abandoned while it
    /// waited, so it leaves the flow alone.
    private var workGeneration = 0

    /// The code the stand-in text message carries.
    private static let sentCode = "482913"
    /// How long a code takes to arrive after it's sent.
    private static let codeDeliveryDelay: Duration = .seconds(1.5)
    /// How long the code banner stays up.
    private static let codeBannerDuration: Duration = .seconds(8)
    /// How long Resend code waits after each code.
    private static let resendWaitSeconds = 30

    // MARK: Derived

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    /// Sign In / Continue stays disabled until both fields hold something.
    var canSubmitCredentials: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty && !password.isEmpty
    }

    /// The code is complete at exactly six digits.
    var isCodeComplete: Bool {
        code.count == 6 && code.allSatisfy(Self.isCodeDigit)
    }

    /// The account's interests, in the order the interest picker lists them.
    var orderedInterests: [AccountInterest] {
        AccountInterest.all.filter { interests.contains($0.name) }
    }

    // MARK: Signed-out flow

    /// Opens the credentials screen in `mode`, from the intro or by switching
    /// between signing in and creating an account.
    func begin(_ mode: CredentialsMode) {
        self.mode = mode
        phase = .credentials(mode)
    }

    /// Signs in (or creates the account) behind the loading overlay, then
    /// moves on to two-factor. Ignored while a request is already running, so
    /// a double tap advances once.
    func submitCredentials() async {
        guard !isLoading, canSubmitCredentials else { return }
        let generation = workGeneration
        loadingMessage = mode == .signIn ? "Signing in…" : "Creating account…"
        isLoading = true
        try? await Task.sleep(for: .seconds(1.2))
        guard generation == workGeneration else { return }
        isLoading = false
        // Empty the password before its field leaves the screen, so iOS has
        // nothing to offer to save.
        password = ""
        phase = .twoFactor
        sendCode()
    }

    /// Steps back one phase, abandoning anything still running. Setup steps
    /// back to the account details: its code is already used, so returning
    /// to two-factor would only text another.
    func goBack() {
        switch phase {
        case .intro:
            break
        case .credentials:
            cancelPendingWork()
            password = ""
            phase = .intro
        case .twoFactor, .setup:
            cancelPendingWork()
            code = ""
            phase = .credentials(mode)
        }
    }

    // MARK: Two-factor

    /// Texts another code once the countdown has run out.
    func resendCode() {
        guard phase == .twoFactor, !isLoading, resendSecondsLeft == 0 else { return }
        sendCode()
    }

    /// Keeps the code to six digits 0–9, whatever is typed or pasted.
    func trimCode() {
        let digits = String(code.filter(Self.isCodeDigit).prefix(6))
        if digits != code { code = digits }
    }

    /// A code digit is 0–9 only: `isWholeNumber` alone also passes other
    /// scripts' digits ("٤", full-width "４") and numerals like "万".
    private static func isCodeDigit(_ character: Character) -> Bool {
        character.isASCII && character.isWholeNumber
    }

    /// Fills in the code the banner shows.
    func fillCode() {
        code = Self.sentCode
    }

    /// Checks the code behind the loading overlay. A sign-in lands on
    /// Profile; a new account goes on to profile setup. Ignored off the
    /// two-factor step, while a request is running (so a double tap advances
    /// once), or while the code is incomplete.
    func verify() async {
        guard !isSignedIn, phase == .twoFactor, !isLoading, isCodeComplete else { return }
        let generation = workGeneration
        loadingMessage = "Verifying…"
        isLoading = true
        try? await Task.sleep(for: .seconds(0.8))
        guard generation == workGeneration else { return }
        // The code is used: stop the countdown and any code still on its way.
        cancelPendingWork()
        code = ""
        switch mode {
        case .signIn:
            signIn()
            toast = IMToast.Item(text: "Signed in", systemImage: "checkmark.circle.fill")
        case .createAccount:
            phase = .setup
        }
    }

    /// Completes profile setup and signs the new account in. A second tap
    /// after signing in does nothing.
    func finishSetup() {
        guard !isSignedIn, phase == .setup else { return }
        signIn()
        toast = IMToast.Item(text: "Welcome, \(firstName)", systemImage: "hand.wave.fill")
    }

    /// Emails a reset link to the address in the Forgot Password sheet.
    func sendResetLink() {
        showsForgotPassword = false
        toast = IMToast.Item(text: "Reset link sent to \(email)", systemImage: "envelope.fill")
    }

    // MARK: Signed in

    /// Saves the Edit Profile sheet's draft and closes the sheet.
    func saveProfile(name: String, interests: Set<String>) {
        self.name = name
        self.interests = interests
        showsEditProfile = false
        toast = IMToast.Item(text: "Profile updated", systemImage: "checkmark.circle.fill")
    }

    /// Asks before signing out.
    func confirmSignOut() {
        alert = IMAlert.Item(
            title: "Sign out?",
            message: "Your reading list stays saved to your account.",
            confirm: .init(label: "Sign Out", role: .destructive) { [weak self] in
                self?.signOut()
            },
            cancel: .init(label: "Cancel")
        )
    }

    /// Signs out and returns to the intro.
    func signOut() {
        cancelPendingWork()
        password = ""
        code = ""
        isSignedIn = false
        phase = .intro
        toast = IMToast.Item(text: "Signed out", systemImage: "checkmark.circle.fill")
    }

    /// Abandons any request in flight, stops the resend countdown and any
    /// code still on its way, and clears the banner. Runs when the scene goes
    /// away, when Back leaves a step, and once a code is verified.
    func cancelPendingWork() {
        workGeneration += 1
        isLoading = false
        banner = nil
    }

    private func signIn() {
        currentView = .profile
        isSignedIn = true
    }

    /// Texts a code to the phone: Resend code starts counting down, and a
    /// moment later the code arrives as a banner the scene root shows. Both
    /// stop when `cancelPendingWork()` moves the generation on.
    private func sendCode() {
        let generation = workGeneration
        resendSecondsLeft = Self.resendWaitSeconds
        Task { [weak self] in
            try? await Task.sleep(for: Self.codeDeliveryDelay)
            guard let self, generation == self.workGeneration else { return }
            self.banner = IMBanner.Item(
                title: "Your code is \(Self.sentCode.prefix(3)) \(Self.sentCode.suffix(3))",
                message: "Tap to fill it in",
                style: .info,
                duration: Self.codeBannerDuration
            )
        }
        Task { [weak self] in
            while true {
                try? await Task.sleep(for: .seconds(1))
                guard let self, generation == self.workGeneration else { return }
                self.resendSecondsLeft -= 1
                if self.resendSecondsLeft == 0 { return }
            }
        }
    }
}
