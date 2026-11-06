import SwiftUI
import iOSMtrls

struct BannerPage: View {
    static let entry = ComponentEntry(
        id: "banner",
        category: .feedback,
        title: "Banner",
        summary: "Top-anchored status message that auto-dismisses",
        systemImage: "rectangle.topthird.inset.filled",
        keywords: ["imBanner", "IMBanner", "IMBanner.Item", "notification", "alert", "status", "info", "success", "warning", "error", "transient"]
    ) { BannerPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            OverlayDemoLauncher("Open Banner Demo") { ProfileScreen() }
        } loaded: {
            OverlayDemoLauncher("Open Suggestion Demo") { SuggestionScreen() }
        }
    }

}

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
