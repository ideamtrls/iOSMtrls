import SwiftUI

/// The six realistic scenes, listed last in the sidebar. Picking one
/// presents the scene full-screen (`CatalogRoot`); each scene's own Exit
/// tile brings you back.
enum ShowcasePages {
    @MainActor static let entries: [ComponentEntry] = [
        ComponentEntry(
            id: "socialScene",
            category: .showcase,
            title: "Social",
            summary: "A feed with a catch-up deck, alerts, and profiles",
            systemImage: "person.2.fill",
            keywords: ["feed", "card stack", "catch up", "swipeable row", "segmented control", "chip group", "tabs", "search", "compose", "avatar", "badge", "scene"]
        ) { SocialScene() },
        ComponentEntry(
            id: "musicScene",
            category: .showcase,
            title: "Music",
            summary: "Artists, albums and a player over the art",
            systemImage: "play.circle.fill",
            keywords: ["music", "player", "art backdrop", "frosted", "slider", "queue", "reorder", "scene"]
        ) { MusicScene() },
        ComponentEntry(
            id: "photosScene",
            category: .showcase,
            title: "Photos",
            summary: "Browse, favorite, and organize photos",
            systemImage: "photo.on.rectangle.angled",
            keywords: ["photos", "albums", "chips", "carousel", "backdrop blur", "reorder", "sheet", "scene"]
        ) { PhotosScene() },
        ComponentEntry(
            id: "calendarScene",
            category: .showcase,
            title: "Calendar",
            summary: "A month calendar with a day's events",
            systemImage: "calendar",
            keywords: ["events", "month", "panel", "toast", "empty state", "scene"]
        ) { CalendarScene() },
        ComponentEntry(
            id: "shopScene",
            category: .showcase,
            title: "Shop",
            summary: "A coffee shop with a bag, checkout, and orders",
            systemImage: "bag.fill",
            keywords: ["shop", "store", "coffee", "quick add", "bag", "checkout", "orders", "carousel", "chip group", "stepper", "swipeable row", "timeline", "scene"]
        ) { ShopScene() },
        ComponentEntry(
            id: "accountScene",
            category: .showcase,
            title: "Account",
            summary: "Onboarding, sign-in, and settings",
            systemImage: "person.crop.circle",
            keywords: ["onboarding", "sign in", "login", "2FA", "carousel", "text field", "secure field", "buttons", "help", "scene"]
        ) { AccountScene() },
    ]
}
