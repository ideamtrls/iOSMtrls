import SwiftUI
import iOSMtrls

struct DisclosurePage: View {
    static let entry = ComponentEntry(
        id: "disclosure",
        category: .layout,
        title: "Disclosure",
        summary: "Collapsible card for DisclosureGroup",
        systemImage: "chevron.down.circle",
        keywords: ["imCard", "IMCardDisclosureGroupStyle", "DisclosureGroup", "disclosureGroupStyle", "expand", "collapse", "accordion", "frosted", "frost", "IMSurfaceFill"]
    ) { DisclosurePage() }

    var body: some View {
        ComponentPage(Self.entry) {
            AdvancedOptions()
        } loaded: {
            OrderDetails()
        }
    }

}

private struct AdvancedOptions: View {
    @State private var isExpanded = false
    @State private var isStrict = true

    var body: some View {
        DisclosureGroup("Advanced", isExpanded: $isExpanded) {
            Toggle("Strict mode", isOn: $isStrict)
                .toggleStyle(.imRow)
        }
        .disclosureGroupStyle(.imCard)
    }
}

private struct OrderDetails: View {
    @State private var showsSummary = true

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            FrostedOrderSummary()

            VStack(spacing: IMTheme.Spacing.md) {
                DisclosureGroup("Order summary", isExpanded: $showsSummary) {
                    Text("2 items, $48.00")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                DisclosureGroup {
                    Text("Your plan renews on the 1st of each month.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                } label: {
                    Label("Billing", systemImage: "creditcard")
                }
                DisclosureGroup("Shipping details") {
                    Text("Standard delivery takes three to five business days.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        }
        .disclosureGroupStyle(.imCard)
    }
}

/// The order summary over a photo: its card frosted, open.
private struct FrostedOrderSummary: View {
    @State private var showsSummary = true

    var body: some View {
        FrostedOverArt {
            VStack(spacing: IMTheme.Spacing.md) {
                DisclosureGroup("Order summary", isExpanded: $showsSummary) {
                    Text("2 items, $48.00")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                DisclosureGroup("Shipping details") {
                    Text("Standard delivery takes three to five business days.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            .disclosureGroupStyle(.imCard)
        }
    }
}
