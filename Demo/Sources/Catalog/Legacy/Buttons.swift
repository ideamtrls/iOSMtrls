import SwiftUI
import iOSMtrls

struct LegacyButtonStylesPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "buttonStyles",
        section: .buttons,
        title: "Button Styles",
        tileTitle: "Styles",
        subtitle: "Button style variants",
        intro: "Three button styles for the three weight levels: .imPrimary (filled), .imSecondary (outlined), .imGhost (no fill). Apply via .buttonStyle(.imPrimary) on any SwiftUI Button.",
        systemImage: "hand.tap"
    ) { LegacyButtonStylesPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Variants") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.md) {
                        Button("Primary") {}.buttonStyle(.imPrimary)
                        Button("Secondary") {}.buttonStyle(.imSecondary)
                        Button("Ghost") {}.buttonStyle(.imGhost)
                    }
                    HStack(spacing: IMTheme.Spacing.md) {
                        Button("Disabled") {}.buttonStyle(.imPrimary).disabled(true)
                        Button("Delete", role: .destructive) {}.buttonStyle(.imPrimary)
                        Button("Delete", role: .destructive) {}.buttonStyle(.imGhost)
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMCardButtonPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imCardButton",
        section: .buttons,
        title: "Card Button",
        tileTitle: "Card",
        subtitle: "Compact button for card rows",
        intro: "Icon-first compact button that lives inside a card\'s action row. Deliberately flat — the surrounding .imCard() already supplies fill and elevation. IMCardActionRow encodes the canonical arrangement: count-labeled buttons cluster leading, a Spacer separates them, and icon-only buttons cluster trailing with share before ellipsis.",
        systemImage: "checkmark.circle"
    ) { LegacyIMCardButtonPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMCardButton(systemImage: "heart", accessibilityLabel: "Like") {}
                        IMCardButton(systemImage: "bubble.right", accessibilityLabel: "Reply") {}
                        Spacer()
                        IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share") {}
                        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Action Row") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    Text("A post with a couple of interactions on it.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                    IMCardActionRow {
                        IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply") {}
                        IMCardButton(
                            systemImage: "heart.fill",
                            label: "48",
                            active: true,
                            activeTint: IMTheme.Semantic.destructive,
                            accessibilityLabel: "Liked"
                        ) {}
                        Spacer()
                        IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share") {}
                        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMIconButtonPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imIconButton",
        section: .buttons,
        title: "Icon Button",
        tileTitle: "Icon",
        subtitle: "Bare icon, full tap target",
        intro: "Bare icon with a proper 44pt tap target. Primary text color, no fill, no chrome — use anywhere a tappable SF Symbol belongs (transport controls, inline affordances).",
        systemImage: "ellipsis.circle"
    ) { LegacyIMIconButtonPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: 0) {
                        IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle") {}
                        Spacer()
                        IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous") {}
                        Spacer()
                        IMIconButton(systemImage: "play.fill", accessibilityLabel: "Play") {}
                        Spacer()
                        IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next") {}
                        Spacer()
                        IMIconButton(systemImage: "repeat", accessibilityLabel: "Repeat") {}
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Sizes") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(alignment: .center, spacing: IMTheme.Spacing.lg) {
                        IMIconButton(systemImage: "play.fill", size: .large, accessibilityLabel: "Large") {}
                        IMIconButton(systemImage: "play.fill", size: .medium, accessibilityLabel: "Medium") {}
                        IMIconButton(systemImage: "play.fill", size: .small, accessibilityLabel: "Small") {}
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "States") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.lg) {
                        IMIconButton(systemImage: "shuffle", accessibilityLabel: "Active") {}
                        IMIconButton(systemImage: "shuffle", active: false, accessibilityLabel: "Inactive") {}
                        IMIconButton(systemImage: "shuffle", accessibilityLabel: "Disabled") {}
                            .disabled(true)
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Badges") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.lg) {
                        IMIconButton(
                            systemImage: "repeat",
                            badge: .count(1),
                            accessibilityLabel: "Repeat one"
                        ) {}
                        IMIconButton(
                            systemImage: "bell",
                            badge: .dot,
                            accessibilityLabel: "Unread"
                        ) {}
                        IMIconButton(
                            systemImage: "envelope",
                            badge: .count(12),
                            badgeTint: IMTheme.Semantic.destructive,
                            accessibilityLabel: "Inbox"
                        ) {}
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMActionGridButtonPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imActionGridButton",
        section: .buttons,
        title: "Action Buttons",
        tileTitle: "Actions",
        subtitle: "Tile button for action grids",
        intro: "Tile-shaped button for the grids that live inside a IMActionsOverlay. Composes an icon, a short label, and an optional destructive role. Grid rows hold exactly 2, 3, or 4 tiles.",
        systemImage: "square.grid.2x2"
    ) { LegacyIMActionGridButtonPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            // One row at each legal width — grid rows hold exactly 2, 3, or 4
            // tiles. The destructive and disabled states ride along in the
            // wider rows.
            legacyCatalogGroup(title: "Rows") {
                VStack(spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share") {}
                        IMActionGridButton(systemImage: "doc.on.doc", title: "Copy") {}
                    }
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMActionGridButton(systemImage: "arrowshape.turn.up.left", title: "Reply") {}
                        IMActionGridButton(systemImage: "pin", title: "Pin") {}
                        IMActionGridButton(systemImage: "trash.fill", title: "Delete", role: .destructive) {}
                    }
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMActionGridButton(systemImage: "square.and.arrow.down", title: "Save") {}
                        IMActionGridButton(systemImage: "plus.square.on.square", title: "Duplicate") {}
                        IMActionGridButton(systemImage: "lock.fill", title: "Locked") {}
                            .disabled(true)
                        IMActionGridButton(systemImage: "ellipsis", title: "More") {}
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMFloatingActionButtonPage: View {
    @State private var fabOffset: CGSize = .zero
    @State private var hubOffset: CGSize = .zero
    @State private var hubMenuVisible = false
    @State private var lastHubAction = "—"

    @MainActor static let entry = LegacyComponentEntry(
        id: "imFloatingActionButton",
        section: .buttons,
        title: "Floating Action Button",
        tileTitle: "FAB",
        subtitle: "Moveable primary-action button",
        intro: "Persistent affordance that triggers the screen\'s primary action. Always moveable — quick tap fires the action, long-press lifts the button and drags it. No static mode.",
        systemImage: "plus.circle.fill"
    ) { LegacyIMFloatingActionButtonPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                VStack(spacing: IMTheme.Spacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: IMTheme.Radius.md)
                            .fill(IMTheme.Surface.primary.opacity(0.4))
                            .frame(height: 160)
                        VStack {
                            Spacer()
                            IMFloatingActionButton(
                                offset: $fabOffset,
                                accessibilityLabel: "Demo"
                            ) {}
                        }
                        .frame(height: 160)
                    }
                    .padding(.horizontal, IMTheme.Spacing.lg)

                    Text("Tap to fire the action; long-press to lift and drag.")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                }
            }

            legacyCatalogGroup(title: "Hub") {
                Text("Last action: \(lastHubAction)")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        // The blessed presentation: the hub renders the FAB above the whole
        // page and presents its menu above the FAB.
        .imFloatingActions(isPresented: $hubMenuVisible, offset: $hubOffset) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") {
                        hubMenuVisible = false
                        lastHubAction = "Compose"
                    },
                    IMActionGridButton(systemImage: "magnifyingglass", title: "Search") {
                        hubMenuVisible = false
                        lastHubAction = "Search"
                    }
                )
            }
        }
    }
}

