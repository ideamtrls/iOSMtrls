import SwiftUI
import iOSMtrls

struct ActionGridPage: View {
    static let entry = ComponentEntry(
        id: "actionGrid",
        category: .actions,
        title: "Action Grid",
        summary: "Bottom-anchored rows of two to four tiles",
        systemImage: "square.grid.2x2",
        keywords: ["IMActionGrid", "IMActionGridRow", "IMActionGridButton", "menu", "tiles", "imActionsOverlay", "FAB menu", "arity"],
        related: ["actionGridButton", "floatingActionButton", "actionsOverlay", "photosScene", "musicScene"]
    ) { ActionGridPage() }

    var body: some View {
        // The grid carries its own side and bottom insets and floats its own
        // tiles, so its preview and examples run edge to edge (`.wide`), the
        // way it spans a screen.
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .wide) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "square.and.pencil", title: "Compose", action: compose),
                    IMActionGridButton(systemImage: "magnifyingglass", title: "Search", action: search)
                )
                IMActionGridRow(
                    IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed", action: openFeed),
                    IMActionGridButton(systemImage: "bell", title: "Alerts", action: openAlerts),
                    IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit", action: signOut)
                )
            }
        } examples: {
            ExampleGroup("Variants") {
                Example("Row of two", layout: .wide) {
                    IMActionGrid {
                        IMActionGridRow(
                            IMActionGridButton(systemImage: "square.and.pencil", title: "Compose", action: compose),
                            IMActionGridButton(systemImage: "magnifyingglass", title: "Search", action: search)
                        )
                    }
                }
                Example("Row of three", layout: .wide) {
                    IMActionGrid {
                        IMActionGridRow(
                            IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed", action: openFeed),
                            IMActionGridButton(systemImage: "bell", title: "Alerts", action: openAlerts),
                            IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit", action: signOut)
                        )
                    }
                }
                Example("Row of four", layout: .wide) {
                    IMActionGrid {
                        IMActionGridRow(
                            IMActionGridButton(systemImage: "square.and.arrow.down", title: "Save", action: compose),
                            IMActionGridButton(systemImage: "plus.square.on.square", title: "Duplicate", action: compose),
                            IMActionGridButton(systemImage: "pin", title: "Pin", action: compose),
                            IMActionGridButton(systemImage: "ellipsis", title: "More", action: compose)
                        )
                    }
                }
            }

            ExampleGroup("Layouts") {
                Example("Stacked rows", layout: .wide) {
                    IMActionGrid {
                        IMActionGridRow(
                            IMActionGridButton(systemImage: "square.and.pencil", title: "Compose", action: compose),
                            IMActionGridButton(systemImage: "magnifyingglass", title: "Search", action: search)
                        )
                        IMActionGridRow(
                            IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed", action: openFeed),
                            IMActionGridButton(systemImage: "bell", title: "Alerts", action: openAlerts),
                            IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit", action: signOut)
                        )
                    }
                }
            }

            if !LaunchOptions.hidesLaunchers {
                ExampleGroup("Composition") {
                    Example("In an actions overlay") {
                        OverlayDemoLauncher { NotesScreen() }
                    }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("rows", type: "@ViewBuilder () -> some View", "IMActionGrid: one or more `IMActionGridRow`s, top to bottom. They sit at the bottom of the available space, `spacing.md` apart, inset `spacing.lg` from the sides and `spacing.xxl` off the bottom edge."),
        .init("_ a, _ b, _ c, _ d", type: "some View", "IMActionGridRow: exactly two, three, or four tiles, normally `IMActionGridButton`s. Any other count doesn't compile."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the spacing between rows and tiles and from the edges."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The grid adds no element of its own. Each tile is read as a button, in row order. Inside an `.imActionsOverlay` the overlay is a modal and VoiceOver's escape gesture dismisses it."),
        .dynamicType("Tiles keep a fixed 76 pt height with one-line captions that truncate, so long titles or large text sizes cut the label. Keep titles to a word or two."),
        .reduceMotion("No motion of its own. The `.imActionsOverlay` that presents it fades in with a gentle ease, the same with Reduce Motion on."),
    ]
}

// Stand-ins for your own actions.
private func compose() {}
private func search() {}
private func openFeed() {}
private func openAlerts() {}
private func signOut() {}

private struct NotesScreen: View {
    @State private var showsMenu = false

    var body: some View {
        Button("Show Menu") {
            showsMenu = true
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imActionsOverlay(isPresented: $showsMenu) {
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
    }
}
