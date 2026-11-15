import SwiftUI

/// Top-anchored transient surface: shows on a `IMBanner.Item?` binding becoming
/// non-nil, auto-dismisses after `duration`, swipe-up dismisses immediately.
///
/// Attach `.imBanner(item: $item)` to your scene-root view so the banner
/// overlays the full screen rather than just a sub-component. Pattern mirrors
/// `.sheet(item:)` so it composes idiomatically with `@State`.
public enum IMBanner {
    /// Payload that drives a single banner presentation. Set the binding to a
    /// non-nil `Item` to present the banner; it clears itself after
    /// `duration`, on tap, or on an upward swipe.
    public struct Item: Identifiable, Hashable, Sendable, IMTransientItem {
        public let id: UUID
        public var title: String
        public var message: String?
        public var style: Style
        public var duration: Duration

        public init(
            id: UUID = UUID(),
            title: String,
            message: String? = nil,
            style: Style = .info,
            duration: Duration = .seconds(4)
        ) {
            self.id = id
            self.title = title
            self.message = message
            self.style = style
            self.duration = duration
        }
    }

    /// The banner's semantic accent — its leading glyph and tint. Aliases the
    /// shared `IMSemantic` axis so `.info` / `.success` / `.warning` /
    /// `.destructive` resolve to one color and one SF Symbol everywhere; call
    /// sites keep spelling the bare cases.
    public typealias Style = IMSemantic
}

private struct BannerModifier: ViewModifier {
    @Binding var item: IMBanner.Item?
    let onTap: ((IMBanner.Item) -> Void)?
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The banner card's look, read where the banner is attached: the scrim
    /// takes the same one, so a frosted banner doesn't sit on an opaque band.
    @Environment(\.imSurfaceLook) private var look

    /// Height of the scrim behind the banner — tall enough to cover the
    /// banner plus its slide-in travel before fading out.
    private let scrimHeight: CGFloat = 220

    /// Gradient location where the scrim starts fading from fully opaque
    /// toward clear.
    private let scrimFadeStart: CGFloat = 0.2

    func body(content: Content) -> some View {
        content
            // Report presentation UP the tree so an enclosing
            // `.imFloatingActions` hub moves its button out of the banner's
            // way. ORed into the subtree's value (`transformPreference`) so
            // stacked overlay modifiers' reports compose.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || (item != nil) }
            // Scrim + banner share one overlay so the present/dismiss animation
            // is scoped to the overlay's own ZStack — it can't leak into the
            // wrapped app content the way an outer `.animation(value:)` would.
            //
            // A scrim behind the banner — fills the top of the screen in the
            // banner card's own look, so the card blends into the scrim, with
            // only its edge and elevation shadow defining it. The scrim fades
            // to clear over the lower portion so the page re-emerges below.
            // Each layer keeps its own transition (scrim fades; banner slides
            // in).
            .overlay(alignment: .top) {
                ZStack(alignment: .top) {
                    if item != nil {
                        scrim
                            .frame(height: scrimHeight)
                            .frame(maxWidth: .infinity)
                            .ignoresSafeArea(edges: [.top, .horizontal])
                            .allowsHitTesting(false)
                            .transition(.opacity)
                    }

                    if let item {
                        BannerView(item: item)
                            .padding(.top, tokens.spacing.sm)
                            .padding(.horizontal, tokens.spacing.lg)
                            .imDragDismiss(
                                direction: .up,
                                threshold: tokens.motion.dismissThresholdCompact,
                                onDismiss: { self.item = nil }
                            )
                            .onTapGesture { tap(item) }
                            // The banner is one element (see `BannerView`);
                            // with a tap action, that element is a button
                            // whose VoiceOver activate runs the same tap.
                            .modifier(BannerButtonAccessibility(isButton: onTap != nil) { tap(item) })
                            // Slides in from the top under normal motion; straight
                            // cross-dissolve under Reduce Motion.
                            .transition(.imPresentationEdge(.top, reduceMotion: reduceMotion))
                    }
                }
                // Present/dismiss with `presentSpring`; softened to the gentle
                // `overlayFade` ease under Reduce Motion. Scoped here (not on the
                // wrapped content) so app content never inherits it.
                .animation(tokens.motion.resolved(tokens.motion.presentSpring, reduceMotion: reduceMotion), value: item?.id)
            }
            .imAutoDismiss($item)
    }

    /// The scrim's fill. Solid: opaque `IMTheme.Surface.primary`, like the
    /// solid card. Otherwise the frost a frosted card draws —
    /// `IMBackdropBlur` at `IMTheme.Frosted.blurRadius` under
    /// `IMTheme.Frosted.fill` — so a frosted banner sits on frost, not on a
    /// white band. Either way opaque through `scrimFadeStart`, then fading
    /// to clear at the bottom.
    @ViewBuilder private var scrim: some View {
        if look == .solid {
            scrimFade(IMTheme.Surface.primary)
        } else {
            ZStack {
                IMBackdropBlur(radius: IMTheme.Frosted.blurRadius)
                IMTheme.Frosted.fill
            }
            .mask { scrimFade(.black) }
        }
    }

