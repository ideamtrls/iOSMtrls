import SwiftUI
import iOSMtrls

struct BannerPage: View {
    static let entry = ComponentEntry(
        id: "banner",
        category: .feedback,
        title: "Banner",
        summary: "Top-anchored status message that auto-dismisses",
        systemImage: "rectangle.topthird.inset.filled",
        keywords: ["imBanner", "IMBanner", "IMBanner.Item", "notification", "alert", "status", "info", "success", "warning", "error", "transient"],
        related: ["toast", "alert", "loadingOverlay", "socialScene"]
    ) { BannerPage() }

    var body: some View {
        BannerPageContent()
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imBanner(item:)", type: "Binding<IMBanner.Item?>",
            "Presents a banner while the binding is non-nil and clears it on dismissal. Attach it to the scene-root view so the banner covers the full screen."
        ),
        .init(
            "id", type: "UUID", default: "UUID()",
            "Identity of the presentation. A new item with a new id replaces the banner and restarts the timer."
        ),
        .init("title", type: "String", "Headline, in the headline font."),
        .init(
            "message", type: "String?", default: "nil",
            "Optional supporting line below the title, in the caption font."
        ),
        .init(
            "style", type: "IMBanner.Style", default: ".info",
            "Semantic accent for the glyph and tint: `.info`, `.success`, `.warning`, or `.destructive`."
        ),
        .init(
            "duration", type: "Duration", default: ".seconds(4)",
            "How long the banner stays before dismissing itself."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The banner is a plain element: VoiceOver reads the glyph, the title, then the message. Tapping it, or swiping up, dismisses it. Keep the title self-explanatory, because the banner can leave before it is reached."),
        .dynamicType("Title and message scale with text size, and the card grows in height to fit; long messages wrap."),
        .reduceMotion("The slide-in from the top becomes a cross-dissolve, and the spring softens to a gentle ease."),
        .contrast("Each style pairs its tint with a different SF Symbol, so status never relies on color alone."),
    ]
}

/// Owns the banner state and attaches `.imBanner` at the page's outermost view,
/// so the banner covers the whole screen rather than one example.
private struct BannerPageContent: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        ComponentPage(BannerPage.entry, parameters: BannerPage.parameters, accessibility: BannerPage.accessibility) {
            Button("Show Banner") {
                banner = IMBanner.Item(
                    title: "Sync Complete",
                    message: "All your changes are up to date."
                )
            }
            .buttonStyle(.imPrimary)
        } playground: {
            BannerPlayground(banner: $banner)
        } examples: {
            ExampleGroup("Variants") {
                Example("Info") {
                    // example: Info
                    // On the screen's root view: .imBanner(item: $banner)
                    Button("Check for Updates") {
                        banner = IMBanner.Item(
                            title: "Update Available",
                            message: "Version 2.4 adds offline maps.",
                            style: .info
                        )
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Success") {
                    // example: Success
                    // On the screen's root view: .imBanner(item: $banner)
                    Button("Save Changes") {
                        banner = IMBanner.Item(
                            title: "Changes Saved",
                            message: "Your profile is up to date.",
                            style: .success
                        )
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Warning") {
                    // example: Warning
                    // On the screen's root view: .imBanner(item: $banner)
                    Button("Check Storage") {
                        banner = IMBanner.Item(
                            title: "Storage Almost Full",
                            message: "Only 1.2 GB remains on this device.",
                            style: .warning
                        )
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Destructive") {
                    // example: Destructive
                    // On the screen's root view: .imBanner(item: $banner)
                    Button("Upload Photo") {
                        banner = IMBanner.Item(
                            title: "Upload Failed",
                            message: "Check your connection and try again.",
                            style: .destructive
                        )
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
            }

            ExampleGroup("Content") {
                Example("Title only") {
                    // example: Title only
                    // On the screen's root view: .imBanner(item: $banner)
                    Button("Mark as Read") {
                        banner = IMBanner.Item(title: "Marked as read", style: .success)
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Longer duration") {
                    // example: Longer duration
                    // On the screen's root view: .imBanner(item: $banner)
                    Button("Show Reminder") {
                        banner = IMBanner.Item(
                            title: "Trial Ends Soon",
                            message: "Subscribe before Friday to keep your projects.",
                            style: .warning,
                            duration: .seconds(8)
                        )
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
            }
        }
        .imBanner(item: $banner)
    }
}

/// Style, title, message, and duration, live.
private struct BannerPlayground: View {
    @Binding var banner: IMBanner.Item?
    @State private var style = Style.info
    @State private var title = "Sync Complete"
    @State private var hasMessage = true
    @State private var seconds = 4

    var body: some View {
        Playground {
            Button("Show Banner") {
                banner = IMBanner.Item(
                    title: title,
                    message: hasMessage ? Self.message : nil,
                    style: style.value,
                    duration: .seconds(seconds)
                )
            }
            .buttonStyle(.imPrimary)
        } controls: {
            IMMenuPicker("Style", selection: $style, options: Style.allCases, display: \.title)
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Title")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $title, placeholder: "Banner title", autocapitalization: .words)
            }
            Toggle("Message", isOn: $hasMessage)
                .toggleStyle(.imRow)
            IMStepper("Duration (seconds)", value: $seconds, in: 1...10)
        } code: {
            "banner = IMBanner.Item("
            "    title: \(title.swiftLiteral)\(trailingComma(hasMessage || style != .info || seconds != 4))"
            if hasMessage {
                "    message: \(Self.message.swiftLiteral)\(trailingComma(style != .info || seconds != 4))"
            }
            if style != .info {
                "    style: .\(style.accessor)\(trailingComma(seconds != 4))"
            }
            if seconds != 4 {
                "    duration: .seconds(\(seconds))"
            }
            ")"
            ""
            "// On the screen's root view:"
            ".imBanner(item: $banner)"
        }
    }

    private static let message = "All your changes are up to date."

    private func trailingComma(_ more: Bool) -> String { more ? "," : "" }

    enum Style: CaseIterable {
        case info, success, warning, destructive

        var title: String {
            switch self {
            case .info: "Info"
            case .success: "Success"
            case .warning: "Warning"
            case .destructive: "Destructive"
            }
        }

        var accessor: String {
            switch self {
            case .info: "info"
            case .success: "success"
            case .warning: "warning"
            case .destructive: "destructive"
            }
        }

        var value: IMBanner.Style {
            switch self {
            case .info: .info
            case .success: .success
            case .warning: .warning
            case .destructive: .destructive
            }
        }
    }
}
