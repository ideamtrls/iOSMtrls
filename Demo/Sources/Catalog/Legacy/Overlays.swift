import SwiftUI
import iOSMtrls

struct LegacyIMSheetPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imSheet",
        section: .overlays,
        title: "Sheet",
        subtitle: "Bottom sheet with drag dismiss",
        intro: "Modal sheet that slides up from the bottom — drag handle, downward-drag dismiss, tap-outside dismiss. Floats over the underlying content without blurring it, the way iOS's stock sheet does.",
        systemImage: "rectangle.bottomhalf.inset.filled"
    ) { LegacyIMSheetPage() }

    /// Payload for the `item:` example — the sheet is built from whichever
    /// subject is set, and clears it on dismiss.
    private struct SheetSubject: Identifiable {
        let id: String
        let systemImage: String
    }

    @State private var presentedFull = false
    @State private var presentedContent = false
    @State private var subject: SheetSubject?

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Heights") {
                VStack(spacing: IMTheme.Spacing.sm) {
                    Button("Full height") { presentedFull = true }
                        .buttonStyle(.imSecondary)
                    Button("Content height") { presentedContent = true }
                        .buttonStyle(.imSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
            legacyCatalogGroup(title: "Item") {
                VStack(spacing: IMTheme.Spacing.sm) {
                    Button("Sunrise") { subject = SheetSubject(id: "Sunrise", systemImage: "sunrise") }
                        .buttonStyle(.imSecondary)
                    Button("Sunset") { subject = SheetSubject(id: "Sunset", systemImage: "sunset") }
                        .buttonStyle(.imSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        // Default height (.full) fills the screen. A self-scrolling list shows
        // the grabber strip staying put above the scroll area as a pull-down
        // handle.
        .imSheet(isPresented: $presentedFull) {
            VStack(spacing: IMTheme.Spacing.md) {
                Text("Full-height sheet")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .padding(.top, IMTheme.Spacing.sm)

                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(1...30, id: \.self) { i in
                            IMListRow(title: "Row \(i)")
                            if i < 30 { IMDivider() }
                        }
                    }
                }
            }
            .frame(maxHeight: .infinity)
        }
        // Explicit .content sizes to its content and rides the bottom edge.
        .imSheet(isPresented: $presentedContent, height: .content) {
            VStack(spacing: IMTheme.Spacing.md) {
                Text("Content-height sheet")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text("Sizes to its content and rides the bottom edge.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                Button("Close") { presentedContent = false }
                    .buttonStyle(.imPrimary)
            }
            .padding(IMTheme.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
        // `item:` builds the sheet from the presented value and clears it on
        // dismiss — the `.sheet(item:)` shape.
        .imSheet(item: $subject, height: .content) { subject in
            VStack(spacing: IMTheme.Spacing.md) {
                Image(systemName: subject.systemImage)
                    .font(.largeTitle)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(subject.id)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Button("Close") { self.subject = nil }
                    .buttonStyle(.imPrimary)
            }
            .padding(IMTheme.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
    }
}

struct LegacyIMActionsOverlayPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imActionsOverlay",
        section: .overlays,
        title: "Actions Overlay",
        tileTitle: "Actions",
        subtitle: "Full-screen action grid layer",
        intro: "Full-screen layer that surfaces the actions available on a screen — blurred backdrop, optional dark scrim, tap-outside or drag-down to dismiss. Typically holds a grid of IMActionGridButtons.",
        systemImage: "square.grid.2x2.fill"
    ) { LegacyIMActionsOverlayPage() }

    @State private var presented = false
    @State private var fabOffset: CGSize = .zero

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                IMFloatingActionButton(
                    offset: $fabOffset,
                    alignment: .center,
                    accessibilityLabel: "Show Actions View"
                ) {
                    presented = true
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        .imActionsOverlay(isPresented: $presented) {
            VStack(spacing: IMTheme.Spacing.md) {
                Spacer()
                HStack(spacing: IMTheme.Spacing.md) {
                    IMActionGridButton(systemImage: "magnifyingglass", title: "Find") {}
                    IMActionGridButton(systemImage: "trash.fill", title: "Clean", role: .destructive) {}
                    IMActionGridButton(systemImage: "gearshape.fill", title: "Settings") {}
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.bottom, IMTheme.Spacing.xl)
            }
        }
    }
}

struct LegacyIMBannerPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imBanner",
        section: .overlays,
        title: "Banner",
        subtitle: "Top-anchored transient notice",
        intro: "Top-anchored transient surface mirroring .sheet(item:) ergonomics. Auto-dismisses after duration; swipe-up dismisses immediately. Four styles (.info / .success / .warning / .destructive).",
        systemImage: "bell.badge.fill"
    ) { LegacyIMBannerPage() }

    @State private var item: IMBanner.Item?

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Styles") {
                VStack(spacing: IMTheme.Spacing.sm) {
                    HStack(spacing: IMTheme.Spacing.sm) {
                        Button("Info") {
                            item = .init(title: "Heads up", message: "Just letting you know.", style: .info)
                        }.buttonStyle(.imSecondary)
                        Button("Success") {
                            item = .init(title: "Saved", style: .success)
                        }.buttonStyle(.imSecondary)
                    }
                    HStack(spacing: IMTheme.Spacing.sm) {
                        Button("Warning") {
                            item = .init(title: "Battery low", message: "Connect to a power source.", style: .warning)
                        }.buttonStyle(.imSecondary)
                        Button("Error") {
                            item = .init(title: "Upload failed", style: .destructive)
                        }.buttonStyle(.imSecondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        .imBanner(item: $item)
    }
}

struct LegacyIMToastPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imToast",
        section: .overlays,
        title: "Toast",
        subtitle: "Bottom pill for confirmations",
        intro: "Bottom-anchored transient pill for short confirmations (\"Saved\", \"Copied\"). Smaller and shorter-lived than IMBanner. Anchor defaults to .center; .trailing/.leading pin it to a bottom corner.",
        systemImage: "text.bubble.fill"
    ) { LegacyIMToastPage() }

    @State private var centerItem: IMToast.Item?
    @State private var trailingItem: IMToast.Item?

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Variants") {
                VStack(spacing: IMTheme.Spacing.sm) {
                    HStack(spacing: IMTheme.Spacing.sm) {
                        Button("Plain") {
                            centerItem = .init(text: "Saved")
                        }.buttonStyle(.imSecondary)
                        Button("With icon") {
                            centerItem = .init(text: "Copied", systemImage: "doc.on.doc")
                        }.buttonStyle(.imSecondary)
                    }
                    HStack(spacing: IMTheme.Spacing.sm) {
                        Button("Longer dwell") {
                            centerItem = .init(text: "Added to your queue", systemImage: "checkmark", duration: .seconds(4))
                        }.buttonStyle(.imSecondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            // Anchor .trailing slides the toast into the bottom-trailing
            // corner instead of the center.
            legacyCatalogGroup(title: "Anchor") {
                Button("Trailing anchor") {
                    trailingItem = .init(text: "Bottom-trailing", systemImage: "arrow.down.right")
                }
                .buttonStyle(.imSecondary)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        .imToast(item: $centerItem)
        .imToast(item: $trailingItem, anchor: .trailing)
    }
}

struct LegacyIMLoadingOverlayPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imLoadingOverlay",
        section: .overlays,
        title: "Loading Overlay",
        tileTitle: "Loading",
        subtitle: "Blocking spinner over blur",
        intro: "Full-screen blocking spinner for moments where the user shouldn't touch anything until async work completes. Backdrop blur + tap-blocker; caller controls dismissal.",
        systemImage: "hourglass"
    ) { LegacyIMLoadingOverlayPage() }

    @State private var presented = false

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                Button("Show 2-second overlay") {
                    presented = true
                    Task { @MainActor in
                        try? await Task.sleep(for: .seconds(2))
                        presented = false
                    }
                }
                .buttonStyle(.imSecondary)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        .imLoadingOverlay(isPresented: $presented, message: "Saving…")
    }
}

struct LegacyIMAlertPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imAlert",
        section: .overlays,
        title: "Alert",
        subtitle: "Modal are-you-sure prompt",
        intro: "Modal confirmation overlay — the \"are you sure?\" prompt. Driven by an Item? binding, like .imBanner. No tap-outside dismiss; only a button choice clears it. Confirm action's role drives styling (destructive → red).",
        systemImage: "exclamationmark.bubble.fill"
    ) { LegacyIMAlertPage() }

    @State private var alert: IMAlert.Item?
    @State private var lastResult: String = "—"

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Triggers") {
                VStack(spacing: IMTheme.Spacing.md) {
                    Button("Confirm action") {
                        alert = IMAlert.Item(
                            title: "Add to queue?",
                            message: "Episode 314 will start downloading immediately.",
                            confirm: .init(label: "Add") { lastResult = "added" },
                            cancel:  .init(label: "Cancel") { lastResult = "cancelled" }
                        )
                    }
                    .buttonStyle(.imPrimary)

                    Button("Destructive confirm") {
                        alert = IMAlert.Item(
                            title: "Delete this episode?",
                            message: "This permanently removes it from your queue and downloads.",
                            confirm: .init(label: "Delete", role: .destructive) { lastResult = "deleted" },
                            cancel:  .init(label: "Cancel") { lastResult = "cancelled" }
                        )
                    }
                    .buttonStyle(.imSecondary)

                    Button("One-button acknowledge") {
                        alert = IMAlert.Item(
                            title: "Connection lost",
                            message: "Reconnect to continue syncing your library.",
                            confirm: .init(label: "OK") { lastResult = "acknowledged" }
                        )
                    }
                    .buttonStyle(.imGhost)

                    HStack {
                        Text("Last result:")
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                        Text(lastResult)
                            .font(.caption.monospaced())
                            .foregroundStyle(IMTheme.Text.primary)
                        Spacer()
                    }
                    .padding(.top, IMTheme.Spacing.xs)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        .imAlert(item: $alert)
    }
}

enum LegacyOverlaysPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyIMSheetPage.entry,
        LegacyIMAlertPage.entry,
        LegacyIMBannerPage.entry,
        LegacyIMToastPage.entry,
        LegacyIMActionsOverlayPage.entry,
        LegacyIMLoadingOverlayPage.entry,
    ]
}
