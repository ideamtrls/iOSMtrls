import SwiftUI
import iOSMtrls

struct EmptyStatePage: View {
    static let entry = ComponentEntry(
        id: "emptyState",
        category: .feedback,
        title: "Empty State",
        summary: "Icon, title, and optional action for no content",
        systemImage: "tray",
        keywords: ["IMEmptyState", "IMEmptyStateAction", "ContentUnavailableView", "no results", "blank slate", "placeholder", "zero state"]
    ) { EmptyStatePage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewEmptyState()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            IMEmptyState(
                "No Contacts",
                systemImage: "person.2",
                description: "Add people to start a conversation."
            ) {
                Button("Add Contact", action: addContact)
                    .buttonStyle(.imPrimary)
                Button("Import from Mail", action: importContacts)
                    .buttonStyle(.imGhost)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: .imBlock)
        }
    }

}

private func compose() {}
private func addContact() {}
private func importContacts() {}

private struct PreviewEmptyState: View {
    var body: some View {
        IMEmptyState(
            "No Messages",
            systemImage: "tray",
            description: "New messages will appear here.",
            action: .init(title: "Compose", systemImage: "square.and.pencil", action: compose)
        )
    }
}
