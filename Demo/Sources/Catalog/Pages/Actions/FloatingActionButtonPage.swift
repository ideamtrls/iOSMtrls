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
            "imFloatingActionsClearance", "views", "imKeepsPlace", "solid",
        ]
    ) { FloatingActionButtonPage() }

    var body: some View {
        // The hub fills the scene it's attached to, so each demo gives it a
        // small scene of its own: the Preview's on an edge-to-edge `.fill`
        // band; in the Loaded demo, a photo, then the mail scene on a band
        // it paints itself.
        ComponentPage(
            Self.entry,
            previewLayout: .fill, loadedLayout: .fullBleed
        ) {
            HubStage()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                ComposeOverArt()
                    .padding(.horizontal, StageLayout.pageGutter)

                MailScene()
                    .background(IMTheme.Surface.primary)
                    .clipped()
            }
        }
    }

}

// Stand-ins for your own actions.
private func compose() {}
private func search() {}

// MARK: - Catalog framing

/// Gives a hub a small scene to attach to, since `.imFloatingActions` fills
/// whatever it wraps: a fixed-height area, edge to edge on a clipped
/// `Surface.primary` band (the Preview's `.fill` stage, or the Loaded mail
/// scene's own), so the band is the scene.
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

/// The + over a photo in a frosted app: solid there too, so it never shows
/// the art through it. The whole photo is the hub's scene, so the menu the +
/// opens covers it to its rounded corners.
private struct ComposeOverArt: View {
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero

    var body: some View {
        FrostedOverArt {
            Color.clear
        }
        .frame(height: 220)
        // The + rests the photo's padding above its bottom edge.
        .imFloatingActions(isPresented: $showsMenu, offset: $fabOffset, bottomInset: IMTheme.Spacing.lg) {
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
            }
        }
        // Frosted like the photo, with the menu kept inside its corners.
        .imTokens { $0.surfaceFill = .frosted }
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}

/// The mail app's two root views, which its menu switches between.
private enum Mailbox {
    case inbox, archive
}

/// A mail app's scene with two views: the menu holds Compose and Search,
/// then Inbox and Archive, the current one ringed. Each view keeps its
/// place, its scroll included, while the other shows.
/// `-catalogPresent loaded` opens its menu.
private struct MailScene: View {
    @State private var mailbox = Mailbox.inbox
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero

    var body: some View {
        SceneFrame {
            ZStack {
                MailboxView(title: "Inbox", messages: inboxMessages)
                    .imKeepsPlace(isShowing: mailbox == .inbox)
                MailboxView(title: "Archive", messages: archivedMessages)
                    .imKeepsPlace(isShowing: mailbox == .archive)
            }
            .imFloatingActions(isPresented: $showsMenu, offset: $fabOffset) {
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
                        viewTile(.inbox, systemImage: "tray", title: "Inbox"),
                        viewTile(.archive, systemImage: "archivebox", title: "Archive")
                    )
                }
            }
        }
        .catalogAutoPresent($showsMenu)
    }

    /// A tile that swaps in one of the views, ringed while it shows. The
    /// menu's dismissal stays outside the switch so its fade plays.
    private func viewTile(_ view: Mailbox, systemImage: String, title: String) -> IMActionGridButton<IMActionGridButtonStringLabel> {
        IMActionGridButton(systemImage: systemImage, title: title, active: mailbox == view) {
            imInstantSwitch { mailbox = view }
            showsMenu = false
        }
    }
}

/// One mailbox: its title over its messages, which scroll under the +.
private struct MailboxView: View {
    let title: String
    let messages: [Message]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                IMPageHeader(title)
                    .padding(.horizontal, IMTheme.Spacing.lg)
                VStack(spacing: 0) {
                    ForEach(Array(messages.enumerated()), id: \.offset) { index, message in
                        if index > 0 {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                        IMListRow(title: message.sender, subtitle: message.subject)
                    }
                }
            }
            .padding(.top, IMTheme.Spacing.lg)
        }
        .imFloatingActionsClearance()
    }
}

private struct Message {
    let sender: String
    let subject: String
}

private let inboxMessages = [
    Message(sender: "Maya Chen", subject: "Harbor survey notes"),
    Message(sender: "Tom Okafor", subject: "Lunch on Thursday?"),
    Message(sender: "Priya Raman", subject: "Draft for your review"),
    Message(sender: "Leo Park", subject: "Tickets for Saturday"),
    Message(sender: "Ana Silva", subject: "Photos from the trip"),
    Message(sender: "Sam Reed", subject: "Quarterly report"),
]

private let archivedMessages = [
    Message(sender: "Nora Hale", subject: "Welcome to the team"),
    Message(sender: "Ben Ito", subject: "Your order has shipped"),
    Message(sender: "Maya Chen", subject: "Kickoff agenda"),
]
