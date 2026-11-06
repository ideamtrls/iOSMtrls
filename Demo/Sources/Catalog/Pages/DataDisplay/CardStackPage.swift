import SwiftUI
import iOSMtrls

struct CardStackPage: View {
    static let entry = ComponentEntry(
        id: "cardStack",
        category: .dataDisplay,
        title: "Card Stack",
        summary: "Swipeable deck with peeking cards",
        systemImage: "square.stack",
        keywords: ["IMCardStack", "IMCardStackSwipeDirection", "swipe", "deck", "tinder", "onSwipe", "currentIndex", "wraps", "visibleDepth", "accessibilityLeftAction", "accessibilityRightAction"]
    ) { CardStackPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            ReviewDeck()
        } loaded: {
            StepDeck()
        }
    }

}

private struct Recipe: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let symbol: String
}

private let recipes = [
    Recipe(id: 1, title: "Miso Ramen", detail: "35 minutes", symbol: "fork.knife"),
    Recipe(id: 2, title: "Lemon Tart", detail: "1 hour", symbol: "birthday.cake"),
    Recipe(id: 3, title: "Green Curry", detail: "40 minutes", symbol: "leaf"),
    Recipe(id: 4, title: "Focaccia", detail: "3 hours", symbol: "oven"),
    Recipe(id: 5, title: "Gazpacho", detail: "15 minutes", symbol: "carrot"),
]

private struct RecipeCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Image(systemName: recipe.symbol)
                .font(.system(size: 48))
                .foregroundStyle(IMTheme.Text.secondary)
            Text(recipe.title)
                .font(.title3.weight(.semibold))
            Text(recipe.detail)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imCard()
    }
}

private struct ReviewDeck: View {
    @State private var deck = recipes

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCardStack(
                deck,
                accessibilityLeftAction: "Skip",
                accessibilityRightAction: "Save",
                onSwipe: { recipe, _ in
                    deck.removeAll { $0.id == recipe.id }
                },
                content: { recipe in
                    RecipeCard(recipe: recipe)
                }
            )
            .frame(height: 300)

            if deck.isEmpty {
                Button("Reset Deck") { deck = recipes }
                    .buttonStyle(.imSecondary)
            }
        }
    }
}

private struct StepDeck: View {
    @State private var index = 1

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCardStack(recipes, currentIndex: $index, visibleDepth: 4) { recipe in
                RecipeCard(recipe: recipe)
            }
            .frame(height: 280)

            HStack(spacing: IMTheme.Spacing.md) {
                Button("Previous") { index -= 1 }
                    .buttonStyle(.imSecondary)
                    .disabled(index == 0)
                IMPageIndicator(count: recipes.count, currentIndex: index)
                    .frame(maxWidth: .infinity)
                Button("Next") { index += 1 }
                    .buttonStyle(.imSecondary)
                    .disabled(index == recipes.count - 1)
            }
            .imCard(padding: .imBlock)
        }
    }
}
