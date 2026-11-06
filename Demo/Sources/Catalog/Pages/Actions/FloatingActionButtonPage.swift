import SwiftUI
import iOSMtrls

struct FloatingActionButtonPage: View {
    static let entry = ComponentEntry(
        id: "floatingActionButton",
        category: .actions,
        title: "Floating Action Button",
        summary: "Moveable plus button that opens a scene's actions",
        systemImage: "plus.circle.fill",
        keywords: [
            "IMFloatingActionButton", "imFloatingActions", "FAB", "hub", "floating", "plus",
            "moveable", "drag", "IMActionGrid", "actions menu", "offset", "bottomInset",
        ]
    ) { FloatingActionButtonPage() }

    var body: some View {
        // The hub fills the scene it's attached to, so each demo gives it a
        // small scene on an edge-to-edge `.fill` band.
        ComponentPage(
            Self.entry,
            previewLayout: .fill, loadedLayout: .fill
        ) {
            HubStage()
        } loaded: {
            SceneFrame { InboxScreen() }
        }
    }

}

// Stand-ins for your own actions.
private func compose() {}
private func search() {}
private func archive() {}
private func delete() {}
private func more() {}

// MARK: - Catalog framing

/// Gives a hub a small scene to attach to, since `.imFloatingActions` fills
/// whatever it wraps: a fixed-height area. Hosted with `layout: .fill`,
/// which runs it edge to edge on a clipped `Surface.primary` band, so the
/// band is the scene.
private struct SceneFrame<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity)
            .frame(height: 380)
    }
}

/// The preview scene. `-catalogPresent preview` opens its menu.
private struct HubStage: View {
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero
    @State private var lastAction = "None yet"

    var body: some View {
        SceneFrame {
            VStack(spacing: IMTheme.Spacing.sm) {
                Text("Notes")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
                Text("Last action: \(lastAction)")
                    .font(.footnote)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .padding(.top, IMTheme.Spacing.xxl)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .imFloatingActions(isPresented: $showsMenu, offset: $fabOffset) {
                IMActionGrid {
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") {
                            showsMenu = false
                            lastAction = "Compose"
                        },
                        IMActionGridButton(systemImage: "magnifyingglass", title: "Search") {
                            showsMenu = false
                            lastAction = "Search"
                        }
                    )
                }
            }
        }
        .catalogAutoPresent($showsMenu)
    }
}

// MARK: - Loaded

private struct InboxScreen: View {
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero

    var body: some View {
        VStack(spacing: 0) {
            Text("Inbox")
                .font(.title2.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .padding(.top, IMTheme.Spacing.xxl)
            Spacer()
            IMDivider()
            HStack {
                IMIconButton(systemImage: "archivebox", accessibilityLabel: "Archive", action: archive)
                Spacer()
                IMIconButton(systemImage: "trash", accessibilityLabel: "Delete", action: delete)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .frame(height: IMFloatingActionButton.diameter)
            .background(IMTheme.Surface.primary)
        }
        .frame(maxWidth: .infinity)
        .imFloatingActions(
            isPresented: $showsMenu,
            offset: $fabOffset,
            alignment: .leading,
            bottomInset: IMFloatingActionButton.diameter + IMTheme.Spacing.lg,
            accessibilityLabel: "New message"
        ) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") {
                        showsMenu = false
                        compose()
                    },
                    IMActionGridButton(systemImage: "magnifyingglass", title: "Search") {
                        showsMenu = false
                        search()
                    }
                )
                IMActionGridRow(
                    IMActionGridButton(systemImage: "archivebox", title: "Archive") {
                        showsMenu = false
                        archive()
                    },
                    IMActionGridButton(systemImage: "trash", title: "Trash", role: .destructive) {
                        showsMenu = false
                        delete()
                    },
                    IMActionGridButton(systemImage: "ellipsis", title: "More") {
                        showsMenu = false
                        more()
                    }
                )
            }
        }
    }
}
