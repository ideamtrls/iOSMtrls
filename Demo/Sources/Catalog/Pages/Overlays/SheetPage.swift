import SwiftUI
import iOSMtrls

struct SheetPage: View {
    static let entry = ComponentEntry(
        id: "sheet",
        category: .overlays,
        title: "Sheet",
        summary: "Bottom sheet over unblurred content",
        systemImage: "rectangle.bottomthird.inset.filled",
        keywords: ["imSheet", "IMSheetHeight", "bottom sheet", "modal", "item", "isPresented", "grabber", "title", "IMSheetSurface", "surface", "page", "imDiscardGuard", "discard changes"]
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

private struct ShowSheet: View {
    @State private var overlay = CatalogOverlay()
    @State private var isEditing = false
    @State private var name = ""

    var body: some View {
        Button("Show Sheet") { overlay.show { isEditing = true } }
            .buttonStyle(.imPrimary)
            .catalogOverlay(overlay, isActive: isEditing) {
                Color.clear.imSheet(isPresented: $isEditing, title: "Edit Profile") {
                    VStack(spacing: IMTheme.Spacing.lg) {
                        IMTextField(text: $name, placeholder: "Display name")
                            .imCard()
                        Spacer()
                        Button("Save") { isEditing = false }
                            .buttonStyle(.imPrimary)
                    }
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .frame(maxHeight: .infinity)
                }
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
                Color.clear.imSheet(isPresented: $showsSettings, title: "Notifications", surface: .page) {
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
