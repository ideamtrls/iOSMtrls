import SwiftUI

/// Surface-card framing for SwiftUI's `DisclosureGroup`. Header is a card row
/// (caller's label leading, rotating chevron trailing) that toggles the
/// expanded state when tapped across its full width — at least 44 pt tall,
/// reaching into the row padding; expanded content slides in directly below
/// the header inside the same card.
///
/// `DisclosureGroupStyle` is publicly conformable, so this is the idiomatic
/// extension point — applied via `.disclosureGroupStyle(.imCard)`.
///
/// The header carries the row recipe (`.imRowPadding()`), like inputs, toggles,
/// and pickers, and the body its own `spacing.lg`/`spacing.md` padding;
/// `.imCard()` provides the chrome and propagates `.flat` to nested descendants.
///
/// ```
/// DisclosureGroup("Advanced", isExpanded: $expanded) {
///     Toggle("Strict mode", isOn: $strict).toggleStyle(.imRow)
/// }
/// .disclosureGroupStyle(.imCard)
/// ```
public struct IMCardDisclosureGroupStyle: DisclosureGroupStyle {
    /// The card's fill: solid, or frosted over artwork or photos.
    var fill: IMSurfaceFill = .solid

    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        DisclosureBody(configuration: configuration, fill: fill)
    }
}

extension DisclosureGroupStyle where Self == IMCardDisclosureGroupStyle {
    /// Surface-card disclosure: rotating chevron header that toggles a content
    /// slot below, all inside one `.imCard(fill: fill)`.
    public static var imCard: IMCardDisclosureGroupStyle { .init() }

    /// The card disclosure with a solid or frosted card.
    public static func imCard(fill: IMSurfaceFill) -> IMCardDisclosureGroupStyle {
        var style = IMCardDisclosureGroupStyle()
        style.fill = fill
        return style
    }
}

/// Bespoke expand/collapse spring — sits between `Motion.snapSpring` and
/// `Motion.presentSpring` so the content reveal breathes without lagging the chevron.
private let disclosureToggleSpring: Animation = .spring(response: 0.35, dampingFraction: 0.86)

/// Inner View struct holding the disclosure layout. The header carries the row
/// recipe, so it matches the inset and height of the rows around it (inputs,
/// pickers, toggles); the body carries its own padding.
private struct DisclosureBody: View {
    let configuration: IMCardDisclosureGroupStyle.Configuration
    let fill: IMSurfaceFill
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            Button {
                // Softened to the gentle `overlayFade` ease under Reduce Motion.
                withAnimation(tokens.motion.resolved(disclosureToggleSpring, reduceMotion: reduceMotion)) {
                    configuration.isExpanded.toggle()
                }
            } label: {
                HStack(spacing: tokens.spacing.md) {
                    configuration.label
                        .font(tokens.typography.rowTitle)
                        .foregroundStyle(IMTheme.Text.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(IMTheme.Icon.muted)
                        .rotationEffect(.degrees(configuration.isExpanded ? 0 : -90))
                }
                // The row padding sits outside the button, so the one-line
                // header takes taps 44 pt tall, reaching into that padding.
                .imMinimumHitArea()
            }
            .buttonStyle(.plain)
            // The library row rhythm, so the header matches the rows around it.
            .imRowPadding()
            // Keep the header above the collapsing content so the divider +
            // body can't draw over the header row as they slide up and out.
            .zIndex(1)

            if configuration.isExpanded {
                // Divider + body are grouped under one transition so they enter
                // and leave as a single motion — the toggle reads as one gesture
                // rather than the divider snapping while the body animates.
                VStack(spacing: 0) {
                    IMDivider()
                    VStack(alignment: .leading, spacing: tokens.spacing.md) {
                        configuration.content
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, tokens.spacing.lg)
                    .padding(.vertical, tokens.spacing.md)
                }
                // Slide + fade under normal motion; straight fade under RM.
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
                .zIndex(0)
            }
        }
        .imCard(fill: fill)
    }
}

// MARK: - Previews

struct DisclosurePreviewContent: View {
    @Binding var isExpanded: Bool

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Collapsed disclosure
            DisclosureGroup("Collapsed group") {
                Text("Hidden until tapped.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .disclosureGroupStyle(.imCard)

            // Expanded disclosure — bound to @Previewable @State
            DisclosureGroup("Advanced options", isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    Text("Option A")
                        .font(.subheadline)
                    Text("Option B")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            .disclosureGroupStyle(.imCard)
        }
        .padding(IMTheme.Spacing.lg)
    }
}

#Preview("Disclosure") {
    @Previewable @State var expanded = true
    DisclosurePreviewContent(isExpanded: $expanded)
        .background(IMTheme.Surface.page)
}

#Preview("Disclosure · Dark") {
    @Previewable @State var expanded = true
    DisclosurePreviewContent(isExpanded: $expanded)
        .background(IMTheme.Surface.page)
        .preferredColorScheme(.dark)
}
