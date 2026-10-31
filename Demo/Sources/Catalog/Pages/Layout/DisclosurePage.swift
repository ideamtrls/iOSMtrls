import SwiftUI
import iOSMtrls

struct DisclosurePage: View {
    static let entry = ComponentEntry(
        id: "disclosure",
        category: .layout,
        title: "Disclosure",
        summary: "Collapsible card for DisclosureGroup",
        systemImage: "chevron.down.circle",
        keywords: ["imCard", "IMCardDisclosureGroupStyle", "DisclosureGroup", "disclosureGroupStyle", "expand", "collapse", "accordion"],
        related: ["card", "section", "toggle", "listRow"]
    ) { DisclosurePage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            AdvancedOptions()
        } examples: {
            ExampleGroup("Variants") {
                Example("Collapsed by default") {
                    // example: Collapsed by default
                    DisclosureGroup("Shipping details") {
                        Text("Standard delivery takes three to five business days.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    .disclosureGroupStyle(.imCard)
                    // end example
                }
                Example("Expanded by default") {
                    OpenByDefault()
                }
            }

            ExampleGroup("Content") {
                Example("Custom label") {
                    // example: Custom label
                    DisclosureGroup {
                        Text("Your plan renews on the 1st of each month.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    } label: {
                        Label("Billing", systemImage: "creditcard")
                    }
                    .disclosureGroupStyle(.imCard)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("A stack of groups") {
                    // example: A stack of groups
                    VStack(spacing: IMTheme.Spacing.md) {
                        DisclosureGroup("How do I reset my password?") {
                            Text("Open Settings, then choose Account and tap Reset Password.")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                        DisclosureGroup("Can I change my plan later?") {
                            Text("Yes. Plan changes apply at the next billing date.")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    }
                    .disclosureGroupStyle(.imCard)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".disclosureGroupStyle(_:)", type: "IMCardDisclosureGroupStyle",
            "Apply `.imCard` to a `DisclosureGroup`, or to a container of them. The style is a conformance, not a wrapper view, so every `DisclosureGroup` initializer works."
        ),
        .init(
            "isExpanded", type: "Binding<Bool>",
            "The `DisclosureGroup`'s own binding. Tapping anywhere on the header row toggles it; leave it out for uncontrolled state."
        ),
        .init(
            "label", type: "some View",
            "Any `DisclosureGroup` label: a string or a custom view, leading in the header row."
        ),
        .init(
            "content", type: "some View",
            "Shown below the header inside the same card, after an `IMDivider`. Nested card surfaces inside it render flat."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the label as an expandable button with its expanded or collapsed state, from SwiftUI's own `DisclosureGroup`. The chevron is decorative."),
        .dynamicType("The label scales with text size and the header keeps 22 pt above and below it; long labels wrap."),
        .touchTarget("The header takes taps across its full width and at least 44 pt tall, reaching into its padding."),
        .reduceMotion("With Reduce Motion on, the toggle softens to a gentle fade and the content fades in place instead of sliding."),
    ]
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

// example: Expanded by default
private struct OpenByDefault: View {
    @State private var isExpanded = true

    var body: some View {
        DisclosureGroup("Order summary", isExpanded: $isExpanded) {
            Text("2 items, $48.00")
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .disclosureGroupStyle(.imCard)
    }
}
// end example
