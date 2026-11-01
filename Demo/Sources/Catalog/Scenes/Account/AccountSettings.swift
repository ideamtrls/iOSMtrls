import SwiftUI
import iOSMtrls

/// Margin's settings: the account, notifications, theme, privacy, storage,
/// and version, each a section header over a card of bare rows, then Sign
/// Out.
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
        AccountSettingsGroup("Account") {
            LabeledContent("Email", value: model.email)
            LabeledContent("Plan", value: "Free")
        }
        .labeledContentStyle(.imRow)
    }

    private var notificationsGroup: some View {
        AccountSettingsGroup(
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
        AccountSettingsGroup("Appearance") {
            IMMenuPicker(
                "Theme",
                selection: $model.appearance,
                options: AccountAppearance.allCases,
                display: \.title
            )
        }
    }

    private var privacyGroup: some View {
        AccountSettingsGroup(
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
        AccountSettingsGroup("Storage") {
            ProgressView(value: 0.42) {
                Text("Used")
            } currentValueLabel: {
                Text("2.1 GB of 5 GB")
            }
            .progressViewStyle(.imBar)
        }
    }

    private var aboutGroup: some View {
        AccountSettingsGroup("About") {
            LabeledContent("Version", value: "1.0 (42)")
        }
        .labeledContentStyle(.imRow)
    }
}

/// One settings group: a section header over its rows, stacked bare in a
/// bare card, with an optional footnote under the card. The rows pad
/// themselves with the row recipe, so the card adds no padding of its own.
private struct AccountSettingsGroup<Rows: View>: View {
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
