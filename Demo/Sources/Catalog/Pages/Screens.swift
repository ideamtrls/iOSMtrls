import SwiftUI
import iOSMtrls

/// SocialScene is a full-screen composition that already manages its own
/// scrolling, FAB, and ActionsOverlay. It does not go through ComponentPage —
/// the scene IS the page.
struct SocialScenePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "socialScene",
        section: .screens,
        title: "Social",
        subtitle: "A feed of cards with action rows",
        intro: "Realistic feed screen composed from many primitives — IMAvatar, IMCardButton action rows, .imCard(), IMFloatingActionButton, IMActionsOverlay, IMActionGridButton, plus a tinted image substrate. Shows how the pieces fit together.",
        systemImage: "person.2.fill"
    ) { SocialScenePage() }

    var body: some View {
        SocialScene()
    }
}

struct AuthScenePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "authScene",
        section: .screens,
        title: "Auth",
        subtitle: "Sign-in, 2FA, and welcome flow",
        intro: "Three-phase sign-in flow — sign in, 2FA, welcome. Exercises IMTextField, IMSecureField, the .imPrimary/.imSecondary/.imGhost button trio, IMLoadingOverlay, IMBanner, IMToast.",
        systemImage: "lock.fill"
    ) { AuthScenePage() }

    var body: some View {
        AuthScene()
    }
}

struct GalleryScenePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "galleryScene",
        section: .screens,
        title: "Gallery",
        subtitle: "Browse, favorite, and organize photos",
        intro: "Photo-management scene — skeleton-loading month-grouped library, albums with a derived Favorites, and a tabless detail: IMCarousel over an IMBackdropBlur blurred-photo backdrop, IMTag keyword chips, IMIconButton favorite heart, select mode with IMToolbar batch actions, .imSheet album picker with IMReorderableRowList, .imAlert delete confirm.",
        systemImage: "photo.on.rectangle.angled"
    ) { GalleryScenePage() }

    var body: some View {
        GalleryScene()
    }
}

struct CalendarScenePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "calendarScene",
        section: .screens,
        title: "Calendar",
        subtitle: "A month calendar with a day's events",
        intro: "Calendar scene — a single displayed month (IMCalendar day cells with event dots and a today ring) with the selected day's text-only events inline beneath it. A months-picker IMPanel jumps to any month and layers over the FAB's IMActionsOverlay. A dual-mode .imSheet event editor (IMTextField, .imRow DatePicker) adds and edits events, with IMToast on every mutation and IMEmptyState for clear days.",
        systemImage: "calendar"
    ) { CalendarScenePage() }

    var body: some View {
        CalendarScene()
    }
}

struct NowPlayingScenePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "nowPlayingScene",
        section: .screens,
        title: "Now Playing",
        subtitle: "Player and library with a real queue",
        intro: "Two-view music scene — gradient Player and browsable Library, switched via the FAB. IMCarousel cover art, IMSlider scrubber, and IMIconButton transport drive playback with working shuffle/repeat. An IMListRow artist row drills into an albums IMPanel and then a songs IMPanel; a full-height IMSheet queue holds IMReorderableRowList bound to the real upcoming order; IMActionsOverlay grids drive FAB navigation and long-press queue actions.",
        systemImage: "play.circle.fill"
    ) { NowPlayingScenePage() }

    var body: some View {
        NowPlayingScene()
    }
}

enum ScreensPages {
    @MainActor static let entries: [ComponentEntry] = [
        SocialScenePage.entry,
        NowPlayingScenePage.entry,
        GalleryScenePage.entry,
        CalendarScenePage.entry,
        AuthScenePage.entry,
    ]
}
