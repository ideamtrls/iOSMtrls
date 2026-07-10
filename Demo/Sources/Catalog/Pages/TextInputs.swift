import SwiftUI
import iOSMtrls

struct IMTextFieldPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imTextField",
        section: .textInputs,
        title: "Text Field",
        tileTitle: "Text",
        subtitle: "Single-line text input",
        intro: "Single-line text input. Flat by nature — place it in a card, section, or sheet and that container supplies the surface. Wraps UITextField so the caret can land at the start of pre-filled text on first appearance — something SwiftUI's TextField can't do.",
        systemImage: "character.cursor.ibeam"
    ) { IMTextFieldPage() }

    @State private var card: String = ""
    @State private var flat: String = ""

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMTextField(text: $flat, placeholder: "Empty · with clear button")
            } card: {
                IMTextField(text: $card, placeholder: "Empty · with clear button")
            }
        }
    }
}

struct IMSecureFieldPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imSecureField",
        section: .textInputs,
        title: "Secure Field",
        tileTitle: "Secure",
        subtitle: "Password entry with reveal",
        intro: "Password input with an optional trailing eye button that toggles secure entry on and off. Flat by nature — same placement rules as IMTextField.",
        systemImage: "lock.fill"
    ) { IMSecureFieldPage() }

    @State private var card: String = ""
    @State private var flat: String = ""

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMSecureField(text: $flat, placeholder: "Password")
            } card: {
                IMSecureField(text: $card, placeholder: "Password")
            }
        }
    }
}

struct IMTextEditorPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imTextEditor",
        section: .textInputs,
        title: "Text Editor",
        tileTitle: "Editor",
        subtitle: "Auto-growing multiline input",
        intro: "Multiline text input with a placeholder overlay and auto-grow height between minHeight and maxHeight. Flat by nature — place it in a card or section for the surface.",
        systemImage: "text.alignleft"
    ) { IMTextEditorPage() }

    @State private var card: String = ""
    @State private var flat: String = ""

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMTextEditor(text: $flat, placeholder: "Tap to write…")
            } card: {
                IMTextEditor(text: $card, placeholder: "Tap to write…")
            }
        }
    }
}

struct IMSearchFieldPage: View {
    @State private var cardQuery: String = ""
    @State private var flatQuery: String = ""

    @MainActor static let entry = ComponentEntry(
        id: "imSearchField",
        section: .textInputs,
        title: "Search Field",
        tileTitle: "Search",
        subtitle: "Search-specialized input",
        intro: "Search-specialized text input. Flat by nature — place it in a toolbar strip, card, or section, which supplies the surface. Adds a search icon, clear button, and a focus-time Cancel chip.",
        systemImage: "magnifyingglass"
    ) { IMSearchFieldPage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMSearchField(text: $flatQuery, placeholder: "Search")
            } card: {
                IMSearchField(text: $cardQuery, placeholder: "Search")
            }
        }
    }
}

struct IMFieldLabelPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imFieldLabel",
        section: .textInputs,
        title: "Field Label",
        tileTitle: "Label",
        subtitle: "Standing label above an input",
        intro: "Micro-label placed above an input that can't label itself — a plain IMTextField, IMTextEditor, or IMSegmentedControl in a form. Once a field is filled its placeholder is gone, so a standing label keeps it identifiable. Aligns to the input inset so its first glyph sits above the field's first character.",
        systemImage: "textformat.abc.dottedunderline"
    ) { IMFieldLabelPage() }

    @State private var flatTitle = ""
    @State private var flatNotes = "A filled field keeps its label."
    @State private var cardTitle = ""
    @State private var cardNotes = "A filled field keeps its label."

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Flat") {
                catalogFlatDemo(padding: EdgeInsets(
                    top: IMTheme.Spacing.md, leading: 0, bottom: IMTheme.Spacing.md, trailing: 0
                )) {
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                        labeledField("Title", $flatTitle)
                        labeledField("Notes", $flatNotes)
                    }
                }
            }

            catalogGroup(title: "Card") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    labeledField("Title", $cardTitle)
                    labeledField("Notes", $cardNotes)
                }
                .padding(.vertical, IMTheme.Spacing.md)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }

    @ViewBuilder
    private func labeledField(_ label: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel(label)
            IMTextField(text: text, placeholder: label)
        }
    }
}

enum TextInputsPages {
    @MainActor static let entries: [ComponentEntry] = [
        IMTextFieldPage.entry,
        IMSecureFieldPage.entry,
        IMTextEditorPage.entry,
        IMSearchFieldPage.entry,
        IMFieldLabelPage.entry,
    ]
}
