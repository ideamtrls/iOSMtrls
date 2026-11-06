import SwiftUI
import iOSMtrls

/// The Search sheet's content, under the sheet's "Search" title: an
/// autofocused `IMSearchField` over the matching products, every product
/// while the query is blank. A row closes the sheet and pushes its panel;
/// Cancel closes the sheet.
struct ShopSearchSheet: View {
    @Bindable var model: ShopModel
    /// The result rows' height, which caps their card.
    @State private var resultsHeight: CGFloat?

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSearchField(
                text: $model.searchQuery,
                placeholder: "Search coffee and gear",
                autofocus: .caretAtEnd,
                onCancel: { model.searching = false }
            )
            .imCard()

            results
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var results: some View {
        let products = model.searchResults
        if products.isEmpty {
            let query = model.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            IMEmptyState(
                "No matches",
                systemImage: "magnifyingglass",
                description: "Nothing matches “\(query)”. Try an origin or a tasting note."
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            // The card is the scroll view's frame, as tall as its rows up to
            // the room above the keyboard, so it always ends in its own
            // rounded corners.
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(products) { product in
                        row(product)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentSize.height } action: { _, height in
                resultsHeight = height
            }
            .frame(maxHeight: resultsHeight)
            .imCard()
        }
    }

    private func row(_ product: ShopProduct) -> some View {
        Button {
            model.openSearchResult(product.id)
        } label: {
            IMListRow(
                title: product.name,
                subtitle: subtitle(product),
                showsChevron: true,
                leading: { ShopLabelArt(product: product, style: .thumb) },
                trailing: { EmptyView() }
            )
        }
        .buttonStyle(.plain)
    }

    /// "Light roast · From $21.00" for coffee, "Gear · $95.00" for gear.
    private func subtitle(_ product: ShopProduct) -> String {
        let kind = product.roast?.title ?? product.category.title
        return "\(kind) · \(product.priceLabel)"
    }
}
