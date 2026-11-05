import SwiftUI
import iOSMtrls

struct HairlinePage: View {
    static let entry = ComponentEntry(
        id: "hairline",
        category: .foundations,
        title: "Hairline",
        summary: "A half-point outline drawn inside a shape",
        systemImage: "square.dashed",
        keywords: ["imHairline", "hairlineWidth", "selectionRing", "selectionRingWidth", "separator", "outline", "border", "strokeBorder"],
        related: ["elevation", "color", "avatar", "banner"]
    ) { HairlinePage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .frame(width: 160, height: 84)
                .imHairline(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
        } examples: {
            ExampleGroup("Shapes") {
                Example("Rounded rectangle") {
                    Text("Card")
                        .frame(width: 160, height: 72)
                        .background(IMTheme.Surface.primary, in: RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                        .imHairline(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                }
                Example("Circle") {
                    Image(systemName: "plus")
                        .font(.title3.weight(.semibold))
                        .frame(width: 56, height: 56)
                        .background(IMTheme.Surface.primary, in: Circle())
                        .imHairline(Circle())
                }
                Example("Capsule") {
                    Text("Filter")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, IMTheme.Spacing.lg)
                        .padding(.vertical, IMTheme.Spacing.sm)
                        .background(IMTheme.Surface.primary, in: Capsule())
                        .imHairline(Capsule())
                }
            }

            ExampleGroup("Colors") {
                Example("Selection ring (default)") {
                    Circle()
                        .fill(IMTheme.Surface.primary)
                        .frame(width: 56, height: 56)
                        .imHairline(Circle())
                }
                Example("Separator") {
                    Circle()
                        .fill(IMTheme.Surface.primary)
                        .frame(width: 56, height: 56)
                        .imHairline(Circle(), color: IMTheme.separator)
                }
            }

            ExampleGroup("Widths") {
                Example("Selected ring") {
                    Text("Selected")
                        .frame(width: 160, height: 72)
                        .background(IMTheme.Surface.primary, in: RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous))
                        .imHairline(
                            RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous),
                            width: IMTheme.selectionRingWidth
                        )
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("shape", type: "some InsettableShape", "The outline's shape. It strokes inside the bounds, so the view doesn't grow."),
        .init("color", type: "Color", default: "IMTheme.selectionRing", "Stroke color. Pass `IMTheme.separator` for divider-toned outlines."),
        .init("width", type: "CGFloat", default: "IMTheme.hairlineWidth", "Stroke width: 0.5 pt by default. `IMTheme.selectionRingWidth` is 1.5 pt, for a selected state."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Outlines aren't announced. A selected state drawn with a ring needs a trait or value too: add `.accessibilityAddTraits(.isSelected)`."),
        .dynamicType("Not affected; the width is fixed."),
        .contrast("A 0.5 pt line is a quiet hint, not a boundary you can rely on. Don't use it as the only cue for state."),
        .reduceMotion("No motion."),
    ]
}
