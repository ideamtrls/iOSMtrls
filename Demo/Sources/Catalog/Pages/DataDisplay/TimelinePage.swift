import SwiftUI
import iOSMtrls

struct TimelinePage: View {
    static let entry = ComponentEntry(
        id: "timeline",
        category: .dataDisplay,
        title: "Timeline",
        summary: "Vertical activity rail with markers",
        systemImage: "point.bottomleft.forward.to.point.topright.scurvepath",
        keywords: ["IMTimeline", "IMTimelineRow", "IMTimelineDot", "IMTimelinePosition", "activity", "history", "steps", "rail"],
        related: ["avatar", "listRow", "card", "socialScene"]
    ) { TimelinePage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMTimeline(orderSteps) { step in
                TimelineStepLabel(step: step)
            }
            .imCard(padding: .imBlock)
        } examples: {
            ExampleGroup("Variants") {
                Example("Default dots") {
                    // example: Default dots
                    IMTimeline(orderSteps) { step in
                        TimelineStepLabel(step: step)
                    }
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Status tints") {
                    // example: Status tints
                    IMTimeline(orderSteps, marker: { step in
                        IMTimelineDot(tint: step.tint)
                    }, content: { step in
                        TimelineStepLabel(step: step)
                    })
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Avatar markers") {
                    // example: Avatar markers
                    IMTimeline(teamActivity, marker: { event in
                        IMAvatar(url: nil, name: event.person, size: .sm)
                    }, content: { event in
                        TimelineEventLabel(event: event)
                    })
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Single rows") {
                    // example: Single rows
                    VStack(spacing: 0) {
                        IMTimelineRow(title: "Order placed", subtitle: "9:41 AM", position: .first)
                        IMTimelineRow(title: "Shipped", subtitle: "2:15 PM", position: .middle, tint: IMTheme.Semantic.info)
                        IMTimelineRow(title: "Delivered", subtitle: "5:30 PM", position: .last, tint: IMTheme.Semantic.success)
                    }
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Custom row content") {
                    // example: Custom row content
                    VStack(spacing: 0) {
                        IMTimelineRow(position: .first, tint: IMTheme.Semantic.success) {
                            HStack {
                                Text("Build passed")
                                    .font(.headline)
                                Spacer()
                                IMTag("main", tint: .info)
                            }
                        }
                        IMTimelineRow(position: .last) {
                            Text("Deploy queued")
                                .font(.headline)
                        }
                    }
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "data", type: "Data",
            "`IMTimeline`: the rows' source collection, in top-to-bottom order. The container works out each row's position."
        ),
        .init(
            "id", type: "KeyPath<Data.Element, ID>",
            "Identity of each element. Omit it when the elements are `Identifiable`."
        ),
        .init(
            "marker", type: "(Data.Element) -> some View",
            "The rail marker per element. Omit it for the default `IMTimelineDot`. Keep markers one width so the rail stays straight."
        ),
        .init(
            "content", type: "(Data.Element) -> some View",
            "The content beside each marker."
        ),
        .init(
            "position", type: "IMTimelinePosition", default: ".middle",
            "`IMTimelineRow`: `.first`, `.middle`, `.last`, or `.only`, which decides the connector segments above and below the marker."
        ),
        .init(
            "title / subtitle", type: "String, String?", default: "subtitle: nil",
            "`IMTimelineRow` string form: headline text with an optional caption line."
        ),
        .init(
            "tint", type: "Color", default: "IMTheme.selectionRing",
            "`IMTimelineRow` and `IMTimelineDot`: the dot color. Pass `IMTheme.Semantic.*` for status rows."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Rows read in order as their content. The dots and connector line are hidden from VoiceOver, so put the status in the row's text, not only in its tint."),
        .dynamicType("Content text scales with text size and rows grow taller, with the connector stretching to meet the next marker. Avatar markers keep their fixed size."),
        .reduceMotion("No motion."),
    ]
}

private struct OrderStep: Identifiable {
    let id: Int
    let title: String
    let time: String
    let tint: Color
}

private let orderSteps = [
    OrderStep(id: 0, title: "Order placed", time: "9:41 AM", tint: IMTheme.selectionRing),
    OrderStep(id: 1, title: "Payment confirmed", time: "9:43 AM", tint: IMTheme.Semantic.info),
    OrderStep(id: 2, title: "Delayed at depot", time: "2:15 PM", tint: IMTheme.Semantic.warning),
    OrderStep(id: 3, title: "Delivered", time: "5:30 PM", tint: IMTheme.Semantic.success),
]

private struct TimelineStepLabel: View {
    let step: OrderStep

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

private struct TeamEvent: Identifiable {
    let id: Int
    let person: String
    let action: String
    let time: String
}

private let teamActivity = [
    TeamEvent(id: 0, person: "Ada Lovelace", action: "commented", time: "2h ago"),
    TeamEvent(id: 1, person: "Grace Hopper", action: "merged a branch", time: "4h ago"),
    TeamEvent(id: 2, person: "Alan Turing", action: "closed the issue", time: "6h ago"),
]

private struct TimelineEventLabel: View {
    let event: TeamEvent

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(event.person)
                .font(.subheadline.weight(.medium))
            Text("\(event.action) · \(event.time)")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
    }
}
