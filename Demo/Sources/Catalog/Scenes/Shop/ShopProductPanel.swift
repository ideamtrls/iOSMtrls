import SwiftUI
import iOSMtrls

/// A product's panel, titled with its name: the label large, the price, the
/// details and notes, the grind and size for coffee, the quantity and Add to
/// Bag, then the guide. Adding leaves the panel as it is. Draws nothing for an
/// unknown id. The chrome is transparent, so the panel brings its own page
/// fill, and the bar softens what scrolls under it (no status-bar edge).
///
/// A search result replaces the pushed panel in place, which keeps the view's
/// identity, so the page is keyed by the product id: every product opens on
/// Whole bean, 250 g, a quantity of 1, the top of the page and a closed guide.
struct ShopProductPanel: View {
    let productID: String
    let model: ShopModel

    var body: some View {
        if let product = model.product(productID) {
            ShopProductPage(product: product, model: model)
                .id(productID)
        }
    }
}

/// The product panel's page and its choices.
private struct ShopProductPage: View {
    let product: ShopProduct
    let model: ShopModel

    @State private var grind: ShopGrind = .wholeBean
    @State private var size: ShopSize = .small
    @State private var quantity = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                head
                details
                if product.isCoffee {
                    choices
                }
                add
                guide
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, shopFabClearance)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { ShopBackdrop() }
        .imPanelChrome(title: product.name)
    }

    // MARK: Head

    /// The hero label over the name and the price line: "$41.00 · 500 g"
    /// for coffee, following the size; the price alone for gear.
    private var head: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            // Floats like the cards under it: the card's surface and shadow
            // behind the label, which covers its fill.
            ShopLabelArt(product: product, style: .hero)
                .imCard()
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                Text(product.name)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
                Text(priceLine)
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(IMTheme.Text.primary)
            }
        }
    }

    private var priceLine: String {
        guard product.isCoffee else { return shopPrice(product.price(nil)) }
        return "\(shopPrice(product.price(size))) · \(size.title)"
    }

    // MARK: Details

    /// The facts as a two-column grid, then the notes as tags, read as one
    /// element: "Tasting notes" for coffee, "Features" for gear.
    private var details: some View {
        IMSection("Details", fill: .frosted, inset: false) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                Grid(
                    alignment: .leading,
                    horizontalSpacing: IMTheme.Spacing.lg,
                    verticalSpacing: IMTheme.Spacing.sm
                ) {
                    ForEach(product.details, id: \.label) { detail in
                        GridRow {
                            Text(detail.label)
                                .foregroundStyle(IMTheme.Text.secondary)
                            Text(detail.value)
                                .foregroundStyle(IMTheme.Text.primary)
                        }
                    }
                }
                .font(.subheadline)
                IMFlowLayout {
                    ForEach(product.notes, id: \.self) { note in
                        IMTag(note)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(product.isCoffee ? "Tasting notes" : "Features")
                .accessibilityValue(product.notes.formatted(.list(type: .and)))
            }
        }
    }

    // MARK: Grind and size

    private var choices: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMSectionHeader("Grind")
                IMSegmentedControl(
                    selection: $grind,
                    options: ShopGrind.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMSectionHeader("Size")
                IMChipGroup(ShopSize.allCases, id: \.self, label: \.title, selection: $size)
            }
        }
    }

    // MARK: Add

    /// The quantity row reads "Qty 2", as the bag does: `IMStepper` shows no
    /// value of its own, so the label spells the count out. The stepper
    /// carries the name, so the label is hidden from VoiceOver.
    private var add: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMStepper(value: $quantity, in: 1...9, accessibilityLabel: "Quantity") {
                Text("Qty \(quantity)")
                    .monospacedDigit()
                    .accessibilityHidden(true)
            }
            .imCard(fill: .frosted)
            Button("Add to Bag") {
                model.add(
                    product.id,
                    size: product.isCoffee ? size : nil,
                    grind: product.isCoffee ? grind : nil,
                    quantity: quantity
                )
            }
            .buttonStyle(.imPrimary)
        }
    }

    // MARK: Guide

    /// The brewing guide (coffee) or how to use it (gear), numbered.
    private var guide: some View {
        DisclosureGroup(product.guide.title) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                ForEach(Array(product.guide.steps.enumerated()), id: \.offset) { index, step in
                    Text("\(index + 1). \(step)")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .disclosureGroupStyle(.imCard(fill: .frosted))
    }
}
