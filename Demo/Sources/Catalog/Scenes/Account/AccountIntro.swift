import SwiftUI
import iOSMtrls

/// The first screen: Scrollies' logo and the two ways in.
struct AccountIntro: View {
    let model: AccountModel

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            HStack {
                Spacer()
                SceneAppearanceButton()
            }
            .padding(.horizontal, IMTheme.Spacing.lg)

            AccountLogo()
                .frame(maxHeight: .infinity)

            VStack(spacing: IMTheme.Spacing.md) {
                Button("Sign In") { model.begin(.signIn) }
                    .buttonStyle(.imPrimary)
                Button("Create Account") { model.begin(.createAccount) }
                    .buttonStyle(.imSecondary)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
        .padding(.top, IMTheme.Spacing.lg)
        .imFloatingActionsClearance()
    }
}

/// The logo of Scrollies, a made-up read-later company: a serif S on a tile,
/// with a notebook's red margin rule down its left side, over the name.
private struct AccountLogo: View {
    /// The tile's side, scaled with the reader's text size.
    @ScaledMetric(relativeTo: .largeTitle) private var side: CGFloat = 96

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            RoundedRectangle(cornerRadius: side * 0.22, style: .continuous)
                .fill(IMTheme.Text.primary)
                .frame(width: side, height: side)
                .overlay {
                    Text(verbatim: "S")
                        .font(.system(size: side * 0.56, weight: .semibold, design: .serif))
                        .foregroundStyle(IMTheme.Surface.primary)
                        .offset(x: side * 0.06)
                }
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(IMTheme.Semantic.destructive)
                        .frame(width: max(2, side * 0.025))
                        .padding(.leading, side * 0.17)
                }
                .clipShape(RoundedRectangle(cornerRadius: side * 0.22, style: .continuous))
            Text(verbatim: "Scrollies")
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                .foregroundStyle(IMTheme.Text.primary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Scrollies")
        .accessibilityAddTraits(.isHeader)
    }
}
