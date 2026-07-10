import SwiftUI
import iOSMtrls

struct IMAvatarPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imAvatar",
        section: .content,
        title: "Avatar",
        subtitle: "Portrait with initials fallback",
        intro: "Portrait with an optional initials fallback, in a circle or rounded-square silhouette. Three sizes — sm, md, lg — sized to typical row and header contexts.",
        systemImage: "person.crop.circle.fill"
    ) { IMAvatarPage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            // Shapes order roundest → squarest; within each row sizes run
            // largest → smallest. The square radii ride the radius scale
            // (lg → md → sm), tagged with a tiny legend.
            catalogGroup(title: "Circle") {
                shapeRow(.circle, initials: "Jane Doe")
            }
            catalogGroup(title: "Square") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    shapeRow(.square(cornerRadius: IMTheme.Radius.lg), initials: "Alex Rivera", legend: "radius lg")
                    shapeRow(.square(cornerRadius: IMTheme.Radius.md), initials: "Taylor Smith", legend: "radius md")
                    shapeRow(.square(cornerRadius: IMTheme.Radius.sm), initials: "Christopher Knight", legend: "radius sm")
                }
            }
        }
    }

    @ViewBuilder
    private func shapeRow(_ shape: IMAvatar.Shape, initials: String, legend: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            HStack(spacing: IMTheme.Spacing.md) {
                IMAvatar(url: nil, initials: initials, size: .lg, shape: shape)
                IMAvatar(url: nil, initials: initials, size: .md, shape: shape)
                IMAvatar(url: nil, initials: initials, size: .sm, shape: shape)
            }
            if let legend {
                Text(legend)
                    .font(.caption2.monospaced())
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

struct IMCalendarPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imCalendar",
        section: .content,
        title: "Calendar",
        subtitle: "Month grid with day selection",
        intro: "Month-at-a-glance calendar — bare day numerals with a solid accent ring on today, a neutral highlight on the selected day, and per-day event dots capped at three; day taps report through the selection binding. Flat by nature: place it on a full-bleed surface or inside a card for the elevated treatment.",
        systemImage: "calendar"
    ) { IMCalendarPage() }

    // Selected day per demo instance and a fixed displayed month, derived from
    // today — app code.
    @State private var flatDay: Date = Date()
    @State private var cardDay: Date = Date()
    private let month = Date()

    // Sample event counts keyed by day-of-month so a handful of days show dots.
    private var markers: (Date) -> Int {
        let counts: [Int: Int] = [3: 1, 7: 3, 12: 2, 18: 1, 24: 3, 28: 2]
        return { day in counts[Calendar.current.component(.day, from: day), default: 0] }
    }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMCalendar(month: month, selection: $flatDay, markers: markers)
            } card: {
                IMCalendar(month: month, selection: $cardDay, markers: markers)
            }
        }
    }
}

