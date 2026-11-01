import SwiftUI
import iOSMtrls

/// Margin's settings: the account, notifications, theme, privacy, storage,
/// and version, each a titled section of bare rows, then Sign Out.
struct AccountSettings: View {
    @Bindable var model: AccountModel

    var body: some View {
        AccountPage {
            IMPageHeader("Settings")
            accountSection
            notificationsSection
            appearanceSection
            privacySection
            storageSection
            aboutSection
            Button("Sign Out", role: .destructive) { model.confirmSignOut() }
                .buttonStyle(.imGhost)
                .frame(maxWidth: .infinity)
        }
    }

    private var accountSection: some View {
        IMSection("Account", inset: false) {
            VStack(spacing: 0) {
                LabeledContent("Email", value: model.email)
                LabeledContent("Plan", value: "Free")
            }
            .labeledContentStyle(.imRow)
        }
    }

    private var notificationsSection: some View {
        IMSection(
            "Notifications",
            footer: "Mentions only keeps alerts to replies and mentions of you.",
            inset: false
        ) {
            VStack(spacing: 0) {
                Toggle("Push alerts", isOn: $model.pushAlerts)
                Toggle("Email digest", isOn: $model.emailDigest)
                Toggle("Mentions only", isOn: $model.mentionsOnly)
            }
            .toggleStyle(.imRow)
        }
    }

    private var appearanceSection: some View {
        IMSection("Appearance", inset: false) {
            IMMenuPicker(
                "Theme",
                selection: $model.appearance,
                options: AccountAppearance.allCases,
                display: \.title
            )
        }
    }

    private var privacySection: some View {
        IMSection(
            "Privacy",
            footer: "A private account shares your highlights only with friends you approve.",
            inset: false
        ) {
            VStack(spacing: 0) {
                Toggle("Private account", isOn: $model.privateAccount)
                Toggle("Show activity", isOn: $model.showActivity)
            }
            .toggleStyle(.imRow)
        }
    }

    /// The bar's label and readout are the storage row: what's used, of how
    /// much.
    private var storageSection: some View {
        IMSection("Storage", inset: false) {
            ProgressView(value: 0.42) {
                Text("Used")
            } currentValueLabel: {
                Text("2.1 GB of 5 GB")
            }
            .progressViewStyle(.imBar)
        }
    }

    private var aboutSection: some View {
        IMSection("About", inset: false) {
            LabeledContent("Version", value: "1.0 (42)")
                .labeledContentStyle(.imRow)
        }
    }
}
