import SwiftUI
import iOSMtrls

/// Bottom room every Account page leaves so its last control clears the FAB.
@MainActor let accountFabClearance: CGFloat = IMFloatingActionButton.diameter + IMTheme.Spacing.xl

/// Account — onboarding, sign-in, and settings for Margin, a read-later app.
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
            IMTheme.Surface.page.ignoresSafeArea()

            if model.isSignedIn {
                signedInContent
            } else {
                signedOutContent
            }
        }
        // The only banner is the texted sign-in code: a tap fills it in and
        // verifies.
        .imBanner(item: $model.banner, onTap: { _ in
            model.fillCode()
            Task { await model.verify() }
        })
        .imToast(item: $model.toast)
        .imLoadingOverlay(isPresented: $model.isLoading, message: model.loadingMessage)
        .imSheet(isPresented: $model.showsHelp, height: .content) {
            AccountHelpSheet()
        }
        .imSheet(isPresented: $model.showsForgotPassword, height: .content) {
            AccountForgotPasswordSheet(model: model)
        }
        .imSheet(isPresented: $model.showsEditProfile, height: .content) {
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
        // Settings' Theme, for the whole scene: overlays and the status bar
        // too. System (`nil`) leaves it to the device.
        .preferredColorScheme(model.appearance.colorScheme)
        .onDisappear { model.cancelPendingWork() }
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

    @ViewBuilder
    private var signedInContent: some View {
        switch model.currentView {
        case .profile: AccountProfile(model: model)
        case .settings: AccountSettings(model: model)
        }
    }

    // MARK: - FAB menu

    /// Signed out: `[Help, Exit]`. Signed in: `[Profile, Settings]` over
    /// `[Help, Exit]`.
    private var fabMenu: some View {
        IMActionGrid {
            if model.isSignedIn {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "person.crop.circle", title: "Profile") {
                        show(.profile)
                    },
                    IMActionGridButton(systemImage: "gearshape", title: "Settings") {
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
                .padding(.bottom, accountFabClearance)
        }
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
            .padding(.bottom, accountFabClearance)
        }
        .scrollBounceBehavior(.basedOnSize)
        .imStatusBarEdge()
    }
}

/// A titled group of rows, the library's row-card recipe: a section header
/// over the rows stacked bare in a bare card, with an optional footnote under
/// the card. The rows pad themselves, so the card adds no padding of its own.
/// Profile's and Settings' groups are all built with it.
struct AccountRowGroup<Rows: View>: View {
    let title: String
    let footer: String?
    let rows: Rows

    init(_ title: String, footer: String? = nil, @ViewBuilder rows: () -> Rows) {
        self.title = title
        self.footer = footer
        self.rows = rows()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader(title)
            VStack(spacing: 0) {
                rows
            }
            .imCard()
            if let footer {
                Text(footer)
                    .font(.footnote)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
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
