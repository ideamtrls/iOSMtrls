import SwiftUI
import iOSMtrls

// App-wide inspection settings: appearance, text size, layout direction,
// surfaces.
// Persisted with @AppStorage, edited from `InspectionMenu` (in every page's
// toolbar) and, for appearance, `SceneAppearanceButton` (in every scene),
// and applied once at the root by `.catalogInspection()`. Only those two
// controls and the root modifier read the stored values, so a change
// re-renders the controls and the environment-dependent views — never the
// pages themselves.

enum InspectionKey {
    static let appearance = "inspection.appearance"
    static let textSize = "inspection.textSize"
    static let layoutDirection = "inspection.layoutDirection"
    static let surfaces = "inspection.surfaces"
}

enum InspectionAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: Self { self }

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var systemImage: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max"
        case .dark: "moon"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum InspectionTextSize: String, CaseIterable, Identifiable {
    case system
    case xSmall, small, medium, large, xLarge, xxLarge, xxxLarge
    case accessibility1, accessibility2, accessibility3, accessibility4, accessibility5

    var id: Self { self }

    var title: String {
        switch self {
        case .system: "System"
        case .xSmall: "Extra Small"
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large (Default)"
        case .xLarge: "Extra Large"
        case .xxLarge: "Extra Extra Large"
        case .xxxLarge: "Extra Extra Extra Large"
        case .accessibility1: "Accessibility 1"
        case .accessibility2: "Accessibility 2"
        case .accessibility3: "Accessibility 3"
        case .accessibility4: "Accessibility 4"
        case .accessibility5: "Accessibility 5"
        }
    }

    /// The range the root clamps Dynamic Type to: everything for System,
    /// a single size otherwise. Always a `ClosedRange` so switching sizes
    /// never changes the root's view identity.
    var range: ClosedRange<DynamicTypeSize> {
        guard let size else { return DynamicTypeSize.xSmall...DynamicTypeSize.accessibility5 }
        return size...size
    }

    private var size: DynamicTypeSize? {
        switch self {
        case .system: nil
        case .xSmall: .xSmall
        case .small: .small
        case .medium: .medium
        case .large: .large
        case .xLarge: .xLarge
        case .xxLarge: .xxLarge
        case .xxxLarge: .xxxLarge
        case .accessibility1: .accessibility1
        case .accessibility2: .accessibility2
        case .accessibility3: .accessibility3
        case .accessibility4: .accessibility4
        case .accessibility5: .accessibility5
        }
    }
}

enum InspectionLayoutDirection: String, CaseIterable, Identifiable {
    case leftToRight, rightToLeft

    var id: Self { self }

    var title: String {
        switch self {
        case .leftToRight: "Left to Right"
        case .rightToLeft: "Right to Left"
        }
    }

    var layoutDirection: LayoutDirection {
        switch self {
        case .leftToRight: .leftToRight
        case .rightToLeft: .rightToLeft
        }
    }
}

enum InspectionSurfaces: String, CaseIterable, Identifiable {
    case solid, frosted

    var id: Self { self }

    var title: String {
        switch self {
        case .solid: "Solid"
        case .frosted: "Frosted"
        }
    }

    var fill: IMSurfaceFill {
        switch self {
        case .solid: .solid
        case .frosted: .frosted
        }
    }
}

/// Applies the stored inspection settings to everything below it.
private struct InspectionModifier: ViewModifier {
    @AppStorage(InspectionKey.appearance) private var appearance = InspectionAppearance.system
    @AppStorage(InspectionKey.textSize) private var textSize = InspectionTextSize.system
    @AppStorage(InspectionKey.layoutDirection) private var direction = InspectionLayoutDirection.leftToRight
    @AppStorage(InspectionKey.surfaces) private var surfaces = InspectionSurfaces.solid

    func body(content: Content) -> some View {
        content
            .preferredColorScheme(appearance.colorScheme)
            .dynamicTypeSize(textSize.range)
            .environment(\.layoutDirection, direction.layoutDirection)
            .imTokens { $0.surfaceFill = surfaces.fill }
    }
}

extension View {
    /// Applies the app-wide inspection settings. Attach once at the root and
    /// once on any full-screen presentation.
    func catalogInspection() -> some View {
        modifier(InspectionModifier())
    }
}

/// The toolbar menu that edits the inspection settings. Every page puts it
/// in its toolbar (`ComponentPage` does this for you).
struct InspectionMenu: View {
    @AppStorage(InspectionKey.appearance) private var appearance = InspectionAppearance.system
    @AppStorage(InspectionKey.textSize) private var textSize = InspectionTextSize.system
    @AppStorage(InspectionKey.layoutDirection) private var direction = InspectionLayoutDirection.leftToRight
    @AppStorage(InspectionKey.surfaces) private var surfaces = InspectionSurfaces.solid

    var body: some View {
        Menu {
            Picker(selection: $appearance) {
                ForEach(InspectionAppearance.allCases) { option in
                    Label(option.title, systemImage: option.systemImage).tag(option)
                }
            } label: {
                Text("Appearance")
            }
            .pickerStyle(.inline)

            Picker(selection: $textSize) {
                ForEach(InspectionTextSize.allCases) { option in
                    Text(option.title).tag(option)
                }
            } label: {
                Label("Text Size", systemImage: "textformat.size")
                Text(textSize.title)
            }
            .pickerStyle(.menu)

            Picker(selection: $direction) {
                ForEach(InspectionLayoutDirection.allCases) { option in
                    Text(option.title).tag(option)
                }
            } label: {
                Label("Layout Direction", systemImage: "arrow.left.arrow.right")
                Text(direction.title)
            }
            .pickerStyle(.menu)

            Picker(selection: $surfaces) {
                ForEach(InspectionSurfaces.allCases) { option in
                    Text(option.title).tag(option)
                }
            } label: {
                Label("Surfaces", systemImage: "square.on.square")
                Text(surfaces.title)
            }
            .pickerStyle(.menu)

            if !isDefault {
                Divider()
                Button("Reset", systemImage: "arrow.counterclockwise") {
                    appearance = .system
                    textSize = .system
                    direction = .leftToRight
                    surfaces = .solid
                }
            }
        } label: {
            Label("Inspect", systemImage: isDefault ? "eye" : "eye.fill")
        }
        .accessibilityLabel("Inspection settings")
    }

    private var isDefault: Bool {
        appearance == .system && textSize == .system && direction == .leftToRight
            && surfaces == .solid
    }
}

/// The light/dark switch each scene puts in its landing view's header row.
/// It writes the same `inspection.appearance` setting as `InspectionMenu`,
/// so a scene and the catalog always agree, and the root modifier applies
/// it. A tap flips away from the scheme on screen — from System too — and
/// the glyph shows the mode a tap switches to.
struct SceneAppearanceButton: View {
    @AppStorage(InspectionKey.appearance) private var appearance = InspectionAppearance.system
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let target: InspectionAppearance = colorScheme == .dark ? .light : .dark
        IMToolbarButton(
            systemImage: target.systemImage,
            accessibilityLabel: "Switch to \(target.title) Mode"
        ) {
            appearance = target
        }
    }
}
