import SwiftUI
import iOSMtrls

struct SheetPage: View {
    static let entry = ComponentEntry(
        id: "sheet",
        category: .overlays,
        title: "Sheet",
        summary: "Bottom sheet over unblurred content",
        systemImage: "rectangle.bottomthird.inset.filled",
        keywords: ["imSheet", "IMSheetHeight", "bottom sheet", "modal", "item", "isPresented", "grabber", "title", "IMSheetSurface", "surface", "page", "imDiscardGuard", "discard changes"],
        related: ["alert", "actionsOverlay", "panel", "socialScene", "musicScene"]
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

            ExampleGroup("Content") {
                Example("Title") {
                    OverlayDemoLauncher { TitledSheetScreen() }
                }
                Example("Page surface") {
                    OverlayDemoLauncher { PageSurfaceSheetScreen() }
                }
            }

            ExampleGroup("Presentation") {
                Example("Presented by an item") {
                    OverlayDemoLauncher { ItemSheetScreen() }
                }
                Example("Asks before discarding") {
                    OverlayDemoLauncher { DiscardGuardSheetScreen() }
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
            "title", type: "String?", default: "nil",
            "A centered title under the grabber, read by VoiceOver as a heading. A `ScrollView` in the content starts below it and scrolls under it, fading out as it reaches the title. `nil` leaves the sheet untitled."
        ),
        .init(
            "surface", type: "IMSheetSurface", default: ".primary",
            "The card's fill. `.primary` is the default card surface. `.page` is page gray, for a sheet that holds cards (a grouped form): the cards stand on it the way they do on a page, and the title bar's backing and fade take the same gray."
        ),
        .init(
            "content", type: "() -> some View",
            "The sheet body. For the `item:` form the builder receives the item. Put anything that can overflow in its own `ScrollView`."
        ),
        .init(
            ".imDiscardGuard(_:)", type: "Bool",
            "Inside the sheet's content. While `true`, a drag down, a tap outside or the escape gesture asks “Discard Changes?” before closing. Closing from code never asks."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Tap-outside carries the VoiceOver escape action (two-finger scrub), so the sheet is never a dead end. The sheet doesn't hide the content beneath it from VoiceOver, so give it a `title`: VoiceOver reads it as a heading, ahead of the sheet's content. With `.imDiscardGuard(_:)` reporting changes, the escape gesture asks too, and the prompt is an alert."),
        .dynamicType("The card is a layout container: `.full` fills the screen and `.content` grows with its content up to the screen height. Taller content is clipped, so host long content in a `ScrollView`."),
        .reduceMotion("The slide-up presentation becomes a fade and the present spring softens to the gentle overlay fade. Drag-to-dismiss still tracks your finger 1:1."),
    ]
}

// MARK: - Examples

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

private struct Note: Identifiable {
    let id: Int
    let title: String
    let updated: String
    let isThisWeek: Bool
}

private struct ContentHeightSheetScreen: View {
    @State private var showsFilters = false
    @State private var onlyThisWeek = false
    private let notes = [
        Note(id: 1, title: "Meeting agenda", updated: "Today", isThisWeek: true),
        Note(id: 2, title: "Quarterly goals", updated: "Oct 12", isThisWeek: false),
        Note(id: 3, title: "Reading notes", updated: "Yesterday", isThisWeek: true),
        Note(id: 4, title: "Recipe ideas", updated: "Sep 30", isThisWeek: false),
    ]

    private var shown: [Note] {
        onlyThisWeek ? notes.filter(\.isThisWeek) : notes
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                ForEach(shown) { note in
                    IMListRow(title: note.title, subtitle: "Updated \(note.updated)")
                    if note.id != shown.last?.id {
                        IMDivider(inset: IMTheme.Spacing.lg)
                    }
                }
            }
            .imCard()
            Button("Filters") { showsFilters = true }
                .buttonStyle(.imSecondary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $showsFilters, height: .content) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                Text("Filters")
                    .font(.title3.weight(.semibold))
                    .padding(.horizontal, IMTheme.Spacing.lg)
                Toggle("Updated this week", isOn: $onlyThisWeek)
                    .toggleStyle(.imRow)
                Button("Done") { showsFilters = false }
                    .buttonStyle(.imPrimary)
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.top, IMTheme.Spacing.lg)
        }
    }
}

