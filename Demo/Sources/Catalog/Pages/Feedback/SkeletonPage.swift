import SwiftUI
import iOSMtrls

struct SkeletonPage: View {
    static let entry = ComponentEntry(
        id: "skeleton",
        category: .feedback,
        title: "Skeleton",
        summary: "Shimmering placeholders while content loads",
        systemImage: "text.alignleft",
        keywords: ["IMSkeleton", "imShimmer", "redacted", "placeholder", "shimmer", "loading", "skeleton screen"],
        related: ["progress", "loadingOverlay", "emptyState", "listRow"]
    ) { SkeletonPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewSkeleton()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewSkeleton()
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
        } examples: {
            ExampleGroup("Variants") {
                ExamplePair("Redacted real view") {
                    // example: Redacted real view / Flat
                    ContactRow(contact: .sample)
                        .redacted(reason: .placeholder)
                        .imShimmer()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Redacted real view / Card
                    ContactRow(contact: .sample)
                        .redacted(reason: .placeholder)
                        .imShimmer()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Rectangle") {
                    // example: Rectangle / Flat
                    VStack(spacing: IMTheme.Spacing.md) {
                        IMSkeleton.rect(height: 160, cornerRadius: IMTheme.Radius.md)
                        IMSkeleton.rect(width: 180)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Rectangle / Card
                    VStack(spacing: IMTheme.Spacing.md) {
                        IMSkeleton.rect(height: 160, cornerRadius: IMTheme.Radius.md)
                        IMSkeleton.rect(width: 180)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Circle") {
                    // example: Circle / Flat
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMSkeleton.circle(diameter: 64)
                        IMSkeleton.circle(diameter: 44)
                        IMSkeleton.circle(diameter: 32)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Circle / Card
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMSkeleton.circle(diameter: 64)
                        IMSkeleton.circle(diameter: 44)
                        IMSkeleton.circle(diameter: 32)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Text block") {
                    // example: Text block / Flat
                    IMSkeleton.text(lines: 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Text block / Card
                    IMSkeleton.text(lines: 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("Primitives in a row") {
                    // example: Primitives in a row / Flat
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMSkeleton.circle(diameter: 44)
                        IMSkeleton.text(lines: 2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Primitives in a row / Card
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMSkeleton.circle(diameter: 44)
                        IMSkeleton.text(lines: 2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Loading, then loaded") {
                    FlatContactLoader()
                } card: {
                    CardContactLoader()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imShimmer()", type: "some View",
            "Sweeps a highlight band across whatever the view draws. Pair it with `.redacted(reason: .placeholder)` on your real view for the preferred loading state."
        ),
        .init(
            "IMSkeleton.rect(width:height:cornerRadius:)", type: "some View",
            "Rounded-rectangle placeholder."
        ),
        .init(
            "width", type: "CGFloat?", default: "nil",
            "Maximum width of the rectangle. `nil` fills the available width."
        ),
        .init(
            "height", type: "CGFloat", default: "14",
            "Thickness of the rectangle."
        ),
        .init(
            "cornerRadius", type: "CGFloat?", default: "nil",
            "Corner radius. `nil` uses the inherited small radius token."
        ),
        .init(
            "IMSkeleton.circle(diameter:)", type: "some View",
            "Circular placeholder for avatar and icon slots."
        ),
        .init(
            "diameter", type: "CGFloat", default: "40",
            "Width and height of the circle."
        ),
        .init(
            "IMSkeleton.text(lines:lineHeight:spacing:)", type: "some View",
            "Stack of text-line placeholders; with more than one line the last one is shortened to 60% width."
        ),
        .init(
            "lines", type: "Int", default: "3",
            "Number of lines."
        ),
        .init(
            "lineHeight", type: "CGFloat", default: "12",
            "Height of each line."
        ),
        .init(
            "spacing", type: "CGFloat?", default: "nil",
            "Gap between lines. `nil` uses the inherited small spacing token."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("`IMSkeleton` shapes carry no label of their own, and the shimmer adds none. Announce the loading state yourself, for example with an accessibility label on the container."),
        .dynamicType("A redacted real view scales exactly like the finished view. `IMSkeleton` shapes use fixed heights, so size them to match your text."),
        .reduceMotion("Under Reduce Motion the shimmer does not sweep: the placeholder renders static."),
    ]
}

private struct Contact {
    let name: String
    let role: String

    static let sample = Contact(name: "Ada Lovelace", role: "Mathematician and writer")
}

private struct ContactRow: View {
    let contact: Contact

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMAvatar(url: nil, name: contact.name)
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                Text(contact.name)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(contact.role)
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}

// example: Loading, then loaded / Flat
private struct FlatContactLoader: View {
    @State private var contact: Contact?

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Group {
                if let contact {
                    ContactRow(contact: contact)
                } else {
                    ContactRow(contact: .sample)
                        .redacted(reason: .placeholder)
                        .imShimmer()
                }
            }
            .padding(.imBlock)
            .background(IMTheme.Surface.primary)

            Button(contact == nil ? "Load Contact" : "Reset") {
                contact = contact == nil ? .sample : nil
            }
            .buttonStyle(.imSecondary)
        }
    }
}
// end example

// example: Loading, then loaded / Card
private struct CardContactLoader: View {
    @State private var contact: Contact?

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Group {
                if let contact {
                    ContactRow(contact: contact)
                } else {
                    ContactRow(contact: .sample)
                        .redacted(reason: .placeholder)
                        .imShimmer()
                }
            }
            .imCard(padding: .imBlock)

            Button(contact == nil ? "Load Contact" : "Reset") {
                contact = contact == nil ? .sample : nil
            }
            .buttonStyle(.imSecondary)
        }
    }
}
// end example

private struct PreviewSkeleton: View {
    var body: some View {
        ContactRow(contact: .sample)
            .redacted(reason: .placeholder)
            .imShimmer()
    }
}
