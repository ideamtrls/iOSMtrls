import SwiftUI
import iOSMtrls

/// Margin's settings: the account, notifications, theme, privacy, storage,
/// and version, each an `AccountRowGroup` (a section header over a card of
/// bare rows), then Sign Out.
struct AccountSettings: View {
    @Bindable var model: AccountModel

    var body: some View {
        AccountPage {
            IMPageHeader("Settings")
            accountGroup
            notificationsGroup
            appearanceGroup
            privacyGroup
            storageGroup
            aboutGroup
            Button("Sign Out", role: .destructive) { model.confirmSignOut() }
                .buttonStyle(.imGhost)
                .frame(maxWidth: .infinity)
        }
    }

    private var accountGroup: some View {
        AccountRowGroup("Account") {
            LabeledContent("Email", value: model.email)
            LabeledContent("Plan", value: "Free")
        }
        .labeledContentStyle(.imRow)
    }

    private var notificationsGroup: some View {
        AccountRowGroup(
            "Notifications",
            footer: "Mentions only keeps alerts to replies and mentions of you."
        ) {
            Toggle("Push alerts", isOn: $model.pushAlerts)
            Toggle("Email digest", isOn: $model.emailDigest)
            Toggle("Mentions only", isOn: $model.mentionsOnly)
        }
        .toggleStyle(.imRow)
    }

    private var appearanceGroup: some View {
        AccountRowGroup("Appearance") {
            IMMenuPicker(
                "Theme",
                selection: $model.appearance,
                options: AccountAppearance.allCases,
                display: \.title
            )
        }
    }

    private var privacyGroup: some View {
        AccountRowGroup(
            "Privacy",
            footer: "A private account shares your highlights only with friends you approve."
        ) {
            Toggle("Private account", isOn: $model.privateAccount)
            Toggle("Show activity", isOn: $model.showActivity)
        }
        .toggleStyle(.imRow)
    }

    /// The bar's label and readout are the storage row: what's used, of how
    /// much.
    private var storageGroup: some View {
        AccountRowGroup("Storage") {
            ProgressView(value: 0.42) {
                Text("Used")
            } currentValueLabel: {
                Text("2.1 GB of 5 GB")
            }
            .progressViewStyle(.imBar)
        }
    }

    private var aboutGroup: some View {
        AccountRowGroup("About") {
            LabeledContent("Version", value: "1.0 (42)")
        }
        .labeledContentStyle(.imRow)
    }
}
