import SwiftUI
import iOSMtrls

struct LegacyIMTextFieldPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imTextField",
        section: .textInputs,
        title: "Text Field",
        tileTitle: "Text",
        subtitle: "Single-line text input",
        intro: "Single-line text input. Flat by nature — place it in a card, section, or sheet and that container supplies the surface. Wraps UITextField so the caret can land at the start of pre-filled text on first appearance — something SwiftUI's TextField can't do.",
        systemImage: "character.cursor.ibeam"
    ) { LegacyIMTextFieldPage() }

    @State private var card: String = ""
    @State private var flat: String = ""

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMTextField(text: $flat, placeholder: "Empty · with clear button")
            } card: {
                IMTextField(text: $card, placeholder: "Empty · with clear button")
            }
        }
    }
}

struct LegacyIMSecureFieldPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imSecureField",
        section: .textInputs,
        title: "Secure Field",
        tileTitle: "Secure",
        subtitle: "Password entry with reveal",
        intro: "Password input with an optional trailing eye button that toggles secure entry on and off. Flat by nature — same placement rules as IMTextField.",
        systemImage: "lock.fill"
    ) { LegacyIMSecureFieldPage() }

    @State private var card: String = ""
    @State private var flat: String = ""

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMSecureField(text: $flat, placeholder: "Password")
            } card: {
                IMSecureField(text: $card, placeholder: "Password")
            }
        }
    }
}

struct LegacyIMTextEditorPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imTextEditor",
        section: .textInputs,
        title: "Text Editor",
        tileTitle: "Editor",
        subtitle: "Auto-growing multiline input",
        intro: "Multiline text input with a placeholder overlay and auto-grow height between minHeight and maxHeight. Flat by nature — place it in a card or section for the surface.",
        systemImage: "text.alignleft"
    ) { LegacyIMTextEditorPage() }

    @State private var card: String = ""
    @State private var flat: String = ""

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMTextEditor(text: $flat, placeholder: "Tap to write…")
            } card: {
                IMTextEditor(text: $card, placeholder: "Tap to write…")
            }
        }
    }
}

struct LegacyIMSearchFieldPage: View {
    @State private var cardQuery: String = ""
    @State private var flatQuery: String = ""

    @MainActor static let entry = LegacyComponentEntry(
        id: "imSearchField",
        section: .textInputs,
        title: "Search Field",
        tileTitle: "Search",
        subtitle: "Search-specialized input",
        intro: "Search-specialized text input. Flat by nature — place it in a toolbar strip, card, or section, which supplies the surface. Adds a search icon, clear button, and a focus-time Cancel chip.",
        systemImage: "magnifyingglass"
    ) { LegacyIMSearchFieldPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMSearchField(text: $flatQuery, placeholder: "Search")
            } card: {
                IMSearchField(text: $cardQuery, placeholder: "Search")
            }
        }
    }
}

struct LegacyIMFieldLabelPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imFieldLabel",
        section: .textInputs,
        title: "Field Label",
        tileTitle: "Label",
        subtitle: "Standing label above an input",
        intro: "Micro-label placed above an input that can't label itself — a plain IMTextField, IMTextEditor, or IMSegmentedControl in a form. Once a field is filled its placeholder is gone, so a standing label keeps it identifiable. Aligns to the input inset so its first glyph sits above the field's first character.",
        systemImage: "textformat.abc.dottedunderline"
    ) { LegacyIMFieldLabelPage() }

    @State private var flatTitle = ""
    @State private var flatNotes = "A filled field keeps its label."
    @State private var cardTitle = ""
    @State private var cardNotes = "A filled field keeps its label."

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Flat") {
                legacyCatalogFlatDemo(padding: EdgeInsets(
                    top: IMTheme.Spacing.md, leading: 0, bottom: IMTheme.Spacing.md, trailing: 0
                )) {
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                        labeledField("Title", $flatTitle)
                        labeledField("Notes", $flatNotes)
                    }
                }
            }

            legacyCatalogGroup(title: "Card") {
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

enum LegacyTextInputsPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyIMTextFieldPage.entry,
        LegacyIMSecureFieldPage.entry,
        LegacyIMTextEditorPage.entry,
        LegacyIMSearchFieldPage.entry,
        LegacyIMFieldLabelPage.entry,
    ]
}