struct IMTagPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imTag",
        section: .content,
        title: "Tag",
        subtitle: "Tinted pill label",
        intro: "Pill-shaped label with an optional leading icon and a semantic tint (.neutral / .info / .success / .warning / .destructive).",
        systemImage: "tag.fill"
    ) { IMTagPage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Variants") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.sm) {
                        IMTag("Neutral")
                        IMTag("With icon", systemImage: "star.fill")
                        IMTag("Info", tint: .info)
                    }
                    HStack(spacing: IMTheme.Spacing.sm) {
                        IMTag("Success", systemImage: "checkmark", tint: .success)
                        IMTag("Warning", systemImage: "exclamationmark.triangle", tint: .warning)
                        IMTag("Error", systemImage: "xmark", tint: .destructive)
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct IMBadgePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imBadge",
        section: .content,
        title: "Badge",
        subtitle: "Dot or count indicator",
        intro: "Micro-indicator that attaches to another element — dot for unread state or count for notifications. Sits at the top-trailing corner with a thin surface ring so it stays legible against any background.",
        systemImage: "1.circle.fill"
    ) { IMBadgePage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Dots") {
                HStack(spacing: IMTheme.Spacing.xl) {
                    IMAvatar(url: nil, initials: "JD", size: .md)
                        .imBadge()
                    IMAvatar(url: nil, initials: "AR", size: .md)
                        .imBadge(tint: IMTheme.Semantic.info)
                    IMAvatar(url: nil, initials: "TS", size: .md)
                        .imBadge(tint: IMTheme.Semantic.success)
                }
                .frame(maxWidth: .infinity)
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Counts") {
                HStack(spacing: IMTheme.Spacing.xl) {
                    Image(systemName: "bell.fill")
                        .font(.title)
                        .foregroundStyle(IMTheme.Text.primary)
                        .imBadge(count: 3)
                    Image(systemName: "envelope.fill")
                        .font(.title)
                        .foregroundStyle(IMTheme.Text.primary)
                        .imBadge(count: 12)
                    Image(systemName: "tray.fill")
                        .font(.title)
                        .foregroundStyle(IMTheme.Text.primary)
                        .imBadge(count: 142)
                }
                .frame(maxWidth: .infinity)
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Zero count") {
                HStack(spacing: IMTheme.Spacing.xl) {
                    VStack(spacing: IMTheme.Spacing.sm) {
                        Image(systemName: "bell.fill")
                            .font(.title)
                            .foregroundStyle(IMTheme.Text.primary)
                            .imBadge(count: 0)
                        Text("count: 0")
                            .font(.caption.monospaced())
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    VStack(spacing: IMTheme.Spacing.sm) {
                        Image(systemName: "bell.fill")
                            .font(.title)
                            .foregroundStyle(IMTheme.Text.primary)
                            .imBadge(count: 5)
                        Text("count: 5")
                            .font(.caption.monospaced())
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct IMRemoteImagePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imRemoteImage",
        section: .content,
        title: "Remote Image",
        tileTitle: "Image",
        subtitle: "Async image with fallback",
        intro: "Async-loaded square image with a rounded shape and a fallback view for the loading/error states. Goes through URLCache.shared via AsyncImage.",
        systemImage: "photo.fill"
    ) { IMRemoteImagePage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Fallbacks") {
                HStack(spacing: IMTheme.Spacing.md) {
                    VStack(spacing: 4) {
                        IMRemoteImage(url: nil, size: 60, cornerRadius: IMTheme.Radius.sm)
                        Text("nil url").font(.caption2).foregroundStyle(IMTheme.Text.secondary)
                    }
                    VStack(spacing: 4) {
                        IMRemoteImage(
                            url: URL(string: "https://example.com/missing.png"),
                            size: 60,
                            cornerRadius: IMTheme.Radius.sm,
                            fallbackSystemImage: "music.note"
                        )
                        Text("fallback").font(.caption2).foregroundStyle(IMTheme.Text.secondary)
                    }
                    VStack(spacing: 4) {
                        IMRemoteImage(
                            url: nil,
                            size: 60,
                            cornerRadius: IMTheme.Radius.lg,
                            fallback: {
                                Image(systemName: "globe")
                                    .font(.system(size: 30))
                                    .foregroundStyle(.tint)
                            }
                        )
                        Text("custom").font(.caption2).foregroundStyle(IMTheme.Text.secondary)
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LabeledContentRowPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "labeledContentRow",
        section: .content,
        title: "Labeled Content",
        tileTitle: "Labeled",
        subtitle: "Label/value row",
        intro: "Flat row for label/value pairs. The non-tappable cousin of IMListRow — applied via .labeledContentStyle(.imRow) on SwiftUI's LabeledContent.",
        systemImage: "list.bullet.rectangle"
    ) { LabeledContentRowPage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Label / value rows") {
                VStack(spacing: 0) {
                    LabeledContent("Version", value: "1.0.0")
                        .labeledContentStyle(.imRow)
                    LabeledContent("Build", value: "2026.05.19")
                        .labeledContentStyle(.imRow)
                    LabeledContent("Account") {
                        Text("jdennis@gmail.com")
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    .labeledContentStyle(.imRow)
                }
            }
        }
    }
}

struct ProgressViewStylesPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "progressViewStyles",
        section: .content,
        title: "Progress",
        subtitle: "Spinner & bar styles",
        intro: "Two ProgressView styles: .imSpinner (a card-framed centered spinner) and .imBar (a flat linear progress bar with a value readout).",
        systemImage: "timelapse"
    ) { ProgressViewStylesPage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Spinner") {
                VStack(spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.md) {
                        ProgressView { Text("Loading") }
                            .progressViewStyle(.imSpinner)
                            .frame(maxWidth: .infinity)
                        ProgressView()
                            .progressViewStyle(.imSpinner(compact: true))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Bar") {
                AnimatedUploadBar()
            }
        }
    }
}

