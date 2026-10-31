import SwiftUI
import iOSMtrls

struct LegacyIMCardPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imCard",
        section: .frames,
        title: "Card",
        subtitle: "The foundational surface card",
        intro: "The surface-card visual (Surface.primary fill + rounded corners + low elevation) exposed as a one-line modifier. The visual foundation other primitives compose on.",
        systemImage: "rectangle.fill"
    ) { LegacyIMCardPage() }

    @State private var nestedFieldText: String = "Caret stays inside the parent card"
    @State private var nestedToggle: Bool = true

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                Text("The rain held off until evening, which gave the field crew a clean window to finish surveying the eastern fence line. By the time the first drops landed everyone was packed up and on the road back, comparing notes about which posts would need replacing before winter.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard()
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }

            // Widgets (text fields, toggles, pickers, etc.) are flat by nature —
            // they never self-card and always get their surface from the container.
            // Only the nested inner `.imCard(padding: .imBlock)` block below
            // demonstrates `\.imSurfaceStyle` environment demotion: the nested
            // card loses its shadow and rounded corners because the parent card
            // sets the environment to `.flat`.
            legacyCatalogGroup(title: "Nested") {
                VStack(spacing: IMTheme.Spacing.md) {
                    IMTextField(text: $nestedFieldText, placeholder: "")
                    Toggle("Notifications", isOn: $nestedToggle).toggleStyle(.imRow)
                    Text("Nested card — demoted via \\.imSurfaceStyle: no shadow, no rounded corners, flush against the parent's interior.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                }
                .imCard(padding: .imBlock)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMSectionPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imSection",
        section: .frames,
        title: "Section",
        subtitle: "Header, card & footer in one",
        intro: "Bundles IMSectionHeader + .imCard + an optional footer caption into one call. The escape hatch for the every-screen \"header + card + footnote\" pattern.",
        systemImage: "list.bullet.below.rectangle"
    ) { LegacyIMSectionPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            // IMSection carries its own header (and optional footer), so the
            // sections sit directly under the page title. Wrapping them in
            // another titled group would stack a second header on top.
            IMSection("Flat", style: .flat) {
                Text("Body copy sits below the header on a flat surface fill — no card chrome to compete with the reading rhythm.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            IMSection(
                "Card",
                footer: "IMSection bundles IMSectionHeader + .imCard + footer."
            ) {
                Text("Used for any titled group of related content. The header sits inset from the screen edge; the card stretches inside that inset so it lines up with other imCard blocks on the page.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct LegacyIMPanelPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imPanel",
        section: .frames,
        title: "Panel",
        subtitle: "Detail panel on the nav stack",
        intro: "Detail view pushed onto the enclosing navigation stack, chromed with a floating title bar — a centered title over a leading back chip. Requires a NavigationStack; the back chip and the system edge-swipe both pop it. The flatter cousin to IMSheet.",
        systemImage: "sidebar.trailing"
    ) { LegacyIMPanelPage() }

    @State private var showPanel = false

    private let rows: [PanelRow] = [
        .init(id: 1, title: "Item one",   subtitle: "IMPanel hosts arbitrary content"),
        .init(id: 2, title: "Item two",   subtitle: "Same surface treatment as the catalog"),
        .init(id: 3, title: "Item three", subtitle: "Scrollable when the content overflows"),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                Button("Open panel") { showPanel = true }
                    .buttonStyle(.imSecondary)
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        // Pushes onto the catalog's own NavigationStack, so the panel arrives
        // as a native navigation destination with a real back gesture. The
        // chrome is transparent, so the panel supplies its own page fill.
        .imPanel(isPresented: $showPanel, title: "Panel") {
            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                    IMSection("Text", style: .flat) {
                        Text("Tapping \"Open panel\" pushed this view onto the navigation stack. Tap the back chip in the title bar, or swipe in from the leading edge, to go back.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.primary)
                    }

                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        IMSectionHeader("List")
                            .padding(.horizontal, IMTheme.Spacing.lg)
                        VStack(spacing: 0) {
                            ForEach(rows, id: \.id) { item in
                                IMListRow(
                                    title: item.title,
                                    subtitle: item.subtitle,
                                    leading: { Image(systemName: "\(item.id).circle.fill").foregroundStyle(.tint) }
                                )
                            }
                        }
                    }
                }
                .padding(.vertical, IMTheme.Spacing.lg)
            }
            .background(IMTheme.Surface.page)
        }
    }

    private struct PanelRow: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
    }
}

struct LegacyDisclosureGroupCardPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "disclosureGroupCard",
        section: .frames,
        title: "Disclosure",
        subtitle: "Expandable card with chevron",
        intro: "Surface-card framing for SwiftUI's DisclosureGroup. Rotating chevron header that toggles a content slot below, all inside one .imCard().",
        systemImage: "chevron.down.circle.fill"
    ) { LegacyDisclosureGroupCardPage() }

    @State private var flatExpanded = true
    @State private var flatStrict = true
    @State private var cardExpanded = true
    @State private var cardStrict = true
    @State private var nestedExpanded = true
    @State private var nestedStrict = true

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Flat") {
                legacyCatalogFlatDemo {
                    DisclosureGroup("Advanced", isExpanded: $flatExpanded) {
                        Toggle("Strict mode", isOn: $flatStrict).toggleStyle(.imRow)
                    }
                    .disclosureGroupStyle(.imCard)
                }
            }

            legacyCatalogGroup(title: "Card") {
                DisclosureGroup("Advanced", isExpanded: $cardExpanded) {
                    Toggle("Strict mode", isOn: $cardStrict).toggleStyle(.imRow)
                }
                .disclosureGroupStyle(.imCard)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Nested") {
                DisclosureGroup("Advanced", isExpanded: $nestedExpanded) {
                    Toggle("Strict mode", isOn: $nestedStrict).toggleStyle(.imRow)
                }
                .disclosureGroupStyle(.imCard)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMToolbarPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imToolbar",
        section: .frames,
        title: "Toolbar",
        subtitle: "Top bar with title & actions",
        intro: "Top bar with a centered title and optional leading + trailing IMToolbarButtons. Replaces SwiftUI\'s stock navigation bar when you want the iOSMtrls look on a non-navigation screen.",
        systemImage: "rectangle.topthird.inset.filled"
    ) { LegacyIMToolbarPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Variants") {
                VStack(spacing: IMTheme.Spacing.md) {
                    IMToolbar(title: "Inbox") {
                        IMToolbarButton(systemImage: "line.3.horizontal", accessibilityLabel: "Menu") {}
                    } trailing: {
                        IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose") {}
                    }

                    IMToolbar(title: "Title only")

                    IMToolbar {
                        IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back") {}
                    } trailing: {
                        IMToolbarButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
                    }
                }
            }
        }
    }
}

enum LegacyFramesPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyIMCardPage.entry,
        LegacyIMSectionPage.entry,
        LegacyIMToolbarPage.entry,
        LegacyIMPanelPage.entry,
        LegacyDisclosureGroupCardPage.entry,
    ]
}
