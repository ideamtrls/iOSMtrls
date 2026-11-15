import SwiftUI
import iOSMtrls

struct ActionGridButtonPage: View {
    static let entry = ComponentEntry(
        id: "actionGridButton",
        category: .actions,
        title: "Action Grid Button",
        summary: "Big icon-over-title tile for action menus",
        systemImage: "square.grid.2x2.fill",
        keywords: ["IMActionGridButton", "tile", "menu", "filter", "active", "destructive", "elevation", "imActionsOverlay", "frosted", "frost", "IMSurfaceFill"]
    ) { ActionGridButtonPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share", action: share)
                IMActionGridButton(systemImage: "doc.on.doc", title: "Copy", action: copy)
                IMActionGridButton(systemImage: "pin", title: "Pin", action: pin)
            }
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedFilterTiles()

                MailboxTiles()
            }
        }
    }

}

// Stand-ins for your own actions.
private func share() {}
private func copy() {}
private func pin() {}
private func delete() {}
private func move() {}
private func openStorage() {}

private struct MailboxTiles: View {
    @State private var filter = Filter.all

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "line.3.horizontal.decrease", title: "All", active: filter == .all) {
                    filter = .all
                }
                IMActionGridButton(systemImage: "star", title: "Starred", active: filter == .starred) {
                    filter = .starred
                }
                IMActionGridButton(systemImage: "archivebox", title: "Archived", active: filter == .archived) {
                    filter = .archived
                }
            }
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(accessibilityLabel: "Storage, 80 percent full", action: openStorage) {
                    VStack(spacing: IMTheme.Spacing.xs) {
                        Text("80%")
                            .font(.title3.weight(.semibold))
                        Text("Storage")
                            .font(.caption)
                    }
                }
                IMActionGridButton(systemImage: "folder", title: "Move", action: move)
                    .disabled(true)
                IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive, action: delete)
            }
        }
    }

    private enum Filter {
        case all, starred, archived
    }
}

/// Filter tiles over a photo: frosted, the chosen one in the accent.
private struct FrostedFilterTiles: View {
    @State private var filter = "all"

    var body: some View {
        FrostedOverArt {
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "line.3.horizontal.decrease", title: "All", active: filter == "all") {
                    filter = "all"
                }
                IMActionGridButton(systemImage: "star", title: "Starred", active: filter == "starred") {
                    filter = "starred"
                }
                IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive, action: delete)
            }
        }
    }
}
