import SwiftUI
import iOSMtrls

struct CardStackPage: View {
    static let entry = ComponentEntry(
        id: "cardStack",
        category: .dataDisplay,
        title: "Card Stack",
        summary: "Swipeable deck with peeking cards",
        systemImage: "square.stack",
        keywords: ["IMCardStack", "IMCardStackSwipeDirection", "swipe", "deck", "tinder", "onSwipe", "visibleDepth"],
        related: ["carousel", "card", "swipeableRow", "galleryScene"]
    ) { CardStackPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            ReviewDeck()
        } examples: {
            ExampleGroup("Variants") {
                Example("Swipe readout") { ReadoutDeck() }
                Example("Two cards deep") { ShallowDeck() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "items", type: "[Item]",
            "The deck, top card first. Remove an item from your own state in `onSwipe` to advance."
        ),
        .init(
            "id", type: "KeyPath<Item, ID>",
            "Identity of each item. Omit it when `Item` is `Identifiable`."
        ),
        .init(
            "visibleDepth", type: "Int", default: "3",
            "How many cards draw at once: the top card plus peeks behind it. Clamped to at least 1."
        ),
        .init(
            "onSwipe", type: "(Item, IMCardStackSwipeDirection) -> Void",
            "Called after a card flies off. The direction is `.left` or `.right`; you decide what each means."
        ),
        .init(
            "content", type: "(Item) -> some View",
            "The card face. The stack adds no fill or shadow, so wrap it in `.imCard()` yourself and give the stack an outer `.frame(height:)`."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The top card offers “Swipe Left” and “Swipe Right” actions in the actions rotor, so the deck works without the drag gesture. Cards behind it are not reachable."),
        .dynamicType("Cards are pinned to the stack's frame and do not resize. Give the stack enough height for your largest text size."),
        .reduceMotion("Dragging still follows the finger. On release, the fling becomes a fade in place, and snap-back and promotion use a short fade."),
    ]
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
            IMCardStack(deck, onSwipe: { recipe, _ in
                deck.removeAll { $0.id == recipe.id }
            }, content: { recipe in
                RecipeCard(recipe: recipe)
            })
            .frame(height: 300)

            Group {
                if deck.isEmpty {
                    Button("Reset Deck") { deck = recipes }
                        .buttonStyle(.imSecondary)
                } else {
                    Text("Drag a card sideways and release to send it away.")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .imCard(padding: .imBlock)
        }
    }
}

// example: Swipe readout
private struct ReadoutDeck: View {
    @State private var deck = recipes
    @State private var lastSwipe = "Nothing yet"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCardStack(deck, onSwipe: { recipe, direction in
                lastSwipe = "\(recipe.title): \(direction == .right ? "saved" : "skipped")"
                deck.removeAll { $0.id == recipe.id }
            }, content: { recipe in
                RecipeCard(recipe: recipe)
            })
            .frame(height: 280)

            VStack(spacing: IMTheme.Spacing.md) {
                Text(lastSwipe)
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)

                Button("Reset") {
                    deck = recipes
                    lastSwipe = "Nothing yet"
                }
                .buttonStyle(.imSecondary)
                .disabled(deck.count == recipes.count)
            }
            .frame(maxWidth: .infinity)
            .imCard(padding: .imBlock)
        }
    }
}
// end example

// example: Two cards deep
private struct ShallowDeck: View {
    @State private var deck = recipes

    var body: some View {
        IMCardStack(deck, visibleDepth: 2, onSwipe: { recipe, _ in
            deck.removeAll { $0.id == recipe.id }
        }, content: { recipe in
            RecipeCard(recipe: recipe)
        })
        .frame(height: 260)
    }
}
// end example
