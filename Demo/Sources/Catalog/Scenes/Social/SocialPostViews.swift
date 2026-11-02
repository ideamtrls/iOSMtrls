import SwiftUI
import iOSMtrls

/// Bottom room every Social scroll view leaves so its last row clears the
/// FAB: the FAB's diameter plus an `xl` gap.
@MainActor let socialFabClearance: CGFloat = IMFloatingActionButton.diameter + IMTheme.Spacing.xl

// MARK: - Identity

/// Name, handle and timestamp, shared by the feed card, the post-menu
/// preview and the post detail. `.compact` is one line, stacking name over
/// "handle · timestamp" when that line won't fit; `.detail` always stacks.
/// Every line truncates rather than breaking mid-word.
struct PostIdentityHeader: View {
    enum Style { case compact, detail }

    let author: SocialUser
    let timestamp: String
    var style: Style = .compact

    var body: some View {
        switch style {
        case .compact:
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.xs) {
                    Text(author.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.primary)
                        .lineLimit(1)
                    Text(author.handle)
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .lineLimit(1)
                    Spacer(minLength: IMTheme.Spacing.sm)
                    Text(timestamp)
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .lineLimit(1)
                }
                stacked
            }
        case .detail:
            stacked
        }
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(author.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .lineLimit(1)
            Text("\(author.handle) · \(timestamp)")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .lineLimit(1)
        }
    }
}

/// An author's avatar that opens their profile.
struct SocialAvatarButton: View {
    let user: SocialUser
    var size: IMAvatar.Size = .md
    let model: SocialModel

    var body: some View {
        Button {
            model.openProfile(user.id)
        } label: {
            IMAvatar(url: user.avatarURL, name: user.name, size: size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(user.name) profile")
    }
}

// MARK: - Post body

/// A post's text and its optional photo, emitted as a flat pair so the
/// enclosing stack's spacing sets the gap. The photo fills the column at the
/// post's aspect ratio. Shared by the feed card, the post-menu preview and
/// the post detail.
@MainActor @ViewBuilder
func postBodyContent(_ post: SocialPost, textFont: Font = .subheadline) -> some View {
    Text(post.text)
        .font(textFont)
        .foregroundStyle(IMTheme.Text.primary)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)

    if let imageURL = post.imageURL {
        IMRemoteImage(
            url: imageURL,
            cornerRadius: IMTheme.Radius.md,
            accessibilityLabel: post.imageDescription
        )
        .aspectRatio(post.imageAspectRatio, contentMode: .fit)
    }
}

// MARK: - Post row

/// A post as a list row: the author's avatar and name over two lines of the
/// text, or, without the author, the text over "2h · Chess".
struct SocialPostRow: View {
    let post: SocialPost
    var showsAuthor = true
    let model: SocialModel
    let action: () -> Void

    private var author: SocialUser { model.user(post.authorID) }

    var body: some View {
        Button(action: action) {
            if showsAuthor {
                IMListRow(showsChevron: true, leading: {
                    IMAvatar(url: author.avatarURL, name: author.name, size: .sm)
                        .accessibilityHidden(true)
                }, content: {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.xs) {
                            Text(author.name)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(IMTheme.Text.primary)
                            Text(author.handle)
                                .font(.caption2)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                        .lineLimit(1)
                        postText
                    }
                })
            } else {
                IMListRow(showsChevron: true, content: {
                    VStack(alignment: .leading, spacing: 2) {
                        postText
                        Text([post.timestamp, post.topic?.title].compactMap(\.self).joined(separator: " · "))
                            .font(.caption2)
                            .foregroundStyle(IMTheme.Text.secondary)
                            .lineLimit(1)
                    }
                })
            }
        }
        .buttonStyle(.plain)
    }

    private var postText: some View {
        Text(post.text)
            .font(.footnote)
            .foregroundStyle(IMTheme.Text.primary)
            .lineLimit(2)
            .multilineTextAlignment(.leading)
    }
}

// MARK: - Backdrop

/// The scene's image substrate behind the feed, the alerts and the post
/// detail: cool pastel in light mode, deep cool-purple in dark mode.
struct SocialBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if colorScheme == .dark { darkImage } else { lightImage }
    }

    private var lightImage: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.84, green: 0.94, blue: 0.89),
                    Color(red: 0.88, green: 0.85, blue: 0.96)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.56, green: 0.74, blue: 0.92).opacity(0.55))
                .frame(width: 320, height: 320)
                .offset(x: -140, y: -260)
            Circle()
                .fill(Color(red: 0.71, green: 0.62, blue: 0.92).opacity(0.55))
                .frame(width: 240, height: 240)
                .offset(x: 160, y: 80)
            Circle()
                .fill(Color(red: 0.56, green: 0.87, blue: 0.76).opacity(0.55))
                .frame(width: 200, height: 200)
                .offset(x: 40, y: 320)
        }
    }

    private var darkImage: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.03, blue: 0.10),
                    Color(red: 0.10, green: 0.04, blue: 0.16)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.18, green: 0.55, blue: 0.95).opacity(0.30))
                .frame(width: 320, height: 320)
                .offset(x: -140, y: -260)
            Circle()
                .fill(Color(red: 0.70, green: 0.25, blue: 0.90).opacity(0.30))
                .frame(width: 240, height: 240)
                .offset(x: 160, y: 80)
            Circle()
                .fill(Color(red: 0.95, green: 0.30, blue: 0.55).opacity(0.25))
                .frame(width: 200, height: 200)
                .offset(x: 40, y: 320)
        }
    }
}
