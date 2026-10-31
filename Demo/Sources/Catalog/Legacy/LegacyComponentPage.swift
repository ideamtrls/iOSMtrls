import SwiftUI
import iOSMtrls

/// Shared page scaffold every primitive uses. Wraps a `IMPageHeader` title
/// above a caller-supplied content slot. Provides the outer ScrollView, the
/// page background, the title-bar binding, and the storybook chrome: a
/// light/dark override toggle in the navigation bar.
///
/// Overlay-presenting pages (IMBanner, IMToast, IMSheet, …) attach their
/// overlay modifier to the LegacyComponentPage *outside* their content slot, so the
/// overlay scopes to the full pushed page rather than to the stories block:
///
/// ```swift
/// LegacyComponentPage(entry: Self.entry) {
///     // stories
/// }
/// .imBanner(item: $item)
/// ```
struct LegacyComponentPage<Content: View>: View {
    let entry: LegacyComponentEntry
    /// Pages whose content IS header typography (the Typography page) hide
    /// the scaffold title so it can't be mistaken for one of the specimens.
    var showsTitle: Bool = true
    @ViewBuilder let content: () -> Content

    /// nil = follow the system. The page-local override lets every component
    /// be inspected in both modes without leaving the page.
    @State private var schemeOverride: ColorScheme?
    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                if showsTitle {
                    legacyCatalogCategoryHeader(entry.title)
                }

                content()
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // Cycle: follow system → forced opposite → back.
                    schemeOverride = schemeOverride == nil
                        ? (systemScheme == .dark ? .light : .dark)
                        : nil
                } label: {
                    Image(systemName: displayedScheme == .dark ? "moon.fill" : "sun.max")
                }
                .accessibilityLabel("Toggle light/dark preview")
            }
        }
        .preferredColorScheme(schemeOverride)
    }

    private var displayedScheme: ColorScheme {
        schemeOverride ?? systemScheme
    }
}
