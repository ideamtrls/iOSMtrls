import SwiftUI
import iOSMtrls

/// The first screen: Margin's name, three pages on what it does, and the two
/// ways in.
struct AccountIntro: View {
    let model: AccountModel
    @State private var currentPage = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            HStack {
                IMPageHeader("Margin")
                Spacer()
                SceneAppearanceButton()
            }
            .padding(.horizontal, IMTheme.Spacing.lg)

            VStack(spacing: IMTheme.Spacing.lg) {
                IMCarousel(AccountIntroPage.all, id: \.title, currentIndex: $currentPage) { page in
                    AccountIntroCard(page: page)
                }
                IMPageIndicator(count: AccountIntroPage.all.count, currentIndex: currentPage)
            }

            VStack(spacing: IMTheme.Spacing.md) {
                Button("Sign In") { model.begin(.signIn) }
                    .buttonStyle(.imPrimary)
                Button("Create Account") { model.begin(.createAccount) }
                    .buttonStyle(.imSecondary)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
        .padding(.top, IMTheme.Spacing.lg)
        .padding(.bottom, accountFabClearance)
    }
}

/// One intro page: a symbol, a title, and a sentence about the app.
private struct AccountIntroPage: Hashable {
    let systemImage: String
    let title: String
    let message: String

    static let all: [AccountIntroPage] = [
        AccountIntroPage(
            systemImage: "tray.and.arrow.down",
            title: "Save it for later",
            message: "Send articles and PDFs from anywhere. Read them later, even offline."
        ),
        AccountIntroPage(
            systemImage: "highlighter",
            title: "Keep what matters",
            message: "Highlight a passage, add a note, and find it again with one search."
        ),
        AccountIntroPage(
            systemImage: "bubble.left.and.bubble.right",
            title: "Read together",
            message: "Share a highlight with friends and talk it over, right in the margin."
        ),
    ]
}

/// An intro page as a card: the symbol centered in the room above, the
/// words below. At large text sizes the words take the whole card and the
/// decorative symbol steps aside.
private struct AccountIntroCard: View {
    let page: AccountIntroPage

    /// The symbol's point size, scaled with the reader's text size.
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = 96

    var body: some View {
        ViewThatFits(in: .vertical) {
            VStack(spacing: IMTheme.Spacing.sm) {
                symbol
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                words
            }
            words
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .multilineTextAlignment(.center)
        .padding(IMTheme.Spacing.xl)
        .imCard()
        .accessibilityElement(children: .combine)
    }

    private var symbol: some View {
        Image(systemName: page.systemImage)
            .font(.system(size: symbolSize, weight: .thin))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(IMTheme.Text.primary)
            .accessibilityHidden(true)
    }

    private var words: some View {
        VStack(spacing: IMTheme.Spacing.sm) {
            Text(page.title)
                .font(.title2.weight(.bold))
                .foregroundStyle(IMTheme.Text.primary)
            Text(page.message)
                .font(.body)
                .foregroundStyle(IMTheme.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
