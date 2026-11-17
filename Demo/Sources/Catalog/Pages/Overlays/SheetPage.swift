import SwiftUI
import iOSMtrls

struct SheetPage: View {
    static let entry = ComponentEntry(
        id: "sheet",
        category: .overlays,
        title: "Sheet",
        summary: "Bottom sheet over unblurred content",
        systemImage: "rectangle.bottomthird.inset.filled",
        keywords: ["imSheet", "IMSheetHeight", "bottom sheet", "modal", "item", "isPresented", "grabber", "title", "imDiscardGuard", "discard changes", "imBanner", "warning"]
    ) { SheetPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            ShowSheet()
        } loaded: {
            NotificationSettings()
        }
    }

}

// MARK: - Examples

/// A sheet editing the display name, which asks before it drops an edit.
/// Saving with no name keeps the sheet up and warns with a banner, which
/// comes down over the sheet.
private struct ShowSheet: View {
    @State private var overlay = CatalogOverlay()
    @State private var isEditing = false
    @State private var name = ""
    @State private var draft = ""
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Show Sheet") {
            overlay.show {
                draft = name
                isEditing = true
            }
        }
        .buttonStyle(.imPrimary)
        .catalogOverlay(overlay, isActive: isEditing || banner != nil) {
            Color.clear
                .imSheet(isPresented: $isEditing, title: "Edit Profile") {
                    VStack(spacing: IMTheme.Spacing.lg) {
                        IMTextField(text: $draft, placeholder: "Display name")
                            .imCard()
                        Spacer()
                        Button("Save", action: save)
                            .buttonStyle(.imPrimary)
                    }
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .frame(maxHeight: .infinity)
                    .imDiscardGuard(draft != name)
                }
                // Attached over the sheet, so the warning comes down above it.
                .imBanner(item: $banner)
        }
    }

    private func save() {
        if draft.trimmingCharacters(in: .whitespaces).isEmpty {
            banner = IMBanner.Item(title: "Add a Display Name", message: "It's how people find you.", style: .warning)
        } else {
            name = draft
            isEditing = false
        }
    }
}

private struct NotificationSettings: View {
    @State private var overlay = CatalogOverlay()
    @State private var showsSettings = false
    @State private var mentions = true
    @State private var replies = true
    @State private var followers = false

    var body: some View {
        Button("Notification Settings") { overlay.show { showsSettings = true } }
            .buttonStyle(.imPrimary)
            .catalogOverlay(overlay, isActive: showsSettings) {
                Color.clear.imSheet(isPresented: $showsSettings, title: "Notifications") {
                    ScrollView {
                        VStack(spacing: IMTheme.Spacing.lg) {
                            VStack(spacing: 0) {
                                Toggle("Mentions", isOn: $mentions)
                                    .toggleStyle(.imRow)
                                IMDivider(inset: IMTheme.Spacing.lg)
                                Toggle("Replies", isOn: $replies)
                                    .toggleStyle(.imRow)
                                IMDivider(inset: IMTheme.Spacing.lg)
                                Toggle("New followers", isOn: $followers)
                                    .toggleStyle(.imRow)
                            }
                            .imCard(elevation: .none)
                            VStack(spacing: 0) {
                                LabeledContent("Quiet hours", value: "10 PM – 7 AM")
                                IMDivider(inset: IMTheme.Spacing.lg)
                                LabeledContent("Sound", value: "Chime")
                                IMDivider(inset: IMTheme.Spacing.lg)
                                LabeledContent("Badge", value: "Unread count")
                            }
                            .labeledContentStyle(.imRow)
                            .imCard(elevation: .none)
                        }
                        .padding(IMTheme.Spacing.lg)
                    }
                }
            }
    }
}
