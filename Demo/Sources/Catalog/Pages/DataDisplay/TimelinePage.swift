import SwiftUI
import iOSMtrls

struct TimelinePage: View {
    static let entry = ComponentEntry(
        id: "timeline",
        category: .dataDisplay,
        title: "Timeline",
        summary: "Vertical activity rail with markers",
        systemImage: "point.bottomleft.forward.to.point.topright.scurvepath",
        keywords: ["IMTimeline", "IMTimelineRow", "IMTimelineDot", "IMTimelineLabel", "IMTimelinePosition", "imTimelineFirstLine", "activity", "history", "steps", "rail", "agenda"]
    ) { TimelinePage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewTimeline()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            DeliveryTracking()
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
        }
    }

}

private func openDeliveryWindow() {}

private struct DraftStep: Identifiable {
    let id: Int
    let title: String
    let time: String
}

private let draftSteps = [
    DraftStep(id: 0, title: "Draft created", time: "9:41 AM"),
    DraftStep(id: 1, title: "Shared with the team", time: "10:05 AM"),
    DraftStep(id: 2, title: "Comments resolved", time: "2:15 PM"),
    DraftStep(id: 3, title: "Published", time: "5:30 PM"),
]

private struct TimelineStepLabel: View {
    let step: DraftStep

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(step.title)
                .font(.headline)
            Text(step.time)
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
    }
}

private struct DeliveryTracking: View {
    var body: some View {
        VStack(spacing: 0) {
            IMTimelineRow(title: "Order placed", subtitle: "9:41 AM", position: .first)
            IMTimelineRow(title: "Payment confirmed", subtitle: "9:43 AM", position: .middle, tint: IMTheme.Semantic.info)
            IMTimelineRow(position: .middle, tint: IMTheme.Semantic.warning) {
                HStack(alignment: .top) {
                    IMTimelineLabel(title: "Delayed at depot", subtitle: "2:15 PM")
                    Spacer(minLength: IMTheme.Spacing.sm)
                    IMTag("Weather", systemImage: "cloud.rain", tint: .warning)
                }
            }
            IMTimelineRow(position: .middle, tint: IMTheme.Semantic.success) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Now · 4:52 PM")
                        .font(IMTheme.Typography.caption.weight(.semibold))
                        .foregroundStyle(IMTheme.Semantic.success)
                        .imTimelineFirstLine(IMTheme.Typography.caption)
                    Text("Out for delivery")
                        .font(.headline)
                }
            }
            IMTimelineRow(position: .last) {
                Button(action: openDeliveryWindow) {
                    IMTimelineLabel(title: "Delivery window", subtitle: "5:00 – 7:00 PM")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct PreviewTimeline: View {
    var body: some View {
        IMTimeline(draftSteps) { step in
            TimelineStepLabel(step: step)
        }
    }
}
