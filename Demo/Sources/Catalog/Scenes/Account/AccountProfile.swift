import SwiftUI
import iOSMtrls

/// The signed-in home: who is signed in — avatar, name, email, and the topics
/// they follow — with Edit Profile under the card, then this month's reading
/// and what was read last.
struct AccountProfile: View {
    let model: AccountModel

    var body: some View {
        AccountPage {
            IMPageHeader("Profile")
            AccountProfileCard(
                name: model.name,
                email: model.email,
                interests: model.orderedInterests
            )
            Button("Edit Profile") { model.showsEditProfile = true }
                .buttonStyle(.imSecondary)
            thisMonth
            recentlyRead
        }
    }

    private var thisMonth: some View {
        AccountRowGroup("This month") {
            LabeledContent("Saved", value: "128")
            LabeledContent("Read", value: "42")
            LabeledContent("Highlights", value: "17")
        }
        .labeledContentStyle(.imRow)
    }

    private var recentlyRead: some View {
        AccountRowGroup("Recently read") {
            ForEach(AccountArticle.recent, id: \.title) { article in
                IMListRow(title: article.title, subtitle: article.byline)
            }
        }
    }
}

/// An article in the reading list.
private struct AccountArticle: Hashable {
    let title: String
    let source: String
    let minutes: Int

    /// "The Quiet Web · 6 min"
    var byline: String { "\(source) · \(minutes) min" }

    /// The last four articles read, newest first.
    static let recent: [AccountArticle] = [
        AccountArticle(title: "A Field Guide to Reading Slowly", source: "The Quiet Web", minutes: 6),
        AccountArticle(title: "What the Deep Sea Sounds Like", source: "Field & Tide", minutes: 9),
        AccountArticle(title: "The Islands That Were Never There", source: "Paper Atlas", minutes: 12),
        AccountArticle(title: "Notes on Keeping a Commonplace Book", source: "Longhand", minutes: 5),
    ]
}

/// The profile as one card: the avatar beside the name and email, then the
/// interests as tags.
private struct AccountProfileCard: View {
    let name: String
    let email: String
    let interests: [AccountInterest]

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            identity
            interestTags
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: .imBlock)
    }

    /// VoiceOver skips the avatar: the name beside it reads the same thing.
    private var identity: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMAvatar(url: nil, name: name, size: .lg)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                Text(name)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
                Text(email)
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
    }

    /// The tags read as one element, "Interests" and their names, rather than
    /// each tag's symbol name and title.
    @ViewBuilder
    private var interestTags: some View {
        if interests.isEmpty {
            Text("No interests yet. Pick a few and Margin will suggest more to read.")
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            AccountTagFlow(spacing: IMTheme.Spacing.sm) {
                ForEach(interests, id: \.name) { interest in
                    IMTag(interest.name, systemImage: interest.systemImage)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Interests")
            .accessibilityValue(interests.map(\.name).formatted(.list(type: .and)))
        }
    }
}

/// Lays tags out left to right, starting a new line when the next tag
/// doesn't fit.
private struct AccountTagFlow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, in: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = arrange(subviews, in: bounds.width).frames
        for (subview, frame) in zip(subviews, frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    /// Each tag's frame at its ideal size, and the size of the whole flow.
    private func arrange(_ subviews: Subviews, in width: CGFloat) -> (frames: [CGRect], size: CGSize) {
        var frames: [CGRect] = []
        var origin = CGPoint.zero
        var lineHeight: CGFloat = 0
        var widest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if origin.x > 0, origin.x + size.width > width {
                origin = CGPoint(x: 0, y: origin.y + lineHeight + spacing)
                lineHeight = 0
            }
            frames.append(CGRect(origin: origin, size: size))
            widest = max(widest, origin.x + size.width)
            lineHeight = max(lineHeight, size.height)
            origin.x += size.width + spacing
        }
        return (frames, CGSize(width: widest, height: origin.y + lineHeight))
    }
}

// MARK: - Edit profile

/// Edits a copy of the profile in the setup form. Save commits it; closing
/// the sheet any other way leaves the profile as it was.
struct AccountEditProfileSheet: View {
    let model: AccountModel
    @State private var name: String
    @State private var interests: Set<String>

    init(model: AccountModel) {
        self.model = model
        _name = State(initialValue: model.name)
        _interests = State(initialValue: model.interests)
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text("Edit Profile")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, IMTheme.Spacing.sm)

            ScrollView {
                AccountSetupForm(
                    name: $name,
                    interests: $interests,
                    actionTitle: "Save",
                    onSave: { model.saveProfile(name: name, interests: interests) }
                )
                // Room for the cards' shadows inside the scroll view's clip.
                .padding(IMTheme.Spacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
    }
}
