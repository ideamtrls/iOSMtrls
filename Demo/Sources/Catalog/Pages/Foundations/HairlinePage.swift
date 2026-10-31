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
        } playground: {
            HairlinePlayground()
        } examples: {
            ExampleGroup("Shapes") {
                Example("Rounded rectangle") {
                    // example: Rounded rectangle
                    Text("Card")
                        .frame(width: 160, height: 72)
                        .background(IMTheme.Surface.primary, in: RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                        .imHairline(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                    // end example
                }
                Example("Circle") {
                    // example: Circle
                    Image(systemName: "plus")
                        .font(.title3.weight(.semibold))
                        .frame(width: 56, height: 56)
                        .background(IMTheme.Surface.primary, in: Circle())
                        .imHairline(Circle())
                    // end example
                }
                Example("Capsule") {
                    // example: Capsule
                    Text("Filter")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, IMTheme.Spacing.lg)
                        .padding(.vertical, IMTheme.Spacing.sm)
                        .background(IMTheme.Surface.primary, in: Capsule())
                        .imHairline(Capsule())
                    // end example
                }
            }

            ExampleGroup("Colors") {
                Example("Selection ring (default)") {
                    // example: Selection ring (default)
                    Circle()
                        .fill(IMTheme.Surface.primary)
                        .frame(width: 56, height: 56)
                        .imHairline(Circle())
                    // end example
                }
                Example("Separator") {
                    // example: Separator
                    Circle()
                        .fill(IMTheme.Surface.primary)
                        .frame(width: 56, height: 56)
                        .imHairline(Circle(), color: IMTheme.separator)
                    // end example
                }
            }

            ExampleGroup("Widths") {
                Example("Selected ring") {
                    // example: Selected ring
                    Text("Selected")
                        .frame(width: 160, height: 72)
                        .background(IMTheme.Surface.primary, in: RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous))
                        .imHairline(
                            RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous),
                            width: IMTheme.selectionRingWidth
                        )
                    // end example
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

/// Shape, color, and width, live.
private struct HairlinePlayground: View {
    @State private var shape = ShapeChoice.rounded
    @State private var color = ColorChoice.ring
    @State private var width = WidthChoice.hairline

    var body: some View {
        Playground {
            switch shape {
            case .rounded:
                outlined(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
            case .capsule:
                outlined(Capsule())
            case .circle:
                outlined(Circle())
            }
        } controls: {
            PlaygroundRow("Shape") {
                IMSegmentedControl(
                    selection: $shape,
                    options: ShapeChoice.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Color") {
                IMSegmentedControl(
                    selection: $color,
                    options: ColorChoice.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Width") {
                IMSegmentedControl(
                    selection: $width,
                    options: WidthChoice.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "\(shape.sample)"
            "    .fill(IMTheme.Surface.primary)"
            "    .frame(width: \(shape.frame))"
            "    .imHairline(\(shape.sample)\(color.argument)\(width.argument))"
        }
    }

    private func outlined<S: InsettableShape>(_ outline: S) -> some View {
        outline
            .fill(IMTheme.Surface.primary)
            .frame(width: shape.size.width, height: shape.size.height)
            .imHairline(outline, color: color.color, width: width.value)
    }

    enum ShapeChoice: CaseIterable {
        case rounded, capsule, circle

        var title: String {
            switch self {
            case .rounded: "Rounded"
            case .capsule: "Capsule"
            case .circle: "Circle"
            }
        }

        var sample: String {
            switch self {
            case .rounded: "RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)"
            case .capsule: "Capsule()"
            case .circle: "Circle()"
            }
        }

        var size: CGSize {
            switch self {
            case .rounded: CGSize(width: 160, height: 84)
            case .capsule: CGSize(width: 140, height: 48)
            case .circle: CGSize(width: 84, height: 84)
            }
        }

        var frame: String { "\(Int(size.width)), height: \(Int(size.height))" }
    }

    enum ColorChoice: CaseIterable {
        case ring, separator

        var title: String {
            switch self {
            case .ring: "Selection ring"
            case .separator: "Separator"
            }
        }

        var color: Color {
            switch self {
            case .ring: IMTheme.selectionRing
            case .separator: IMTheme.separator
            }
        }

        var argument: String {
            switch self {
            case .ring: ""
            case .separator: ", color: IMTheme.separator"
            }
        }
    }

    enum WidthChoice: CaseIterable {
        case hairline, ring

        var title: String {
            switch self {
            case .hairline: "0.5 pt"
            case .ring: "1.5 pt"
            }
        }

        var value: CGFloat {
            switch self {
            case .hairline: IMTheme.hairlineWidth
            case .ring: IMTheme.selectionRingWidth
            }
        }

        var argument: String {
            switch self {
            case .hairline: ""
            case .ring: ", width: IMTheme.selectionRingWidth"
            }
        }
    }
}
