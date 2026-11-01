import SwiftUI

/// Flat row widget toggle: `configuration.label` on the leading side, a stock
/// iOS `Toggle` indicator on the trailing side. A flat row widget — the
/// caller's card/section provides the surface.
///
/// Single-line `Toggle("Title", isOn:)` calls render with a headline-weight
/// label. Callers can opt into a multi-line label by passing a custom
/// `VStack` inside the `Toggle { ... }` closure.
public struct IMRowToggleStyle: ToggleStyle {
    /// Creates the row toggle style.
    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        // The switch is a small fixed-size control: it stays trailing at
        // every text size, as the system's own toggle rows do.
        IMPickerRowStack(controlAtAccessibilitySizes: .trailing) {
            // Drawn here, spoken by the switch below: hidden from VoiceOver
            // so the row reads its label once.
            configuration.label
                .accessibilityHidden(true)
        } control: {
            // Name the switch for VoiceOver by handing it the real label, then
            // hide it — the leading label carries the on-screen text.
            Toggle(isOn: configuration.$isOn) { configuration.label }
                .labelsHidden()
        }
        .imPickerRow()
    }
}

extension ToggleStyle where Self == IMRowToggleStyle {
    /// Row-style toggle: leading headline label, trailing stock toggle.
    /// A widget — compose it inside `.imCard()` / `IMSection` / a sheet;
    /// the container supplies the surface.
    public static var imRow: IMRowToggleStyle { .init() }
}

// MARK: - Previews

struct TogglePreviewContent: View {
    @Binding var notifications: Bool
    @Binding var autoplay: Bool

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                Toggle("Notifications", isOn: $notifications)
                    .toggleStyle(.imRow)
                Toggle("Autoplay", isOn: $autoplay)
                    .toggleStyle(.imRow)
                // Multi-line label via a custom Toggle label closure.
                Toggle(isOn: $notifications) {
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                        Text("Background refresh")
                            .font(.headline)
                        Text("Update content when on Wi-Fi")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
                .toggleStyle(.imRow)
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("Toggle") {
    @Previewable @State var notifications = true
    @Previewable @State var autoplay = false
    TogglePreviewContent(notifications: $notifications, autoplay: $autoplay)
}

#Preview("Toggle · Dark") {
    @Previewable @State var notifications = true
    @Previewable @State var autoplay = false
    TogglePreviewContent(notifications: $notifications, autoplay: $autoplay)
        .preferredColorScheme(.dark)
}