struct IMSkeletonPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imSkeleton",
        section: .content,
        title: "Skeleton",
        subtitle: "Shimmer loading placeholders",
        intro: "Shimmer placeholders for content that hasn't loaded yet. Three shapes — circle, rect, multi-line text. All share a 1.2s left-to-right gradient sweep.",
        systemImage: "rectangle.dashed"
    ) { IMSkeletonPage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Row & text") {
                VStack(spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMSkeleton.circle(diameter: 40)
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                            IMSkeleton.rect(height: 14)
                            IMSkeleton.rect(height: 10)
                        }
                    }
                    .padding(IMTheme.Spacing.lg)
                    .imCard()

                    VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                        IMSkeleton.text(lines: 3)
                    }
                    .padding(IMTheme.Spacing.lg)
                    .imCard()
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            // Preferred pattern: shimmer the REAL layout — render it redacted
            // and sweep it — instead of hand-maintaining a skeleton twin.
            catalogGroup(title: "Redacted") {
                HStack(spacing: IMTheme.Spacing.md) {
                    IMAvatar(url: nil, initials: "AL", size: .md)
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                        Text("Ada Lovelace")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("Wrote the first algorithm intended for a machine.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.primary)
                    }
                    Spacer(minLength: 0)
                }
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard()
                .redacted(reason: .placeholder)
                .imShimmer()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct IMEmptyStatePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imEmptyState",
        section: .content,
        title: "Empty State",
        tileTitle: "Empty",
        subtitle: "Icon + message for empty screens",
        intro: "Centered icon + title + description for empty list/search/error states, with an optional primary action button.",
        systemImage: "tray.fill"
    ) { IMEmptyStatePage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Variants") {
                VStack(spacing: IMTheme.Spacing.lg) {
                    IMEmptyState(
                        title: "No items yet",
                        systemImage: "tray",
                        description: "Pull to refresh once you've added something."
                    )
                    IMEmptyState(
                        title: "No results",
                        systemImage: "magnifyingglass",
                        description: "Try a different query.",
                        action: .init(title: "Reset", systemImage: "arrow.counterclockwise") {}
                    )
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

/// Looping demo for `.imBar` — drives `value` from 0 to 1 over 3s on a
/// `TimelineView` clock so the bar (and the % readout) refresh continuously
/// without needing a Timer or animation-bind dance.
private struct AnimatedUploadBar: View {
    private let cycle: Double = 3
    @State private var isVisible = false

    var body: some View {
        // Pause the 20Hz timeline when the page isn't on-screen so the demo
        // doesn't keep recomputing progress while pushed under other catalog
        // pages in the navigation stack.
        TimelineView(.animation(minimumInterval: 0.05, paused: !isVisible)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let progress = t.truncatingRemainder(dividingBy: cycle) / cycle

            ProgressView(value: progress) {
                Text("Uploading")
            } currentValueLabel: {
                Text("\(Int(progress * 100))%").monospacedDigit()
            }
            .progressViewStyle(.imBar)
        }
        .onAppear { isVisible = true }
        .onDisappear { isVisible = false }
    }
}

struct IMDividerPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imDivider",
        section: .content,
        title: "Divider",
        subtitle: "1pt hairline separator",
        intro: "A 1pt hairline at IMTheme.separator — for separating rows or groups within a card. Supports a leading inset to line up with content under a row's leading icon.",
        systemImage: "minus"
    ) { IMDividerPage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Default & inset") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    Text("Above")
                    IMDivider()
                    Text("Between")
                    IMDivider(inset: 14)
                    Text("Below (inset 14)")
                }
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(IMTheme.Surface.primary)
            }
        }
    }
}

