import SwiftUI

/// The five realistic scenes, listed last in the sidebar. Picking one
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
            summary: "A player, a library, and a real queue",
            systemImage: "play.circle.fill",
            keywords: ["music", "player", "card stack", "slider", "segmented control", "queue", "reorder", "scene"]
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
            id: "accountScene",
            category: .showcase,
            title: "Account",
            summary: "Onboarding, sign-in, and settings",
            systemImage: "person.crop.circle",
            keywords: ["onboarding", "sign in", "login", "2FA", "carousel", "text field", "secure field", "buttons", "help", "scene"]
        ) { AccountScene() },
    ]
}
