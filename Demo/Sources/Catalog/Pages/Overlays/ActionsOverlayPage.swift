import SwiftUI
import iOSMtrls

struct ActionsOverlayPage: View {
    static let entry = ComponentEntry(
        id: "actionsOverlay",
        category: .overlays,
        title: "Actions Overlay",
        summary: "Blurred layer holding a grid of actions",
        systemImage: "square.grid.3x3.fill",
        keywords: ["imActionsOverlay", "IMActionGrid", "IMActionGridRow", "IMActionGridButton", "share sheet", "blur", "scrim"],
        related: ["actionGrid", "actionGridButton", "floatingActionButton", "alert", "galleryScene"]
    ) { ActionsOverlayPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            OverlayDemoLauncher("Open Actions Demo") { ShareActionsScreen() }
        } examples: {
            ExampleGroup("Layouts") {
                Example("Three tiles per row") {
                    OverlayDemoLauncher { ShareActionsScreen() }
                }
                Example("Mixed rows with a destructive tile") {
                    OverlayDemoLauncher { PhotoActionsScreen() }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "isPresented", type: "Binding<Bool>",
            "Shows the overlay while `true`. Tap-outside, a downward drag, or the VoiceOver escape gesture sets it to `false`."
        ),
        .init(
            "content", type: "() -> some View",
            "What sits on the blurred backdrop, usually an `IMActionGrid` of `IMActionGridRow`s. Rows hold exactly 2, 3, or 4 `IMActionGridButton` tiles."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The backdrop is marked modal, so VoiceOver skips the content behind it. The two-finger scrub (or hardware Esc) dismisses the overlay. Each tile reads its title as a button."),
        .dynamicType("Tile titles are single-line captions and tile height is fixed, so very large text truncates the label. Keep titles short."),
        .reduceMotion("The whole backdrop fades in and out as one, which already suits Reduce Motion. Drag-to-dismiss tracks 1:1 and the settle softens."),
        .touchTarget("Tiles fill their share of the row, far above 44 pt."),
    ]
}

// MARK: - Examples

// example: Three tiles per row
private struct ShareActionsScreen: View {
    @State private var showsActions = false

    var body: some View {
        Button("Share") { showsActions = true }
            .buttonStyle(.imPrimary)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .imActionsOverlay(isPresented: $showsActions) {
                IMActionGrid {
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "message", title: "Message") { showsActions = false },
                        IMActionGridButton(systemImage: "envelope", title: "Mail") { showsActions = false },
                        IMActionGridButton(systemImage: "link", title: "Copy Link") { showsActions = false }
                    )
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "airplayaudio", title: "AirPlay") { showsActions = false },
                        IMActionGridButton(systemImage: "square.and.arrow.down", title: "Save") { showsActions = false },
                        IMActionGridButton(systemImage: "printer", title: "Print") { showsActions = false }
                    )
                }
            }
    }
}
// end example

// example: Mixed rows with a destructive tile
private struct PhotoActionsScreen: View {
    @State private var showsActions = false

    var body: some View {
        Button("Photo Actions") { showsActions = true }
            .buttonStyle(.imPrimary)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .imActionsOverlay(isPresented: $showsActions) {
                IMActionGrid {
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "heart", title: "Favorite", active: true) { showsActions = false },
                        IMActionGridButton(systemImage: "rectangle.stack.badge.plus", title: "Add to Album") { showsActions = false }
                    )
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "crop", title: "Crop") { showsActions = false },
                        IMActionGridButton(systemImage: "slider.horizontal.3", title: "Adjust") { showsActions = false },
                        IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) { showsActions = false }
                    )
                }
            }
    }
}
// end example
