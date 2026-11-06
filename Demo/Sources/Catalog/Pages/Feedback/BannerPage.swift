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
            ShowBanner()
        } loaded: {
            SuggestName()
        }
    }

}

private struct ShowBanner: View {
    @State private var overlay = CatalogOverlay()
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Show Banner") {
            overlay.show {
                banner = IMBanner.Item(
                    title: "Changes Saved",
                    message: "Your profile is up to date.",
                    style: .success
                )
            }
        }
        .buttonStyle(.imPrimary)
        .catalogOverlay(overlay, isActive: banner != nil) {
            Color.clear.imBanner(item: $banner)
        }
    }
}

/// A name field whose suggestion arrives as a banner; tapping it fills the
/// field.
private struct SuggestName: View {
    @State private var overlay = CatalogOverlay()
    @State private var banner: IMBanner.Item?
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel("Project name")
            IMTextField(text: $name, placeholder: "Untitled")
                .imCard()
            Button("Suggest a Name") {
                overlay.show {
                    banner = IMBanner.Item(
                        title: "Try \"Harbor Lights\"",
                        message: "Tap to use this name.",
                        style: .info,
                        duration: .seconds(8)
                    )
                }
            }
            .buttonStyle(.imPrimary)
            .padding(.top, IMTheme.Spacing.md)
        }
        .catalogOverlay(overlay, isActive: banner != nil) {
            Color.clear.imBanner(item: $banner) { _ in
                name = "Harbor Lights"
            }
        }
    }
}
