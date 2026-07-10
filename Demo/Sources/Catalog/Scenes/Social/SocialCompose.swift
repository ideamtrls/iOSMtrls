import SwiftUI
import iOSMtrls

/// Content for the compose sheet: editor with live character counter and a
/// primary action that prepends a new post to the feed — or, in reply mode
/// (`model.replyTargetID != nil`), appends a reply to the targeted post.
struct SocialComposeSheet: View {
    let model: SocialModel
    @State private var text: String = ""

    private let limit = 280

    private var isReply: Bool { model.replyTargetID != nil }

    private var trimmed: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text(isReply ? "Reply" : "New Post")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .padding(.top, IMTheme.Spacing.sm)

            HStack(alignment: .top, spacing: IMTheme.Spacing.sm) {
                IMAvatar(
                    url: model.selfUser.avatarURL,
                    initials: model.selfUser.initials,
                    size: .sm
                )
                // Tall cap so the editor grows to fill the full-height sheet
                // rather than topping out mid-screen; autofocus raises the
                // keyboard as the sheet appears.
                IMTextEditor(
                    text: $text,
                    placeholder: isReply ? "Post your reply…" : "What's happening?",
                    minHeight: 120,
                    maxHeight: 1_000,
                    autofocus: true
                )
            }
            .frame(maxHeight: .infinity, alignment: .top)

            HStack {
                Spacer()
                Text("\(text.count)/\(limit)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(text.count > limit ? IMTheme.Semantic.destructive : IMTheme.Text.secondary)
            }

            Button(isReply ? "Reply" : "Post") {
                let draft = trimmed
                text = ""
                if isReply {
                    model.addReply(text: draft)
                } else {
                    model.addPost(text: draft)
                }
            }
            .buttonStyle(.imPrimary)
            .disabled(trimmed.isEmpty || text.count > limit)
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity)
    }
}
