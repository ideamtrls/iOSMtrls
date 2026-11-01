import SwiftUI
import iOSMtrls

struct SearchFieldPage: View {
    static let entry = ComponentEntry(
        id: "searchField",
        category: .inputs,
        title: "Search Field",
        summary: "Search input with a Cancel button",
        systemImage: "magnifyingglass",
        keywords: ["IMSearchField", "search", "searchable", "filter", "cancel", "magnifyingglass"],
        related: ["textField", "listRow", "chipGroup", "socialScene"]
    ) { SearchFieldPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewField()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewField()
                .imCard()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair {
                    FlatField()
                } card: {
                    CardField()
                }
            }

            ExampleGroup("Content") {
                Example("Custom placeholder") {
                    PlaceholderField()
                }
            }

            ExampleGroup("Composition") {
                Example("Filtering a list") {
                    FilteredList()
                }
                Example("Submit and cancel") {
                    SubmitAndCancel()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("text", type: "Binding<String>", "The query being edited. Cancel also clears it."),
        .init("placeholder", type: "String", default: "\"Search\"", "Hint shown while the field is empty. Also how VoiceOver names the field, filled or empty."),
        .init(
            "autofocus", type: "IMTextFieldAutofocus", default: ".off",
            "`.off` waits for a tap. `.caretAtEnd` focuses on appear. `.caretAtStart` focuses with the caret before any pre-filled query. The same type `IMTextField` takes."
        ),
        .init("onSubmit", type: "() -> Void", default: "{}", "Runs when the search key is tapped. The keyboard closes."),
        .init(
            "onCancel", type: "() -> Void", default: "{}",
            "Runs when Cancel is tapped, after the field has cleared its text and closed the keyboard."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("A text field with a Search return key. Filled, it reads its placeholder as its name, then the query; empty, it reads the placeholder. Cancel is a button that exists only while the field has focus; the clear button is spoken as “Clear”. The magnifier is decoration, not read separately."),
        .dynamicType("The query uses the body style and Cancel uses the subheadline style; both scale with text size. The row keeps 22 pt above and below the text."),
        .touchTarget("Tapping anywhere on the field row focuses it. Cancel and the clear button each take taps across at least 44 × 44 pt, reaching into the row's padding."),
        .reduceMotion("Cancel slides in and out with the theme's snap spring (`IMTokens.Motion.snapSpring`). Under Reduce Motion it fades in and out instead, with the gentle `overlayFade` (`resolved`)."),
    ]
}

private func search() {}

private struct PreviewField: View {
    @State private var query = ""

    var body: some View {
        IMSearchField(text: $query)
    }
}

// example: Flat
private struct FlatField: View {
    @State private var query = ""

    var body: some View {
        IMSearchField(text: $query)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Card
private struct CardField: View {
    @State private var query = ""

    var body: some View {
        IMSearchField(text: $query)
            .imCard()
    }
}
// end example

// example: Custom placeholder
private struct PlaceholderField: View {
    @State private var query = ""

    var body: some View {
        IMSearchField(text: $query, placeholder: "Search playlists")
            .imCard()
    }
}
// end example

// example: Filtering a list
private struct FilteredList: View {
    @State private var query = ""
    private let cities = ["Amsterdam", "Berlin", "Copenhagen", "Lisbon", "Oslo", "Prague"]

    private var matches: [String] {
        query.isEmpty ? cities : cities.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(spacing: 0) {
            IMSearchField(text: $query, placeholder: "Search cities")
            ForEach(matches, id: \.self) { city in
                IMDivider(inset: IMTheme.Spacing.lg)
                Text(city)
                    .foregroundStyle(IMTheme.Text.primary)
                    .imRowPadding()
            }
        }
        .imCard()
    }
}
// end example

// example: Submit and cancel
private struct SubmitAndCancel: View {
    @State private var query = ""
    @State private var lastSearch = "Nothing yet"

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMSearchField(
                text: $query,
                onSubmit: { lastSearch = "Searched for “\(query)”" },
                onCancel: { lastSearch = "Cancelled" }
            )
            .imCard()
            Text(lastSearch)
                .font(.footnote)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
        }
    }
}
// end example
