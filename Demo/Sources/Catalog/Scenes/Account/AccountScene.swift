import SwiftUI
import iOSMtrls

/// Account — onboarding, sign-in, and settings for Scrollies, a read-later app.
/// One `@Observable` `AccountModel` owns the flow and every overlay. Signed
/// out, the phases (intro → credentials → two-factor → setup) cross-fade in
/// place; signed in, the FAB swaps Profile and Settings instantly. Nothing
/// pushes, so the scene owns no `NavigationStack`.
public struct AccountScene: View {
    @State private var model = AccountModel()
    @State private var showsActions = false
    @State private var fabOffset: CGSize = .zero
    /// Read once at the scene root, so the Exit tile dismisses the whole
    /// scene back to the catalog.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        @Bindable var model = model

        ZStack {
            if model.isSignedIn {
                signedInContent
            } else {
                signedOutContent
            }
        }
        .accountBackdrop()
        // The only banner is the texted sign-in code: a tap fills it in and
        // verifies.
        .imBanner(item: $model.banner, onTap: { _ in
            model.fillCode()
            Task { await model.verify() }
        })
        .imToast(item: $model.toast)
        .imLoadingOverlay(isPresented: $model.isLoading, message: model.loadingMessage)
        .imSheet(isPresented: $model.showsHelp, height: .content, title: "Help") {
            AccountHelpSheet()
        }
        .imSheet(isPresented: $model.showsForgotPassword, height: .content, title: "Reset Password") {
            AccountForgotPasswordSheet(model: model)
        }
        .imSheet(isPresented: $model.showsEditProfile, height: .content, title: "Edit Profile") {
            AccountEditProfileSheet(model: model)
        }
        .imAlert(item: $model.alert)
        // The floating hub guarantees the FAB rule: the button fades out of
        // the way while any overlay above, or its own menu, is up.
        .imFloatingActions(
            isPresented: $showsActions,
            offset: $fabOffset,
            accessibilityLabel: "Actions"
        ) {
            fabMenu
        }
        .onDisappear { model.cancelPendingWork() }
        // Outermost, so everything attached above reads it.
        .imTokens { $0.surfaceFill = .frosted }
    }

    // MARK: - Signed out

    /// The current phase. Every phase after the intro sits on a step page
    /// whose Back chip walks the flow backward.
    private var signedOutContent: some View {
        Group {
            switch model.phase {
            case .intro:
                AccountIntro(model: model)
            case .credentials(let mode):
                AccountStepPage(onBack: { model.goBack() }) {
                    AccountSignIn(mode: mode, model: model)
                }
            case .twoFactor:
                AccountStepPage(onBack: { model.goBack() }) {
                    AccountTwoFactor(model: model)
                }
            case .setup:
                AccountStepPage(onBack: { model.goBack() }) {
                    AccountSetup(model: model)
                }
            }
        }
        .imCrossfade(value: model.phase)
    }

    // MARK: - Signed in

    private var signedInContent: some View {
        ZStack {
            AccountProfile(model: model)
                .imKeepsPlace(isShowing: model.currentView == .profile)
            AccountSettings(model: model)
                .imKeepsPlace(isShowing: model.currentView == .settings)
        }
    }

    // MARK: - FAB menu

    /// Signed out: `[Help, Exit]`. Signed in: `[Profile, Settings]` over
    /// `[Help, Exit]`.
    private var fabMenu: some View {
        IMActionGrid {
            if model.isSignedIn {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "person.crop.circle", title: "Profile", active: model.currentView == .profile) {
                        show(.profile)
                    },
                    IMActionGridButton(systemImage: "gearshape", title: "Settings", active: model.currentView == .settings) {
                        show(.settings)
                    }
                )
            }
            IMActionGridRow(
                IMActionGridButton(systemImage: "questionmark.circle", title: "Help") {
                    showsActions = false
                    model.showsHelp = true
                },
                IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                    dismiss()
                }
            )
        }
    }

    /// Swaps the signed-in root view instantly; the menu's own fade plays
    /// over the swapped view.
    private func show(_ view: AccountView) {
        imInstantSwitch { model.currentView = view }
        showsActions = false
    }
}

// MARK: - Step page

/// The page every phase after the intro sits on: a toolbar with the Back
/// chip over a scrolling column inset by the page gutter. The toolbar is the
/// scroll view's top bar, so scrolled content softens under it and the
/// status bar.
struct AccountStepPage<Content: View>: View {
    let onBack: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.sm)
        }
        .imFloatingActionsClearance()
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaBar(edge: .top, spacing: 0) {
            IMToolbar(leading: {
                IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: onBack)
            })
        }
    }
}

/// The page each signed-in view sits on: a scrolling column inset by the
/// page gutter, its blocks a section apart, ending clear of the FAB.
/// Scrolled content softens under the status bar.
struct AccountPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
        }
        .imFloatingActionsClearance()
        .scrollBounceBehavior(.basedOnSize)
        .imStatusBarEdge()
    }
}

/// A step's page title with a one-line subtitle under it.
struct AccountStepHeader: View {
    let title: String
    let subtitle: String

    init(_ title: String, subtitle: String) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMPageHeader(title)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    AccountScene()
}

extension View {
    /// The scene's one background: a design studio — a desk with two
    /// screens under a window, shelves and a lamp — as an art backdrop
    /// behind this view, lightly frosted (blur 12, washes 0.45 and 0.5) so
    /// the room still reads. Loaded at the file's full 5472 px width, so
    /// filling a phone's height from this 3:2 photo never upscales it.
    /// "My working space (Unsplash).jpg", CC0, by Vadim Sherbakov, from
    /// Wikimedia Commons.
    fileprivate func accountBackdrop() -> some View {
        imArtBackdrop(
            url: commonsPhoto("My working space (Unsplash).jpg", width: 5472),
            blur: 12,
            lightWash: 0.45,
            darkWash: 0.5
        )
    }
}
