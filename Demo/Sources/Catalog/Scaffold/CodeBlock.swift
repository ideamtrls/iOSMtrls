import SwiftUI
import UIKit
import iOSMtrls

/// Monospaced, selectable Swift source with a Copy button. Long lines scroll
/// horizontally instead of wrapping, and the block stays left-to-right under
/// the RTL inspection setting — code reads LTR in every locale.
struct CodeBlock: View {
    let code: String

    /// Bumped per copy: drives the haptic and the brief "Copied" label.
    @State private var copies = 0
    @State private var showsCopied = false
    @Environment(\.imTokens) private var tokens

    init(_ code: String) {
        self.code = code
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            HStack {
                Text("Swift")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.secondary)
                Spacer()
                Button {
                    UIPasteboard.general.string = code
                    copies += 1
                } label: {
                    Label(
                        showsCopied ? "Copied" : "Copy",
                        systemImage: showsCopied ? "checkmark" : "doc.on.doc"
                    )
                    .font(.footnote.weight(.medium))
                }
                .buttonStyle(.imGhost)
                // Optically align the glyph with the code's trailing edge
                // rather than the ghost button's padded frame.
                .padding(.trailing, -IMTheme.Spacing.md)
                .accessibilityHint("Copies the code to the clipboard")
            }

            ScrollView(.horizontal) {
                Text(code)
                    .font(tokens.typography.code)
                    .foregroundStyle(IMTheme.Text.primary)
                    .fixedSize(horizontal: true, vertical: true)
                    .textSelection(.enabled)
                    .padding(.bottom, IMTheme.Spacing.xs)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            // Scroll edge to edge of the enclosing card or flat region (every
            // host pads by `.lg`) while the code itself keeps that inset.
            .contentMargins(.horizontal, IMTheme.Spacing.lg, for: .scrollContent)
            .padding(.horizontal, -IMTheme.Spacing.lg)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.layoutDirection, .leftToRight)
        .sensoryFeedback(.success, trigger: copies)
        .task(id: copies) {
            guard copies > 0 else { return }
            showsCopied = true
            try? await Task.sleep(for: .seconds(1.5))
            if !Task.isCancelled { showsCopied = false }
        }
    }
}
