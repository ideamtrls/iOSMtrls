import SwiftUI
import iOSMtrls

/// Profile setup, the step after a new account's code: the step progress over
/// the profile form, whose Finish signs the new account in.
struct AccountSetup: View {
    @Bindable var model: AccountModel

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
            IMPageHeader("Set Up Your Profile")
            AccountSetupProgress()
            AccountSetupForm(
                name: $model.name,
                interests: $model.interests,
                actionTitle: "Finish",
                onSave: { model.finishSetup() }
            )
        }
    }
}

/// Where setup stands, as a bar in a card: the profile is the last of the
/// three create-account steps (account details, code, profile), with the
/// first two done.
private struct AccountSetupProgress: View {
    var body: some View {
        ProgressView(value: 2, total: 3) {
            Text("Last step")
        } currentValueLabel: {
            Text("Step 3 of 3")
        }
        .progressViewStyle(.imBar)
        .imCard()
    }
}

// MARK: - Profile form

/// The profile form: the avatar's live initials beside the name field, the
/// interest chips, and one primary action, disabled while the name is blank.
/// Profile setup finishes with it; Edit Profile saves with it.
struct AccountSetupForm: View {
    @Binding var name: String
    @Binding var interests: Set<String>
    /// The primary button's title: "Finish" in setup, "Save" when editing.
    let actionTitle: String
    /// Runs after the name is trimmed.
    let onSave: () -> Void

    private var hasName: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
            identity
            interestPicker
            IMFormActions {
                Button(actionTitle, action: save)
                    .disabled(!hasName)
            }
        }
    }

    /// The avatar beside the name field; its initials follow the typing.
    /// VoiceOver skips the avatar: the field beside it already reads the name.
    private var identity: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMAvatar(url: nil, name: name, size: .lg)
                .accessibilityHidden(true)
            IMTextField(
                text: $name,
                placeholder: "Your name",
                autocapitalization: .words,
                returnKey: .done
            )
            .autocorrectionDisabled()
            .imCard()
        }
    }

    private var interestPicker: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMSectionHeader("Interests")
            IMChipGroup(AccountInterest.all, id: \.name, selection: $interests) { interest in
                Label(interest.name, systemImage: interest.systemImage)
            }
        }
    }

    private func save() {
        name = name.trimmingCharacters(in: .whitespaces)
        onSave()
    }
}

/// A topic a reader can follow. Lists that show chosen interests use this
/// order.
struct AccountInterest: Hashable {
    let name: String
    let systemImage: String

    static let all: [AccountInterest] = [
        AccountInterest(name: "Technology", systemImage: "cpu"),
        AccountInterest(name: "Science", systemImage: "atom"),
        AccountInterest(name: "History", systemImage: "building.columns"),
        AccountInterest(name: "Design", systemImage: "paintpalette"),
        AccountInterest(name: "Business", systemImage: "chart.line.uptrend.xyaxis"),
        AccountInterest(name: "Books", systemImage: "books.vertical"),
        AccountInterest(name: "Food", systemImage: "fork.knife"),
        AccountInterest(name: "Travel", systemImage: "airplane"),
    ]
}
