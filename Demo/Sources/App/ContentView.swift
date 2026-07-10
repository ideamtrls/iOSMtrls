import SwiftUI
import iOSMtrls

struct ContentView: View {
    // Path-driven so tile buttons can push entries from an action closure;
    // the Scenes band's cards route through the same `open`.
    @State private var path = NavigationPath()
    // Scenes present as full-screen covers, not pushes: each scene owns a
    // `NavigationStack` for its panels, and a NavigationStack cannot be
    // *pushed* inside another one (UIKit doesn't nest navigation controllers,
    // so SwiftUI silently drops the push). A cover is its own presentation
    // context — nesting is legal there — and it reads as the real app the
    // scene demos. The way home is the scene's own FAB Exit tile (dismiss).
    @State private var presentedScene: ComponentEntry?

    var body: some View {
        NavigationStack(path: $path) {
            CatalogRoot(open: open)
                .navigationTitle("iOSMtrls Components")
                .navigationBarTitleDisplayMode(.large)
                .navigationDestination(for: ComponentEntry.self) { entry in
                    // Pushed pages show the app title in the nav bar; the
                    // component's own name appears as the page's in-body
                    // header, so it isn't repeated here.
                    entry.makeView()
                        .navigationTitle("iOSMtrls Components")
                        .navigationBarTitleDisplayMode(.inline)
                }
        }
        .fullScreenCover(item: $presentedScene) { entry in
            entry.makeView()
        }
    }

    private func open(_ entry: ComponentEntry) {
        if entry.section == .screens {
            presentedScene = entry
        } else {
            path.append(entry)
        }
    }
}

/// Root catalog screen: the five Scenes lead as a one-at-a-time carousel of
/// wide cards — they're the flagship demos, realistic screens composed from
/// many primitives. Every component section follows as a three-column grid of
/// compact action tiles that grows vertically, so the whole catalog is
/// scannable in one scroll. Tapping a card or tile pushes that entry's page.
private struct CatalogRoot: View {
    let open: (ComponentEntry) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                ForEach(ComponentSection.allCases) { section in
                    IMSectionHeader(headerTitle(for: section))
                        .padding(.horizontal, IMTheme.Spacing.lg)

                    if section == .screens {
                        SceneCarouselBand(entries: section.entries, open: open)
                    } else {
                        // Lists stays 2-wide: each shape (row, card) paired
                        // with its reorderable variant on one line, the
                        // Swipe tile trailing on its own row.
                        EntryTileGrid(
                            entries: section.entries,
                            columns: section == .lists ? 2 : 3,
                            open: open
                        )
                    }
                }
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page.ignoresSafeArea())
    }

    /// The `.screens` section is titled "Screens" in the enum but the five
    /// entries are Scenes everywhere else in the catalog — keep that name on
    /// the root band.
    private func headerTitle(for section: ComponentSection) -> String {
        section == .screens ? "Scenes" : section.title
    }
}

/// Scenes band: a `IMCarousel` of wide, shallow cards — one scene fills the
/// view at a time while the neighbors peek in at the edges (the carousel's
/// side inset), with a `IMPageIndicator` underneath. Mirrors the Carousel
/// catalog demo's pager-plus-dots pairing. Tapping the card pushes the scene.
private struct SceneCarouselBand: View {
    let entries: [ComponentEntry]
    let open: (ComponentEntry) -> Void

    @State private var index = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.sm) {
            // Wider-than-default side inset narrows each card so a clear
            // slice of the neighboring scenes shows, and the whole pager is
            // shifted left so the resting card sits flush with the page
            // margin (IMCarousel's inset is symmetric; the shift moves the
            // spare left inset over to the right-edge peek).
            IMCarousel(entries, id: \.id, currentIndex: $index, sideInset: IMTheme.Spacing.xxl) { entry in
                // Not a NavigationLink: a button inside the carousel claims
                // the touch before the pager's plain `.gesture` drag can run,
                // which kills paging. A tap gesture yields to the drag once
                // the finger moves, so both coexist.
                SceneCard(entry: entry)
                    .contentShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                    .onTapGesture { open(entry) }
            }
            .offset(x: -(IMTheme.Spacing.xxl - IMTheme.Spacing.lg))
            .frame(height: 140)

            IMPageIndicator(count: entries.count, currentIndex: index)
                .frame(maxWidth: .infinity)
        }
    }
}

/// Wide scene card for the carousel: icon top-left, title and one-line pitch
/// anchored to the bottom. Fills the carousel slot's width and height.
private struct SceneCard: View {
    let entry: ComponentEntry

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Image(systemName: entry.systemImage ?? "sparkles")
                .font(.title2.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)

            Spacer(minLength: 0)

            Text(entry.title)
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)

            Text(entry.subtitle ?? "")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(IMTheme.Spacing.lg)
        // Shadowless card via `elevation: .none`; hairline kept for definition in both schemes.
        .imCard(elevation: .none)
        .imHairline(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}

/// Three-column grid of compact action tiles, one per entry. The tiles are real
/// `IMActionGridButton`s — the catalog root dogfoods the component — so they
/// push via the navigation path closure rather than a `NavigationLink`.
private struct EntryTileGrid: View {
    let entries: [ComponentEntry]
    var columns: Int = 3
    let open: (ComponentEntry) -> Void

    var body: some View {
        LazyVGrid(
            columns: Array(
                repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.md),
                count: columns
            ),
            spacing: IMTheme.Spacing.md
        ) {
            ForEach(entries) { entry in
                // Tiles render shadowless via `elevation: .none` so the dense grid doesn't stack casts.
                IMActionGridButton(
                    systemImage: entry.systemImage ?? "sparkles",
                    title: entry.tileTitle ?? entry.title,
                    elevation: .none
                ) {
                    open(entry)
                }
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

