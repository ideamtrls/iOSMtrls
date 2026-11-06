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
            OverlayDemoLauncher("Open Sheet Demo") { FullHeightSheetScreen() }
        } loaded: {
            OverlayDemoLauncher("Open Notifications Demo") { NotificationsSheetScreen() }
        }
    }

}

// MARK: - Examples

private struct FullHeightSheetScreen: View {
    @State private var isEditing = false
    @State private var name = ""

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Text("Profile")
                .font(.title2.weight(.semibold))
            Button("Edit Profile") { isEditing = true }
                .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $isEditing) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                Text("Edit Profile")
                    .font(.title3.weight(.semibold))
                IMTextField(text: $name, placeholder: "Display name")
                Spacer()
                Button("Save") { isEditing = false }
                    .buttonStyle(.imPrimary)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .frame(maxHeight: .infinity)
        }
    }
}

private struct NotificationsSheetScreen: View {
    @State private var showsSettings = false
    @State private var mentions = true
    @State private var replies = true
    @State private var followers = false

    var body: some View {
        VStack {
            Button("Notification Settings") { showsSettings = true }
                .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $showsSettings, title: "Notifications", surface: .page) {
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
