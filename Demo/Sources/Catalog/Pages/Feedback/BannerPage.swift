import SwiftUI
import iOSMtrls

struct BannerPage: View {
    static let entry = ComponentEntry(
        id: "banner",
        category: .feedback,
        title: "Banner",
        summary: "Top-anchored status message that auto-dismisses",
        systemImage: "rectangle.topthird.inset.filled",
        keywords: ["imBanner", "IMBanner", "IMBanner.Item", "notification", "alert", "status", "info", "success", "warning", "error", "transient", "frosted", "frost", "IMSurfaceFill"]
    ) { BannerPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            ShowBanner()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedSuggestion()

                SuggestName()
            }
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

/// A name suggestion as an info banner: tapping it uses the name.
private func suggestion(duration: Duration) -> IMBanner.Item {
    IMBanner.Item(
        title: "Try “Harbor Lights”",
        message: "Tap to use this name.",
        style: .info,
        duration: duration
    )
}

/// A name field over a photo, its suggestion already up as a banner on the
/// photo: the banner and the field's card draw their frost over the art, and
/// tapping the banner fills the field.
private struct FrostedSuggestion: View {
    @State private var name = ""
    @State private var banner: IMBanner.Item? = suggestion(duration: .seconds(3600))

    var body: some View {
        FrostedOverArt {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                // The label stands on the photo itself, so it takes the art's text.
                Text("Project name")
                    .font(.subheadline.weight(.semibold))
                    .imArtText()
                    .padding(.horizontal, IMTheme.Spacing.lg)
                IMTextField(text: $name, placeholder: "Untitled")
                    .imCard()
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(height: 330)
        // The banner comes down on the stage, frosted like the rest of it and
        // kept inside the photo's corners.
        .imBanner(item: $banner) { _ in
            name = "Harbor Lights"
        }
        .imTokens { $0.surfaceFill = .frosted }
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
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
                overlay.show { banner = suggestion(duration: .seconds(8)) }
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