private struct TitledSheetScreen: View {
    @State private var showsShortcuts = false

    var body: some View {
        VStack {
            Button("Keyboard Shortcuts") { showsShortcuts = true }
                .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $showsShortcuts, title: "Keyboard Shortcuts") {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Shortcut.all, id: \.action) { shortcut in
                        LabeledContent(shortcut.action, value: shortcut.keys)
                    }
                }
                .labeledContentStyle(.imRow)
                .imCard()
                .padding(IMTheme.Spacing.lg)
            }
        }
    }
}

private struct Shortcut {
    let action: String
    let keys: String

    static let all = [
        Shortcut(action: "New note", keys: "⌘N"),
        Shortcut(action: "New folder", keys: "⇧⌘N"),
        Shortcut(action: "Search", keys: "⌘F"),
        Shortcut(action: "Search all notes", keys: "⌥⌘F"),
        Shortcut(action: "Pin note", keys: "⌘P"),
        Shortcut(action: "Duplicate note", keys: "⌘D"),
        Shortcut(action: "Checklist", keys: "⇧⌘L"),
        Shortcut(action: "Table", keys: "⌥⌘T"),
        Shortcut(action: "Bold", keys: "⌘B"),
        Shortcut(action: "Italic", keys: "⌘I"),
        Shortcut(action: "Heading", keys: "⇧⌘H"),
        Shortcut(action: "Insert link", keys: "⌘K"),
        Shortcut(action: "Show attachments", keys: "⌘1"),
        Shortcut(action: "Delete note", keys: "⌘⌫"),
    ]
}

private struct PageSurfaceSheetScreen: View {
    @State private var showsSettings = false

    var body: some View {
        VStack {
            Button("Notification Settings") { showsSettings = true }
                .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $showsSettings, title: "Notifications", surface: .page) {
            ScrollView {
                VStack(spacing: 0) {
                    Toggle("Mentions", isOn: .constant(true))
                        .toggleStyle(.imRow)
                    IMDivider(inset: IMTheme.Spacing.lg)
                    Toggle("Replies", isOn: .constant(false))
                        .toggleStyle(.imRow)
                }
                .imCard(elevation: .none)
                .padding(IMTheme.Spacing.lg)
            }
        }
    }
}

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

private struct Reminder: Equatable {
    var title: String
    var isFlagged: Bool
}

private struct DiscardGuardSheetScreen: View {
    @State private var reminder = Reminder(title: "Water the plants", isFlagged: false)
    @State private var draft = Reminder(title: "", isFlagged: false)
    @State private var isEditing = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: IMTheme.Spacing.xs) {
                Text(reminder.title)
                    .font(.title2.weight(.semibold))
                Text(reminder.isFlagged ? "Flagged" : "Not flagged")
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            Button("Edit Reminder") {
                draft = reminder
                isEditing = true
            }
            .buttonStyle(.imSecondary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imSheet(isPresented: $isEditing, height: .content, title: "Edit Reminder") {
            VStack(spacing: IMTheme.Spacing.md) {
                VStack(spacing: 0) {
                    IMTextField(text: $draft.title, placeholder: "Title")
                    Toggle("Flagged", isOn: $draft.isFlagged)
                        .toggleStyle(.imRow)
                }
                .imCard()
                IMFormActions {
                    Button("Save") {
                        reminder = draft
                        isEditing = false
                    }
                }
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .imDiscardGuard(draft != reminder)
        }
    }
}
