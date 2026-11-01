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
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            OverlayDemoLauncher("Open Banner Demo") { ProfileScreen() }
        } playground: {
            BannerPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Info") {
                    OverlayDemoLauncher { UpdatesScreen() }
                }
                Example("Success") {
                    OverlayDemoLauncher { ProfileScreen() }
                }
                Example("Warning") {
                    OverlayDemoLauncher { StorageScreen() }
                }
                Example("Destructive") {
                    OverlayDemoLauncher { UploadScreen() }
                }
            }

            ExampleGroup("Content") {
                Example("Title only") {
                    OverlayDemoLauncher { InboxScreen() }
                }
                Example("Longer duration") {
                    OverlayDemoLauncher { TrialScreen() }
                }
            }

            ExampleGroup("Interaction") {
                Example("Tap to act") {
                    OverlayDemoLauncher { SuggestionScreen() }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imBanner(item:)", type: "Binding<IMBanner.Item?>",
            "Presents a banner while the binding is non-nil and clears it on dismissal. Attach it to the scene-root view so the banner covers the full screen."
        ),
        .init(
            "onTap", type: "((IMBanner.Item) -> Void)?", default: "nil",
            "Runs when the banner is tapped: the banner dismisses, then this runs with the item it showed, so it can present another banner. Swiping up and the timer never call it. Leave it nil for a banner that only informs."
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
            "Semantic accent for the glyph and tint: `.info`, `.success`, `.warning`, or `.destructive`. VoiceOver speaks the last three as “Success”, “Warning”, or “Error” before the title."
        ),
        .init(
            "duration", type: "Duration", default: ".seconds(4)",
            "How long the banner stays before dismissing itself."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The banner is one element: VoiceOver reads its severity (“Success”, “Warning”, or “Error”; nothing for info), the title, then the message. Tapping it, or swiping up, dismisses it. With an `onTap` action it is one button, and activating it dismisses the banner, then runs the action. Keep the title self-explanatory, because the banner can leave before it is reached."),
        .dynamicType("Title and message scale with text size, and the card grows in height to fit; long messages wrap."),
        .reduceMotion("The slide-in from the top becomes a cross-dissolve, and the spring softens to a gentle ease."),
        .contrast("Each style pairs its tint with a different SF Symbol, so status never relies on color alone."),
    ]
}

// MARK: - Examples

// example: Info
private struct UpdatesScreen: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Check for Updates") {
            banner = IMBanner.Item(
                title: "Update Available",
                message: "Version 2.4 adds offline maps.",
                style: .info
            )
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imBanner(item: $banner)
    }
}
// end example

// example: Success
private struct ProfileScreen: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Save Changes") {
            banner = IMBanner.Item(
                title: "Changes Saved",
                message: "Your profile is up to date.",
                style: .success
            )
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imBanner(item: $banner)
    }
}
// end example

// example: Warning
private struct StorageScreen: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Check Storage") {
            banner = IMBanner.Item(
                title: "Storage Almost Full",
                message: "Only 1.2 GB remains on this device.",
                style: .warning
            )
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imBanner(item: $banner)
    }
}
// end example

// example: Destructive
private struct UploadScreen: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Upload Photo") {
            banner = IMBanner.Item(
                title: "Upload Failed",
                message: "Check your connection and try again.",
                style: .destructive
            )
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imBanner(item: $banner)
    }
}
// end example

// example: Title only
private struct InboxScreen: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Mark as Read") {
            banner = IMBanner.Item(title: "Marked as read", style: .success)
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imBanner(item: $banner)
    }
}
// end example

// example: Longer duration
private struct TrialScreen: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Show Reminder") {
            banner = IMBanner.Item(
                title: "Trial Ends Soon",
                message: "Subscribe before Friday to keep your projects.",
                style: .warning,
                duration: .seconds(8)
            )
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imBanner(item: $banner)
    }
}
// end example

// example: Tap to act
private struct SuggestionScreen: View {
    @State private var banner: IMBanner.Item?
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            IMFieldLabel("Project name")
            IMTextField(text: $name, placeholder: "Untitled")
            Button("Suggest a Name") {
                banner = IMBanner.Item(
                    title: "Try \"Harbor Lights\"",
                    message: "Tap to use this name.",
                    style: .info,
                    duration: .seconds(8)
                )
            }
            .buttonStyle(.imPrimary)
            .padding(.top, IMTheme.Spacing.lg)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imBanner(item: $banner) { _ in
            name = "Harbor Lights"
        }
    }
}
// end example

// MARK: - Playground

/// Style, title, message, and duration, live. The launched screen and the
/// generated code are built from the same values.
private struct BannerPlayground: View {
    @State private var style = Style.info
    @State private var title = "Sync Complete"
    @State private var hasMessage = true
    @State private var seconds = 4

    var body: some View {
        Playground {
            OverlayDemoLauncher {
                PlaygroundScreen(
                    title: title,
                    message: hasMessage ? Self.message : nil,
                    style: style.value,
                    duration: .seconds(seconds)
                )
            }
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
            "struct StatusScreen: View {"
            "    @State private var banner: IMBanner.Item?"
            ""
            "    var body: some View {"
            "        Button(\"Show Banner\") {"
            "            banner = IMBanner.Item("
            "                title: \(title.swiftLiteral)\(trailingComma(hasMessage || style != .info || seconds != 4))"
            if hasMessage {
                "                message: \(Self.message.swiftLiteral)\(trailingComma(style != .info || seconds != 4))"
            }
            if style != .info {
                "                style: .\(style.accessor)\(trailingComma(seconds != 4))"
            }
            if seconds != 4 {
                "                duration: .seconds(\(seconds))"
            }
            "            )"
            "        }"
            "        .buttonStyle(.imPrimary)"
            "        .padding(IMTheme.Spacing.lg)"
            "        .frame(maxWidth: .infinity, maxHeight: .infinity)"
            "        .imBanner(item: $banner)"
            "    }"
            "}"
        }
    }

    private static let message = "All your changes are up to date."

    private func trailingComma(_ more: Bool) -> String { more ? "," : "" }

    /// The generated code's screen, live.
    private struct PlaygroundScreen: View {
        let title: String
        let message: String?
        let style: IMBanner.Style
        let duration: Duration

        @State private var banner: IMBanner.Item?

        var body: some View {
            Button("Show Banner") {
                banner = IMBanner.Item(title: title, message: message, style: style, duration: duration)
            }
            .buttonStyle(.imPrimary)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .imBanner(item: $banner)
        }
    }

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
