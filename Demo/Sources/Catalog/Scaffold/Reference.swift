import SwiftUI
import iOSMtrls

// The data-driven reference sections at the foot of every page: Parameters,
// Accessibility, Related.

// MARK: - Parameters

/// One row of a page's Parameters table.
///
/// ```swift
/// ComponentParameter("role", type: "ButtonRole?", default: "nil",
///                    "`.destructive` tints the label red.")
/// ```
struct ComponentParameter: Identifiable, Hashable, Sendable {
    /// Argument label, modifier, or environment value as written at the call
    /// site (`role`, `.disabled(_:)`).
    let name: String
    /// Type as written in Swift (`ButtonRole?`, `Bool`).
    let type: String
    /// Default value as written in Swift, or nil when the parameter is required.
    let defaultValue: String?
    /// What it does, in one sentence.
    let purpose: String

    /// Name and type, since overloads can give two parameters one name (a
    /// string `label` and a builder `label`).
    var id: String { "\(name): \(type)" }

    init(_ name: String, type: String, default defaultValue: String? = nil, _ purpose: String) {
        self.name = name
        self.type = type
        self.defaultValue = defaultValue
        self.purpose = purpose
    }
}

/// The Parameters table: a four-column grid on regular width, stacked rows on
/// compact width. Each parameter is a row: 22 pt above and below its text and
/// 16 pt at the sides, like every library row.
struct ParameterTable: View {
    let parameters: [ComponentParameter]

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        Group {
            if sizeClass == .regular {
                grid
            } else {
                stacked
            }
        }
        .imCard()
    }

    /// Grid cells can't take `.imRowPadding()` (it spans the width), so each
    /// cell carries the row's top and bottom padding and the grid the sides.
    private var grid: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: IMTheme.Spacing.lg, verticalSpacing: 0) {
            GridRow {
                ForEach(["Name", "Type", "Default", "Purpose"], id: \.self) { heading in
                    Text(heading)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.secondary)
                        .rowCell()
                }
            }
            ForEach(parameters) { parameter in
                IMDivider()
                    .gridCellColumns(4)
                GridRow {
                    code(parameter.name, weight: .semibold).rowCell()
                    code(parameter.type, color: IMTheme.Text.secondary).rowCell()
                    code(parameter.defaultValue ?? "—", color: IMTheme.Text.secondary).rowCell()
                    Text(markdown: parameter.purpose)
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .rowCell()
                }
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(parameters) { parameter in
                if parameter.id != parameters.first?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                    code(parameter.name, weight: .semibold)
                    code(parameter.type, color: IMTheme.Text.secondary)
                    Text(markdown: parameter.purpose)
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                    if let defaultValue = parameter.defaultValue {
                        HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.xs) {
                            Text("Default")
                                .foregroundStyle(IMTheme.Text.secondary)
                            Text(defaultValue)
                                .monospaced()
                                .foregroundStyle(IMTheme.Text.primary)
                        }
                        .font(.footnote)
                    }
                }
                .imRowPadding()
            }
        }
    }

    private func code(_ text: String, weight: Font.Weight = .regular, color: Color = IMTheme.Text.primary) -> some View {
        Text(text)
            .font(.subheadline.monospaced().weight(weight))
            .foregroundStyle(color)
            .environment(\.layoutDirection, .leftToRight)
    }
}

private extension View {
    /// A grid cell's share of the row rule: the row's top and bottom padding.
    func rowCell() -> some View {
        padding(.vertical, IMTheme.rowVerticalPadding)
    }
}

// MARK: - Accessibility

/// One Accessibility note. Every page covers VoiceOver, Dynamic Type, and
/// Reduce Motion — say "No motion." rather than leave one out.
struct AccessibilityNote: Identifiable, Hashable, Sendable {
    enum Topic: String, Sendable, Hashable {
        case voiceOver = "VoiceOver"
        case dynamicType = "Dynamic Type"
        case reduceMotion = "Reduce Motion"
        case touchTarget = "Touch Target"
        case contrast = "Contrast"

        var systemImage: String {
            switch self {
            case .voiceOver: "speaker.wave.2"
            case .dynamicType: "textformat.size"
            case .reduceMotion: "figure.walk.motion"
            case .touchTarget: "hand.point.up.left"
            case .contrast: "circle.lefthalf.filled"
            }
        }
    }

    let topic: Topic
    let text: String

    var id: Topic { topic }

    static func voiceOver(_ text: String) -> Self { .init(topic: .voiceOver, text: text) }
    static func dynamicType(_ text: String) -> Self { .init(topic: .dynamicType, text: text) }
    static func reduceMotion(_ text: String) -> Self { .init(topic: .reduceMotion, text: text) }
    static func touchTarget(_ text: String) -> Self { .init(topic: .touchTarget, text: text) }
    static func contrast(_ text: String) -> Self { .init(topic: .contrast, text: text) }
}

/// The Accessibility notes: icon, topic, and note per row, in one card. Each
/// note is a row: 22 pt above and below its text and 16 pt at the sides.
struct AccessibilityNotes: View {
    let notes: [AccessibilityNote]

    /// One width for every glyph so the note text lines up.
    @ScaledMetric(relativeTo: .subheadline) private var iconColumnWidth = 24.0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(notes) { note in
                if note.id != notes.first?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
                HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.md) {
                    Image(systemName: note.topic.systemImage)
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                        .frame(width: iconColumnWidth)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                        Text(note.topic.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(IMTheme.Text.primary)
                        Text(markdown: note.text)
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .imRowPadding()
            }
        }
        .imCard()
    }
}

// MARK: - Related

/// Links to related entries, as chevron `IMListRow`s in one card. Ids that
/// aren't registered yet are skipped; a Showcase entry opens its scene.
struct RelatedLinks: View {
    let entries: [ComponentEntry]

    @Environment(\.openEntry) private var openEntry

    init(ids: [String]) {
        self.entries = ids.compactMap { CatalogRegistry.entry(id: $0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(entries) { entry in
                if entry.id != entries.first?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
                Button {
                    openEntry(entry)
                } label: {
                    IMListRow(
                        title: entry.title,
                        subtitle: entry.summary,
                        showsChevron: entry.category != .showcase
                    ) {
                        Image(systemName: entry.systemImage)
                            .font(.body)
                            .foregroundStyle(IMTheme.Text.primary)
                            .frame(width: 28)
                    } trailing: {
                        if entry.category == .showcase {
                            ShowcaseGlyph()
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .imCard()
    }
}

/// Trailing mark on rows that open a Showcase scene full-screen, in place of
/// a drill-in chevron.
struct ShowcaseGlyph: View {
    var body: some View {
        Image(systemName: "arrow.up.left.and.arrow.down.right")
            .font(.caption.weight(.semibold))
            .foregroundStyle(IMTheme.Icon.muted)
            .accessibilityLabel("Opens full screen")
    }
}

extension Text {
    /// Text from inline Markdown, so reference copy can mark API names as
    /// `code`.
    init(markdown: String) {
        self.init(LocalizedStringKey(markdown))
    }
}

/// Opens a catalog entry from inside a page: pushes a component page onto the
/// detail stack, or presents a Showcase scene full-screen. Provided by
/// `CatalogRoot`.
struct OpenEntryAction {
    private let action: @MainActor (ComponentEntry) -> Void

    init(_ action: @escaping @MainActor (ComponentEntry) -> Void) {
        self.action = action
    }

    @MainActor
    func callAsFunction(_ entry: ComponentEntry) {
        action(entry)
    }
}

extension EnvironmentValues {
    @Entry var openEntry = OpenEntryAction { _ in }
}