    /// `color` opaque through `scrimFadeStart`, fading to clear at the
    /// bottom.
    private func scrimFade(_ color: Color) -> LinearGradient {
        LinearGradient(
            stops: [
                .init(color: color, location: 0.0),
                .init(color: color, location: scrimFadeStart),
                .init(color: color.opacity(0), location: 1.0),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// A tap (or VoiceOver's activate): dismiss, then the caller's action.
    /// Dismissing first lets the action present a follow-up banner, which a
    /// later `item = nil` would clear.
    private func tap(_ presented: IMBanner.Item) {
        item = nil
        onTap?(presented)
    }
}

/// An actionable banner reads as one button, and VoiceOver's activate runs
/// its tap. Without a tap action it stays a plain element: an accessibility
/// action alone would make it a button.
private struct BannerButtonAccessibility: ViewModifier {
    let isButton: Bool
    let activate: () -> Void

    func body(content: Content) -> some View {
        if isButton {
            content
                .accessibilityAddTraits(.isButton)
                .accessibilityAction(.default, activate)
        } else {
            content
        }
    }
}

private struct BannerView: View {
    let item: IMBanner.Item
    @Environment(\.imTokens) private var tokens

    /// Tighter-than-`xs` gap between title and message so the two lines read
    /// as one statement.
    private let textSpacing: CGFloat = 2

    var body: some View {
        HStack(alignment: .top, spacing: tokens.spacing.md) {
            Image(systemName: item.style.systemImage)
                .font(.title3)
                .foregroundStyle(item.style.color(tokens.semantic))
                // The glyph speaks the severity ("Warning", "Error"), so
                // color and shape aren't the only signal; info stays silent.
                .accessibilityLabel(item.style.severityLabel ?? "")
                .accessibilityHidden(item.style.severityLabel == nil)

            VStack(alignment: .leading, spacing: textSpacing) {
                Text(item.title)
                    .font(tokens.typography.rowTitle)
                    .foregroundStyle(IMTheme.Text.primary)
                if let message = item.message {
                    Text(message)
                        .font(tokens.typography.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(tokens.spacing.md)
        .imCard()
        // While solid, a hairline outline in the selection-ring gray — the
        // Selected List Item's ring — so every transient floating surface
        // reads with the same definition over the page. Frost and the tint
        // carry their own edge.
        .imSolidOutline(RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous))
        // One VoiceOver element: the severity, the title, then the message
        // ("Error, Upload failed, Check your connection").
        .accessibilityElement(children: .combine)
    }
}

extension View {
    /// Show a top-anchored banner whenever `item.wrappedValue` is non-nil.
    /// Banners auto-dismiss after `item.duration`; tapping or swiping up
    /// dismisses immediately, setting the item back to `nil`. Mirrors
    /// `.sheet(item:)`. Attach to your scene-root view so the banner overlays
    /// the full screen.
    ///
    /// VoiceOver reads the banner as one element: the severity of a
    /// success, warning, or destructive style ("Success", "Warning",
    /// "Error"), then the title, then the message. An info banner reads its
    /// title and message alone.
    ///
    /// Pass `onTap` to make the banner actionable: a tap dismisses the
    /// banner, then calls `onTap` with the item it showed, so the action can
    /// present another banner by setting the binding again. Swiping up and
    /// the auto-dismiss timer never call it. With an `onTap`, VoiceOver
    /// announces the banner as one button.
    ///
    /// The banner, and the band it rides at the top of the screen, follow
    /// the app's surface setting (`IMTokens.surfaceFill`) where the banner is
    /// attached: solid, or frosted in a frosted app; solid under Reduce
    /// Transparency.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the banner's way — overlays take the
    /// user's attention and always render above a floating hub.
    public func imBanner(
        item: Binding<IMBanner.Item?>,
        onTap: ((IMBanner.Item) -> Void)? = nil
    ) -> some View {
        modifier(BannerModifier(item: item, onTap: onTap))
    }
}

// MARK: - Previews

struct BannerPreviewContent: View {
    @State private var item: IMBanner.Item? = IMBanner.Item(
        title: "Synced successfully",
        message: "Your library is up to date.",
        style: .success,
        duration: .seconds(60)
    )

    var body: some View {
        ScrollView {
            VStack(spacing: IMTheme.Spacing.lg) {
                ForEach(0..<20, id: \.self) { i in
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(height: 64)
                        .overlay(
                            Text("Placeholder row \(i + 1)")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                        )
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
        .imBanner(item: $item)
    }
}

#Preview("IMBanner") {
    BannerPreviewContent()
}

#Preview("IMBanner · Dark") {
    BannerPreviewContent()
        .preferredColorScheme(.dark)
}
