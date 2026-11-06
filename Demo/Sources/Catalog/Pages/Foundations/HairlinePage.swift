import SwiftUI
import iOSMtrls

struct HairlinePage: View {
    static let entry = ComponentEntry(
        id: "hairline",
        category: .foundations,
        title: "Hairline",
        summary: "A half-point outline drawn inside a shape",
        systemImage: "square.dashed",
        keywords: ["imHairline", "hairlineWidth", "selectionRing", "selectionRingWidth", "separator", "outline", "border", "strokeBorder"]
    ) { HairlinePage() }

    var body: some View {
        ComponentPage(Self.entry) {
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .frame(width: 160, height: 84)
                .imHairline(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
        } loaded: {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                HStack(spacing: IMTheme.Spacing.sm) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.primary)
                        .frame(width: 44, height: 44)
                        .background(IMTheme.Surface.primary, in: Circle())
                        .imHairline(Circle(), color: IMTheme.separator)
                    Spacer(minLength: 0)
                    Text("Restore")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.primary)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                        .padding(.vertical, IMTheme.Spacing.sm)
                        .background(IMTheme.Surface.primary, in: Capsule())
                        .imHairline(Capsule())
                }
                HStack(spacing: IMTheme.Spacing.md) {
                    PlanTile(name: "Monthly", price: "$4.99", isSelected: true)
                    PlanTile(name: "Yearly", price: "$49.99", isSelected: false)
                }
            }
        }
    }

}

/// A plan option: a hairline at rest, the thicker selection ring when chosen.
private struct PlanTile: View {
    let name: String
    let price: String
    let isSelected: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
        VStack(alignment: .leading, spacing: 2) {
            Text(name)
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
            Text(price)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary, in: shape)
        .imHairline(shape, width: isSelected ? IMTheme.selectionRingWidth : IMTheme.hairlineWidth)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