struct LegacyIMFormActionsPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imFormActions",
        section: .buttons,
        title: "Form Actions",
        tileTitle: "Form",
        subtitle: "Save / Delete form footer row",
        intro: "The paired action row that closes a form sheet: a disable-aware primary commit button, plus — for edit sheets — a destructive secondary beside it. Both fill the surface body of a filled button style, so one HStack splits them into equal widths.",
        systemImage: "checkmark.rectangle.stack"
    ) { LegacyIMFormActionsPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Save only") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    IMFormActions {
                        Button("Save") {}
                    }
                    IMFormActions {
                        Button("Save") {}
                            .disabled(true)
                    }
                    Text("Second row: Save .disabled(true)")
                        .font(.caption.monospaced())
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                .imCard(padding: .imBlock)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Delete & Save") {
                IMFormActions {
                    Button("Save") {}
                } destructive: {
                    Button("Delete", role: .destructive) {}
                }
                .imCard(padding: .imBlock)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

enum LegacyButtonsPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyButtonStylesPage.entry,
        LegacyIMFormActionsPage.entry,
        LegacyIMIconButtonPage.entry,
        LegacyIMCardButtonPage.entry,
        LegacyIMActionGridButtonPage.entry,
        LegacyIMFloatingActionButtonPage.entry,
    ]
}
