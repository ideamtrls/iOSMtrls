import SwiftUI
import iOSMtrls

struct CardStackPage: View {
    static let entry = ComponentEntry(
        id: "cardStack",
        category: .dataDisplay,
        title: "Card Stack",
        summary: "Swipeable deck with peeking cards",
        systemImage: "square.stack",
        keywords: ["IMCardStack", "IMCardStackSwipeDirection", "swipe", "deck", "tinder", "onSwipe", "currentIndex", "wraps", "visibleDepth", "accessibilityLeftAction", "accessibilityRightAction"],
        related: ["carousel", "card", "swipeableRow", "socialScene"]
    ) { CardStackPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            ReviewDeck()
        } examples: {
            ExampleGroup("Variants") {
                Example("Swipe readout") { ReadoutDeck() }
                Example("Two cards deep") { ShallowDeck() }
                Example("Bound to an index") { StepDeck() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "items", type: "[Item]",
            "The deck. With `onSwipe` the first item is the top card and you remove it from your own state to advance; with `currentIndex` the deck stays whole."
        ),
        .init(
            "id", type: "KeyPath<Item, ID>",
            "Identity of each item. Omit it when `Item` is `Identifiable`."
        ),
        .init(
            "currentIndex", type: "Binding<Int>",
            "The top card. A left swipe moves it to the next card, a right swipe brings the previous one back; your own writes animate the same way."
        ),
        .init(
            "visibleDepth", type: "Int", default: "3",
            "How many cards draw at once: the top card plus peeks behind it. Clamped to at least 1."
        ),
        .init(
            "wraps", type: "Bool", default: "false",
            "Steps from the last card to the first and back."
        ),
        .init(
            "accessibilityLeftAction", type: "String", default: "\"Swipe Left\"",
            "The VoiceOver name of a left swipe, such as “Pass”."
        ),
        .init(
            "accessibilityRightAction", type: "String", default: "\"Swipe Right\"",
            "The VoiceOver name of a right swipe, such as “Like”."
        ),
        .init(
            "onSwipe", type: "(Item, IMCardStackSwipeDirection) -> Void",
            "Called after a card flies off, in place of `currentIndex`. The direction is `.left` or `.right`; you decide what each means."
        ),
        .init(
            "content", type: "(Item) -> some View",
            "The card face. The stack adds no fill or shadow, so wrap it in `.imCard()` yourself and give the stack an outer `.frame(height:)`. Only a horizontal drag moves the card, so a vertical swipe that starts on the stack scrolls the page around it."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The top card offers its two swipes as actions in the actions rotor, so the deck works without the drag gesture. They read “Swipe Right” and “Swipe Left” unless you name them with `accessibilityRightAction` and `accessibilityLeftAction`. Bound to `currentIndex`, it offers “Next” and “Previous” instead, each only when there's a card to move to. Cards behind it are hidden from VoiceOver."),
        .dynamicType("Cards are pinned to the stack's frame and do not resize. Give the stack enough height for your largest text size."),
        .reduceMotion("Dragging still follows the finger. On release, the fling becomes a fade in place, a card stepping back fades in on top, and snap-back and promotion use a short fade."),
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

            if deck.isEmpty {
                Button("Reset Deck") { deck = recipes }
                    .buttonStyle(.imSecondary)
            } else {
                Text("Drag a card sideways and release to send it away.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .imRowPadding()
                    .imCard()
            }
        }
    }
}

// example: Swipe readout
private struct ReadoutDeck: View {
    @State private var deck = recipes
    @State private var lastSwipe = "Nothing yet"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCardStack(
                deck,
                accessibilityLeftAction: "Skip",
                accessibilityRightAction: "Save",
                onSwipe: { recipe, direction in
                    lastSwipe = "\(recipe.title): \(direction == .right ? "saved" : "skipped")"
                    deck.removeAll { $0.id == recipe.id }
                },
                content: { recipe in
                    RecipeCard(recipe: recipe)
                }
            )
            .frame(height: 280)

            Text(lastSwipe)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
                .imRowPadding()
                .imCard()

            Button("Reset") {
                deck = recipes
                lastSwipe = "Nothing yet"
            }
            .buttonStyle(.imSecondary)
            .disabled(deck.count == recipes.count)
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

// example: Bound to an index
private struct StepDeck: View {
    @State private var index = 1

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCardStack(recipes, currentIndex: $index) { recipe in
                RecipeCard(recipe: recipe)
            }
            .frame(height: 280)

            HStack(spacing: IMTheme.Spacing.md) {
                Button("Previous") { index -= 1 }
                    .buttonStyle(.imSecondary)
                    .disabled(index == 0)
                Text("\(index + 1) of \(recipes.count)")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(IMTheme.Text.secondary)
                    .frame(maxWidth: .infinity)
                Button("Next") { index += 1 }
                    .buttonStyle(.imSecondary)
                    .disabled(index == recipes.count - 1)
            }
            .imCard(padding: .imBlock)
        }
    }
}
// end example
