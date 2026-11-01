import SwiftUI
import iOSMtrls

/// Margin's help sheet: common account questions, each a card that opens to
/// its answer.
struct AccountHelpSheet: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text("Help")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, IMTheme.Spacing.sm)

            ScrollView {
                VStack(spacing: IMTheme.Spacing.md) {
                    ForEach(AccountQuestion.all, id: \.question) { entry in
                        DisclosureGroup(entry.question) {
                            Text(entry.answer)
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .disclosureGroupStyle(.imCard)
                    }
                }
                // Room for the cards' shadows inside the scroll view's clip.
                .padding(IMTheme.Spacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

/// One question and its answer.
private struct AccountQuestion: Hashable {
    let question: String
    let answer: String

    static let all: [AccountQuestion] = [
        AccountQuestion(
            question: "Where's my sign-in code?",
            answer: "We text a six-digit code to the phone on your account each time you sign in. If it hasn't arrived after 30 seconds, tap Resend Code."
        ),
        AccountQuestion(
            question: "How do I reset my password?",
            answer: "Tap Forgot password? on the sign-in screen and we'll email you a reset link. The link works for an hour, on any device."
        ),
        AccountQuestion(
            question: "Can I change my email?",
            answer: "Your email is listed under Account in Settings. To change it, write to us from that address and we'll switch it within a day."
        ),
        AccountQuestion(
            question: "How do I delete my account?",
            answer: "Write to us from the email on your account and we'll delete it, with everything you've saved, within 30 days. Deleted highlights and notes can't be recovered."
        ),
    ]
}
