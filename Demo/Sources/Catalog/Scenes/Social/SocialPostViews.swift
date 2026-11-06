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

// MARK: - Surfaces

/// Social's page surfaces — cards and tabs — are solid in light mode and
/// glass in dark mode, over the slate backdrop. Sheets follow (frosted in
/// dark), and what a sheet holds stays solid.
func socialFill(_ colorScheme: ColorScheme) -> IMSurfaceFill {
    colorScheme == .dark ? .frosted : .solid
}

extension View {
    /// `.imCard(padding:)` in the scene's fill for the current appearance.
    func socialCard(padding: EdgeInsets? = nil) -> some View {
        modifier(SocialCard(padding: padding))
    }
}

private struct SocialCard: ViewModifier {
    let padding: EdgeInsets?
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.imCard(padding: padding, fill: socialFill(colorScheme))
    }
}

// MARK: - Backdrop

/// The one background behind the whole scene, so it always looks branded: a
/// light social-network blue running into a deeper one in light mode, and a
/// slate ink running into a lighter slate in dark mode, quiet under the glass
/// cards. Text on it uses `Text.primary`.
struct SocialBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.110, green: 0.141, blue: 0.200), Color(red: 0.165, green: 0.204, blue: 0.275)]
                : [Color(red: 0.66, green: 0.84, blue: 1.00), Color(red: 0.42, green: 0.66, blue: 0.98)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
