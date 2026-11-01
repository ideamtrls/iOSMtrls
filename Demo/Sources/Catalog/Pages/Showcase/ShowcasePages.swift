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
            summary: "A feed of cards with action rows",
            systemImage: "person.2.fill",
            keywords: ["feed", "avatar", "card button", "floating action button", "scene"]
        ) { SocialScene() },
        ComponentEntry(
            id: "nowPlayingScene",
            category: .showcase,
            title: "Now Playing",
            summary: "Player and library with a real queue",
            systemImage: "play.circle.fill",
            keywords: ["music", "player", "slider", "carousel", "queue", "scene"]
        ) { NowPlayingScene() },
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
