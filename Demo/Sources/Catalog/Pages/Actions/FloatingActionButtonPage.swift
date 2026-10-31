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
        ],
        related: ["actionGrid", "actionGridButton", "actionsOverlay", "iconButton", "nowPlayingScene"]
    ) { FloatingActionButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .fill) {
            HubStage(alignment: .center, bottomInset: 0, isDisabled: false)
        } playground: {
            FloatingActionButtonPlayground()
        } examples: {
            ExampleGroup("Variants") {
                // The hub fills the scene it's attached to, so each example
                // gives it a small scene that fills the example's frame.
                Example("Hub with an actions menu", layout: .fill) {
                    SceneFrame { NotesScreen() }
                }
                Example("Resting on the leading edge", layout: .fill) {
                    SceneFrame { LeadingFABScreen() }
                }
            }

            ExampleGroup("Layouts") {
                Example("Lifted above a toolbar", layout: .fill) {
                    SceneFrame { ToolbarScreen() }
                }
            }

            ExampleGroup("States") {
                Example("Disabled while loading", layout: .fill) {
                    SceneFrame { LoadingScreen() }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("isPresented", type: "Binding<Bool>", ".imFloatingActions: whether the actions menu is showing. The button sets it to `true` on tap and fades out while it is."),
        .init("offset", type: "Binding<CGSize>", "The caller-owned drag position. Declare it in the scene root or an ancestor that outlives overlay changes, or the button snaps back to its resting spot whenever it remounts."),
        .init("alignment", type: "HorizontalAlignment", default: ".center", "Which edge the button rests against before any drag offset applies: `.leading`, `.center`, or `.trailing`."),
        .init("bottomInset", type: "CGFloat", default: "0", ".imFloatingActions only: lifts the resting button, for example above a batch-selection toolbar."),
        .init("accessibilityLabel", type: "String", default: "\"Show actions\"", "What VoiceOver reads. Required on `IMFloatingActionButton`; optional on the hub."),
        .init("menu", type: "@ViewBuilder () -> some View", ".imFloatingActions only: the menu content, normally an `IMActionGrid`. Presented as an `.imActionsOverlay` above the button."),
        .init("action", type: "() -> Void", "`IMFloatingActionButton` only: runs on a quick tap. The hub supplies its own that opens the menu."),
        .init(".disabled(_:)", type: "Bool", default: "false", "Apply after `.imFloatingActions` to stop the button taking taps and drags along with the scene. A `.disabled` inside the scene doesn't reach it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads `accessibilityLabel` as a button (“Show actions” on the hub). The long-press drag has no VoiceOver equivalent, but the button's position never blocks the action: activating it opens the same menu."),
        .dynamicType("The 56 pt circle and its plus glyph are fixed and don't scale with text size."),
        .touchTarget("56 pt across, above the 44 pt minimum."),
        .reduceMotion("The hub's fade-out while an overlay is up is instant with Reduce Motion on. The button never animates its position, so dragging and remounting look the same either way."),
    ]
}

// Stand-ins for your own actions.
private func compose() {}
private func search() {}
private func archive() {}

// MARK: - Catalog framing

/// Gives a hub a small scene to attach to, since `.imFloatingActions` fills
/// whatever it wraps: a fixed-height area on the page substrate. Hosted on a
/// `.fill` stage, which frames and clips it, so the stage's edge is the
/// scene's edge.
private struct SceneFrame<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity)
            .frame(height: 380)
            .background(IMTheme.Surface.page)
    }
}

/// The preview and playground scene, driven by the playground's options.
private struct HubStage: View {
    let alignment: HorizontalAlignment
    let bottomInset: CGFloat
    let isDisabled: Bool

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
                Text("Tap the button for the menu. Press and hold to move it.")
                    .font(.footnote)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .padding(.top, IMTheme.Spacing.xxl)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .imFloatingActions(
                isPresented: $showsMenu,
                offset: $fabOffset,
                alignment: alignment,
                bottomInset: bottomInset
            ) {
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
            .disabled(isDisabled)
        }
        // `-catalogPresent preview` (or `playground`) opens the menu.
        .catalogAutoPresent($showsMenu)
    }
}