struct IMTimelinePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imTimeline",
        section: .content,
        title: "Timeline",
        subtitle: "Vertical activity rail",
        intro: "Vertical rail of markers connected by a line — dots by default, any view (avatars, icons) via the marker slot. Visual-only; wrap in .imCard() for the elevated surface.",
        systemImage: "calendar.day.timeline.left"
    ) { IMTimelinePage() }

    private struct OrderEvent: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
    }

    private let orderEvents: [OrderEvent] = [
        OrderEvent(id: 0, title: "Order placed",       subtitle: "9:41 AM"),
        OrderEvent(id: 1, title: "Payment confirmed",  subtitle: "9:43 AM"),
        OrderEvent(id: 2, title: "Shipped",            subtitle: "2:15 PM"),
        OrderEvent(id: 3, title: "Delivered",          subtitle: "5:30 PM"),
    ]

    private struct TeamEvent: Identifiable {
        let id: Int
        let initials: String
        let name: String
        let action: String
        let time: String
    }

    private let teamEvents: [TeamEvent] = [
        TeamEvent(id: 0, initials: "JD", name: "Jane Doe",    action: "commented",        time: "2h ago"),
        TeamEvent(id: 1, initials: "AR", name: "Alex Rivera",  action: "merged a branch",  time: "4h ago"),
        TeamEvent(id: 2, initials: "TS", name: "Taylor Smith", action: "closed the issue", time: "6h ago"),
    ]

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Default") {
                VStack(spacing: 0) {
                    IMTimelineRow(
                        title: orderEvents[0].title,
                        subtitle: orderEvents[0].subtitle,
                        position: .first
                    )
                    IMTimelineRow(
                        title: orderEvents[1].title,
                        subtitle: orderEvents[1].subtitle,
                        position: .middle
                    )
                    IMTimelineRow(
                        title: orderEvents[2].title,
                        subtitle: orderEvents[2].subtitle,
                        position: .middle
                    )
                    IMTimelineRow(
                        title: orderEvents[3].title,
                        subtitle: orderEvents[3].subtitle,
                        position: .last,
                        tint: IMTheme.Semantic.success
                    )
                }
                .imCard(padding: .imBlock)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Markers") {
                // The container derives first/middle/last positions itself.
                IMTimeline(teamEvents, id: \.id) { event in
                    IMAvatar(url: nil, initials: event.initials, size: .sm)
                } content: { event in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.name).font(.subheadline).fontWeight(.medium)
                        Text("\(event.action) · \(event.time)")
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
                .imCard(padding: .imBlock)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct IMBackdropBlurPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imBackdropBlur",
        section: .content,
        title: "Backdrop Blur",
        tileTitle: "Blur",
        subtitle: "Tint-free blur over content",
        intro: "The raw Gaussian blur the modal overlays layer over whatever sits behind them — the softened backdrop under a sheet, banner, or actions grid. A true blur of the content below with no vibrancy tint, unlike SwiftUI Materials, so the substrate's own color and brightness come through. Default radius roughly matches the system's thin material.",
        systemImage: "drop.fill"
    ) { IMBackdropBlurPage() }

    // Same photo source the Gallery scene uses, so the softening is easy to
    // read: the image is shown crisp, then again under IMBackdropBlur.
    private let photoURL = URL(string: "https://picsum.photos/seed/iosmtrls-blur/600/600")
    private let imageSize: CGFloat = 300

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Default") {
                photoBlock
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Blurred") {
                VStack(spacing: IMTheme.Spacing.sm) {
                    photoBlock
                        .overlay {
                            IMBackdropBlur()
                                .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                        }
                    Text("The same image with IMBackdropBlur layered over it — softened, no tint.")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }

    private var photoBlock: some View {
        IMRemoteImage(
            url: photoURL,
            size: imageSize,
            cornerRadius: IMTheme.Radius.lg,
            fallback: {
                IMSkeleton.rect(width: imageSize, height: imageSize, cornerRadius: IMTheme.Radius.lg)
            }
        )
    }
}

enum ContentPages {
    @MainActor static let entries: [ComponentEntry] = [
        IMAvatarPage.entry,
        IMTimelinePage.entry,
        IMCalendarPage.entry,
        IMTagPage.entry,
        IMBadgePage.entry,
        IMDividerPage.entry,
        LabeledContentRowPage.entry,
        ProgressViewStylesPage.entry,
        IMRemoteImagePage.entry,
        IMBackdropBlurPage.entry,
        IMSkeletonPage.entry,
        IMEmptyStatePage.entry,
    ]
}
