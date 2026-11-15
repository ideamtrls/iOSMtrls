import SwiftUI

/// The canonical semantic axis shared by status-bearing primitives — `IMTag`
/// and `IMBanner` — so info/success/warning/destructive resolve to one color
/// and one SF Symbol everywhere instead of each primitive re-deciding.
///
/// The case set is the four *charged* roles; a primitive with an additional
/// uncharged case (`IMTagTint.neutral`) keeps that case on its own type and
/// delegates only its semantic cases here. Color resolution takes the live
/// `IMTokens.Semantic` set so per-subtree `.imTokens` re-tints flow through.
public enum IMSemantic: Sendable, Hashable {
    /// Informational — neutral status worth noticing (default: system blue).
    case info
    /// Success / confirmation — completed, active, healthy (default: green).
    case success
    /// Warning / attention — needs a look, degraded (default: yellow).
    case warning
    /// Destructive / error — failed, blocked, removal (default: red).
    case destructive

    /// The tint color for this role, resolved against the inherited token set
    /// so per-subtree semantic re-tints flow through. A banner's accent reads
    /// it, and a tag's wash is it at a per-hue opacity, applied by the
    /// caller. A tag labels in it when an app sets its own color for the
    /// role, and in a text-grade shade of the stock color otherwise.
    public func color(_ semantic: IMTokens.Semantic) -> Color {
        switch self {
        case .info:        return semantic.info
        case .success:     return semantic.success
        case .warning:     return semantic.warning
        case .destructive: return semantic.destructive
        }
    }

    /// Filled SF Symbol that reads as this role at a glance — the leading glyph
    /// on an `IMBanner`.
    public var systemImage: String {
        switch self {
        case .info:        return "info.circle.fill"
        case .success:     return "checkmark.circle.fill"
        case .warning:     return "exclamationmark.triangle.fill"
        case .destructive: return "xmark.octagon.fill"
        }
    }

    /// The severity VoiceOver speaks for this role's glyph, ahead of the
    /// banner's title: "Success", "Warning", "Error". `nil` for `.info`,
    /// whose glyph stays silent — the title alone carries plain news.
    var severityLabel: String? {
        switch self {
        case .info:        return nil
        case .success:     return "Success"
        case .warning:     return "Warning"
        case .destructive: return "Error"
        }
    }
}