// MARK: - Examples

// example: Hub with an actions menu
private struct NotesScreen: View {
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero

    var body: some View {
        VStack {
            Text("Notes")
                .font(.title2.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .padding(.top, IMTheme.Spacing.xxl)
            Spacer()
        }
        .frame(maxWidth: .infinity)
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
                    IMActionGridButton(systemImage: "archivebox", title: "Archive") {
                        showsMenu = false
                        archive()
                    },
                    IMActionGridButton(systemImage: "trash", title: "Trash", role: .destructive) {
                        showsMenu = false
                    },
                    IMActionGridButton(systemImage: "ellipsis", title: "More") {
                        showsMenu = false
                    }
                )
            }
        }
    }
}
// end example

// example: Resting on the leading edge
private struct LeadingFABScreen: View {
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero

    var body: some View {
        Color.clear
            .imFloatingActions(
                isPresented: $showsMenu,
                offset: $fabOffset,
                alignment: .leading,
                accessibilityLabel: "New note"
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
                }
            }
    }
}
// end example

// example: Lifted above a toolbar
private struct ToolbarScreen: View {
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            HStack {
                IMIconButton(systemImage: "archivebox", accessibilityLabel: "Archive", action: archive)
                Spacer()
                IMIconButton(systemImage: "trash", accessibilityLabel: "Delete", action: archive)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .frame(height: 56)
            .background(IMTheme.Surface.primary)
        }
        .imFloatingActions(isPresented: $showsMenu, offset: $fabOffset, bottomInset: 72) {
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
// end example

// example: Disabled while loading
private struct LoadingScreen: View {
    @State private var showsMenu = false
    @State private var fabOffset: CGSize = .zero
    @State private var isLoading = true

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Toggle("Loading", isOn: $isLoading)
                .toggleStyle(.imRow)
                .padding(.top, IMTheme.Spacing.xl)
            Spacer()
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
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
            }
        }
        .disabled(isLoading)
    }
}
// end example

// MARK: - Playground

/// Alignment, bottom inset, and disabled, live on the hub.
private struct FloatingActionButtonPlayground: View {
    @State private var alignment = Placement.center
    @State private var liftsAboveToolbar = false
    @State private var isDisabled = false

    var body: some View {
        Playground(layout: .fill) {
            HubStage(
                alignment: alignment.value,
                bottomInset: liftsAboveToolbar ? 72 : 0,
                isDisabled: isDisabled
            )
            .id(alignment)
        } controls: {
            PlaygroundRow("Alignment") {
                IMSegmentedControl(
                    selection: $alignment,
                    options: Placement.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            Toggle("Bottom inset", isOn: $liftsAboveToolbar)
                .toggleStyle(.imRow)
            Toggle("Disabled", isOn: $isDisabled)
                .toggleStyle(.imRow)
        } code: {
            "content"
            "    .imFloatingActions("
            "        isPresented: $showsMenu,"
            if alignment != .center || liftsAboveToolbar {
                "        offset: $fabOffset,"
            } else {
                "        offset: $fabOffset"
            }
            if alignment != .center {
                if liftsAboveToolbar {
                    "        alignment: .\(alignment.accessor),"
                } else {
                    "        alignment: .\(alignment.accessor)"
                }
            }
            if liftsAboveToolbar {
                "        bottomInset: 72"
            }
            "    ) {"
            "        IMActionGrid { /* rows */ }"
            "    }"
            if isDisabled {
                "    .disabled(true)"
            }
        }
    }

    enum Placement: CaseIterable {
        case leading, center, trailing

        var title: String {
            switch self {
            case .leading: "Leading"
            case .center: "Center"
            case .trailing: "Trailing"
            }
        }

        var accessor: String {
            switch self {
            case .leading: "leading"
            case .center: "center"
            case .trailing: "trailing"
            }
        }

        var value: HorizontalAlignment {
            switch self {
            case .leading: .leading
            case .center: .center
            case .trailing: .trailing
            }
        }
    }
}
