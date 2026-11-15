import SwiftUI
import iOSMtrls

/// Scrollies' settings: the account, notifications, theme, privacy, storage,
/// and version, each an `IMSection(style: .rows)` (a section header over a
/// card of bare rows), then Sign Out.
struct AccountSettings: View {
    @Bindable var model: AccountModel

    var body: some View {
        AccountPage {
            IMPageHeader("Settings")
            accountGroup
            notificationsGroup
            readingGroup
            privacyGroup
            storageGroup
            aboutGroup
            Button("Sign Out", role: .destructive) { model.confirmSignOut() }
                .buttonStyle(.imGhost)
                .frame(maxWidth: .infinity)
        }
    }

    private var accountGroup: some View {
        IMSection("Account", style: .rows, inset: false) {
            LabeledContent("Email", value: model.email)
            LabeledContent("Plan", value: "Free")
        }
        .labeledContentStyle(.imRow)
    }

    private var notificationsGroup: some View {
        IMSection(
            "Notifications",
            footer: "Mentions only keeps alerts to replies and mentions of you.",
            style: .rows,
            inset: false
        ) {
            Toggle("Push alerts", isOn: $model.pushAlerts)
            Toggle("Email digest", isOn: $model.emailDigest)
            Toggle("Mentions only", isOn: $model.mentionsOnly)
        }
        .toggleStyle(.imRow)
    }

    private var readingGroup: some View {
        IMSection("Reading", style: .rows, inset: false) {
            IMMenuPicker(
                "Reader font",
                selection: $model.readerFont,
                options: AccountReaderFont.allCases,
                display: \.title
            )
        }
    }

    private var privacyGroup: some View {
        IMSection(
            "Privacy",
            footer: "A private account shares your highlights only with friends you approve.",
            style: .rows,
            inset: false
        ) {
            Toggle("Private account", isOn: $model.privateAccount)
            Toggle("Show activity", isOn: $model.showActivity)
        }
        .toggleStyle(.imRow)
    }

    /// The bar's label and readout are the storage row: what's used, of how
    /// much.
    private var storageGroup: some View {
        IMSection("Storage", style: .rows, inset: false) {
            ProgressView(value: 0.42) {
                Text("Used")
            } currentValueLabel: {
                Text("2.1 GB of 5 GB")
            }
            .progressViewStyle(.imBar)
        }
    }

    private var aboutGroup: some View {
        IMSection("About", style: .rows, inset: false) {
            LabeledContent("Version", value: "1.0 (42)")
        }
        .labeledContentStyle(.imRow)
    }
}
