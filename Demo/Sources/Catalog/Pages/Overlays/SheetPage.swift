import SwiftUI
import iOSMtrls

struct SheetPage: View {
    static let entry = ComponentEntry(
        id: "sheet",
        category: .overlays,
        title: "Sheet",
        summary: "Bottom sheet over unblurred content",
        systemImage: "rectangle.bottomthird.inset.filled",
        keywords: ["imSheet", "IMSheetHeight", "bottom sheet", "modal", "item", "isPresented", "grabber"],
        related: ["alert", "actionsOverlay", "banner", "panel", "socialScene"]
    ) { SheetPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            OverlayDemoLauncher("Open Sheet Demo") { FullHeightSheetScreen() }
        } examples: {
            ExampleGroup("Heights") {
                Example("Full height") {
                    OverlayDemoLauncher { FullHeightSheetScreen() }
                }
                Example("Content height") {
                    OverlayDemoLauncher { ContentHeightSheetScreen() }
                }
            }

            ExampleGroup("Presentation") {
                Example("Presented by an item") {
                    OverlayDemoLauncher { ItemSheetScreen() }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "isPresented", type: "Binding<Bool>",
            "Presents the sheet while `true`. Tap-outside, a downward drag, or the VoiceOver escape gesture sets it back to `false`."
        ),
        .init(
            "item", type: "Binding<Item?>",
            "The `.sheet(item:)` form: `Item` is any `Identifiable`. Non-nil presents; dismissal sets it to `nil`. Replacing the item with one of a different `id` swaps the content in place with fresh view state."
        ),
        .init(
            "height", type: "IMSheetHeight", default: ".full",
            "`.full` fills the screen below the top safe area; `.content` hugs its content. Either way the card never exceeds the screen height."
        ),
        .init(
            "content", type: "() -> some View",
            "The sheet body. For the `item:` form the builder receives the item. Put anything that can overflow in its own `ScrollView`."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Tap-outside carries the VoiceOver escape action (two-finger scrub), so the sheet is never a dead end. The sheet doesn't hide the content beneath it from VoiceOver, so give it a clear title."),
        .dynamicType("The card is a layout container: `.full` fills the screen and `.content` grows with its content up to the screen height. Taller content is clipped, so host long content in a `ScrollView`."),
        .reduceMotion("The slide-up presentation becomes a fade and the present spring softens to the gentle overlay fade. Drag-to-dismiss still tracks your finger 1:1."),
    ]
}

// MARK: - Examples

// example: Full height
private struct FullHeightSheetScreen: View {
    @State private var isEditing = false
    @State private var name = ""

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Text("Profile")
                .font(.title2.weight(.semibold))
            Button("Edit Profile") { isEditing = true }
                .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $isEditing) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                Text("Edit Profile")
                    .font(.title3.weight(.semibold))
                IMTextField(text: $name, placeholder: "Display name")
                Spacer()
                Button("Save") { isEditing = false }
                    .buttonStyle(.imPrimary)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .frame(maxHeight: .infinity)
        }
    }
}
// end example

// example: Content height
private struct ContentHeightSheetScreen: View {
    @State private var showsFilters = false

    var body: some View {
        VStack {
            Button("Filters") { showsFilters = true }
                .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $showsFilters, height: .content) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                Text("Filters")
                    .font(.title3.weight(.semibold))
                Text("Show only items updated this week.")
                    .foregroundStyle(IMTheme.Text.secondary)
                Button("Apply") { showsFilters = false }
                    .buttonStyle(.imPrimary)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
        }
    }
}
// end example

// example: Presented by an item
private struct Recipe: Identifiable {
    let id = UUID()
    let name: String
    let steps: String
}

private struct ItemSheetScreen: View {
    @State private var selected: Recipe?
    private let recipes = [
        Recipe(name: "Shakshuka", steps: "Simmer tomatoes and peppers, then poach the eggs."),
        Recipe(name: "Focaccia", steps: "Proof overnight, dimple, and bake until golden."),
    ]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            ForEach(recipes) { recipe in
                Button(recipe.name) { selected = recipe }
                    .buttonStyle(.imSecondary)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(item: $selected, height: .content) { recipe in
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                Text(recipe.name)
                    .font(.title3.weight(.semibold))
                Text(recipe.steps)
                    .foregroundStyle(IMTheme.Text.secondary)
                Button("Done") { selected = nil }
                    .buttonStyle(.imPrimary)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
        }
    }
}
// end example
