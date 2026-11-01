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
    var interests: Set<String> = []

    // Settings
    var pushAlerts = true
    var emailDigest = false
    var mentionsOnly = false
    var appearance: AccountAppearance = .system
    var privateAccount = false
    var showActivity = true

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

    /// Bumped by `cancelPendingWork()`. A request that wakes to a different
    /// value was abandoned while it waited, so it leaves the flow alone.
    private var workGeneration = 0

    // MARK: Derived

    /// "AL" for Ada Lovelace: the first letters of the first and last names.
    /// The avatar shows and speaks exactly these letters.
    var initials: String {
        let words = name.split(separator: " ")
        let first = words.first?.first
        let last = words.count > 1 ? words.last?.first : nil
        return String([first, last].compactMap { $0 }).uppercased()
    }

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    /// Sign In / Continue stays disabled until both fields hold something.
    var canSubmitCredentials: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty && !password.isEmpty
    }

    /// The code is complete at exactly six digits.
    var isCodeComplete: Bool {
        code.count == 6 && code.allSatisfy(\.isWholeNumber)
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
    }

    /// Steps back one phase. Leaving two-factor cancels its pending work.
    func goBack() {
        switch phase {
        case .intro:
            break
        case .credentials:
            password = ""
            phase = .intro
        case .twoFactor:
            cancelPendingWork()
            code = ""
            phase = .credentials(mode)
        case .setup:
            code = ""
            phase = .twoFactor
        }
    }

    /// Fills in the code the banner shows.
    func fillCode() {
        code = "482913"
    }

    /// Checks the code behind the loading overlay. A sign-in lands on
    /// Profile; a new account goes on to profile setup. Ignored while a
    /// request is running or the code is incomplete.
    func verify() async {
        guard !isLoading, isCodeComplete else { return }
        let generation = workGeneration
        loadingMessage = "Verifying…"
        isLoading = true
        try? await Task.sleep(for: .seconds(0.8))
        guard generation == workGeneration else { return }
        isLoading = false
        code = ""
        switch mode {
        case .signIn:
            signIn()
            toast = IMToast.Item(text: "Signed in", systemImage: "checkmark.circle.fill")
        case .createAccount:
            phase = .setup
        }
    }

    /// Completes profile setup and signs the new account in.
    func finishSetup() {
        signIn()
        toast = IMToast.Item(text: "Welcome, \(firstName)", systemImage: "hand.wave.fill")
    }

    /// Emails a reset link to the address in the Forgot Password sheet.
    func sendResetLink() {
        showsForgotPassword = false
        toast = IMToast.Item(text: "Reset link sent to \(email)", systemImage: "envelope.fill")
    }

    // MARK: Signed in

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
        toast = IMToast.Item(text: "Signed out")
    }

    /// Abandons any request in flight and clears the banner. Runs when the
    /// scene goes away and when the flow leaves two-factor.
    func cancelPendingWork() {
        workGeneration += 1
        isLoading = false
        banner = nil
    }

    private func signIn() {
        currentView = .profile
        isSignedIn = true
    }
}
