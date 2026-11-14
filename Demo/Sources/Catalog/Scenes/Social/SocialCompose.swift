import SwiftUI
import iOSMtrls

/// The compose sheet's content, under its "New Post" / "Reply" title: who
/// you're replying to, the editor beside your avatar, a character counter and
/// the send button. The draft lives here, so it goes with the sheet.
struct SocialComposeSheet: View {
    let model: SocialModel
    @State private var text = ""

    private let limit = 280

    private var isReply: Bool { model.composeMode != .post }

    private var isSendable: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && text.count <= limit
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            if let replyTarget = model.replyTarget {
                Text("Replying to \(model.user(replyTarget.authorID).handle)")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(alignment: .top, spacing: IMTheme.Spacing.sm) {
                IMAvatar(url: model.selfUser.avatarURL, name: model.selfUser.name, size: .sm)
                    .accessibilityHidden(true)
                // A tall cap lets the editor grow down the full-height sheet;
                // autofocus raises the keyboard as the sheet appears.
                IMTextEditor(
                    text: $text,
                    placeholder: isReply ? "Write a reply" : "Write a post",
                    minHeight: 120,
                    maxHeight: 1_000,
                    autofocus: true
                )
            }

            Text("\(text.count)/\(limit)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(text.count > limit ? AnyShapeStyle(IMTheme.Semantic.destructive) : AnyShapeStyle(IMTheme.Text.secondary))
                .frame(maxWidth: .infinity, alignment: .trailing)

            Button(isReply ? "Reply" : "Post") {
                model.send(text)
            }
            .buttonStyle(.imPrimary)
            .disabled(!isSendable)
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}
