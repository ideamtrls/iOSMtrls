import SwiftUI
import iOSMtrls

struct ProgressPage: View {
    static let entry = ComponentEntry(
        id: "progress",
        category: .feedback,
        title: "Progress",
        summary: "Spinner and linear bar progress styles",
        systemImage: "progress.indicator",
        keywords: ["imSpinner", "imBar", "IMSpinnerProgressViewStyle", "IMBarProgressViewStyle", "ProgressView", "progressViewStyle", "loading", "determinate", "indeterminate", "frosted", "frost", "IMSurfaceFill"]
    ) { ProgressPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewProgress()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedUploads()

                VStack(spacing: 0) {
                    ProgressView(value: 1.0) {
                        Text("Photos")
                    } currentValueLabel: {
                        Text("Done")
                    }
                    IMDivider(inset: IMTheme.Spacing.lg)
                    ProgressView(value: 0.35) {
                        Text("Videos")
                    } currentValueLabel: {
                        Text("35%")
                    }
                    IMDivider(inset: IMTheme.Spacing.lg)
                    ProgressView(value: 0.0) {
                        Text("Documents")
                    } currentValueLabel: {
                        Text("Waiting")
                    }
                    IMDivider(inset: IMTheme.Spacing.lg)
                    IMListRow(title: "Shared Albums", subtitle: "Refreshing") {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .accessibilityLabel("Refreshing shared albums")
                    }
                    IMDivider(inset: IMTheme.Spacing.lg)
                    ProgressView { Text("Checking for new files") }
                        .progressViewStyle(.imSpinner(compact: true))
                        .frame(maxWidth: .infinity)
                        .padding(.imBlock)
                }
                .progressViewStyle(.imBar)
                .imCard()
            }
        }
    }

}

private struct PreviewProgress: View {
    var body: some View {
        VStack(spacing: 0) {
            ProgressView { Text("Checking for new mail") }
                .progressViewStyle(.imSpinner(compact: true))
                .frame(maxWidth: .infinity)
                .padding(.imBlock)
            ProgressView(value: 0.6) {
                Text("Uploading")
            } currentValueLabel: {
                Text("60%")
            }
            .progressViewStyle(.imBar)
        }
    }
}

/// The upload bars over a photo: frosted card, the fill in the accent.
private struct FrostedUploads: View {
    var body: some View {
        FrostedOverArt {
            VStack(spacing: 0) {
                ProgressView(value: 0.35) {
                    Text("Videos")
                } currentValueLabel: {
                    Text("35%")
                }
                IMDivider(inset: IMTheme.Spacing.lg)
                ProgressView(value: 1.0) {
                    Text("Photos")
                } currentValueLabel: {
                    Text("Done")
                }
            }
            .progressViewStyle(.imBar)
            .imCard()
        }
    }
}
