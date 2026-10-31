import SwiftUI

/// The text-entry half of the Inputs category, in sidebar order.
enum TextInputsPages {
    @MainActor static let entries: [ComponentEntry] = [
        TextFieldPage.entry,
        SecureFieldPage.entry,
        SearchFieldPage.entry,
        TextEditorPage.entry,
        FieldLabelPage.entry,
    ]
}
