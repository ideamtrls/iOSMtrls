import SwiftUI
import iOSMtrls
import AVFoundation

/// Two-view music scene — Player + Library — over a library built at launch by
/// scanning the bundled `Audio/` directory's ID3 tags (titles, artist, albums,
/// track order, durations, and embedded artwork extracted to the caches
/// directory). The **Player** is the gradient screen: a full-bleed IMCarousel
/// of cover art drives `trackIndex`, with the flat transport band connected
/// directly beneath it — an IMSlider scrubs, an IMIconButton transport row
/// wraps a prominent IMToolbarButton play/pause — and the
/// IMFloatingActionButton floats over the exposed gradient below. The
/// per-album gradient adapts to light/dark. The
/// **Library** (MusicLibraryView) is the sibling view the FAB grid swaps in; its
/// single artist row drills — as native navigation pushes onto the scene's own
/// `NavigationStack` — into the artist's albums panel and then an album's songs
/// panel, and playing a track returns here. Drill state is one `path` of
/// `MusicRoute`s (`.artist`, `.album(id)`); each panel destination is dressed
/// with `.imPanelChrome`, so the back chip, edge-swipe, and Reduce Motion are
/// native. A real playback engine backs it all: `playOrder` is the live queue,
/// shuffle reshuffles everything after the current track (and restores catalog
/// order when toggled off), repeat/next/prev walk the queue, and each track
/// plays its bundled MP3 through an `AVAudioPlayer` — the 0.5s tick syncs
/// `currentTime` from the player and auto-advances at track end once the player
/// reports finished. While the catalog is still scanning the player layout is
/// rendered from a placeholder track and shimmered; a catalog with no MP3s shows
/// an IMEmptyState. The FAB opens an IMActionsOverlay grid (Library then the
/// Artist/Album jump-ins on the top row; Player, Queue, Exit below); a
/// full-height IMSheet hosts the Up Next queue as an IMReorderableRowList bound
/// to the real upcoming order (empty → IMEmptyState). A long-press anywhere in
/// the library raises a [Play, Add to Queue] overlay.
///
/// **FAB placement:** the scene's `.imFloatingActions` hub wraps the whole
/// stack, toast, sheet, and queue menu, so the FAB floats above every pushed
/// panel — its view tiles ARE the navigation — and fades out of the way while
/// any overlay (the toast, the queue sheet, its menu, or the long-press queue
/// menu) is up.

public struct NowPlayingScene: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var catalog: MusicCatalog?
    @State private var currentView: MusicView = .player
    @State private var playOrder: [MusicTrack] = []
    @State private var trackIndex: Int = 0
    @State private var currentTime: Double = 0
    @State private var isPlaying: Bool = false
    @State private var isShuffling: Bool = false
    @State private var repeatMode: RepeatMode = .off
    @State private var showQueue: Bool = false
    @State private var showMenu: Bool = false
    @State private var path: [MusicRoute] = []
    @State private var queueMenuTarget: MusicQueueTarget?
    @State private var toast: IMToast.Item?
    @State private var playbackTimer: Task<Void, Never>?
    @State private var fabOffset: CGSize = .zero
    @State private var audioPlayer: AVAudioPlayer?
    @State private var didConfigureAudioSession: Bool = false

    public init() {}

    // MARK: - Layout constants

    /// Tight title↔artist spacing in the player's track meta — deliberately
    /// below `Spacing.xs` (4) so the two lines read as one stacked label.
    private static let trackMetaSpacing: CGFloat = 2

    /// Synthetic track shaping the loading skeleton — the real player layout is
    /// rendered from this, then redacted + shimmered, so the loading state
    /// reuses the finished layout instead of a hand-maintained twin.
    private static let placeholderTrack = MusicTrack(
        id: "placeholder",
        title: "Track Title",
        artist: "Artist Name",
        albumID: "",
        trackNumber: 0,
        durationSeconds: 225,
        audioURL: URL(fileURLWithPath: "/dev/null"),
        coverURL: nil
    )

    public var body: some View {
        NavigationStack(path: $path) {
            content
                // Keep the player/library root full-bleed: the nested stack's
                // root would otherwise show an empty native bar (each pushed
                // panel hides its own via `.imPanelChrome`).
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: MusicRoute.self) { route in
                    destination(for: route)
                }
        }
        .imToast($toast)
        .imSheet(isPresented: $showQueue) { queueSheet }
        .imActionsOverlay(isPresented: queueMenuPresented) { queueTargetMenu }
        // The floating hub guarantees the FAB rule: the button floats above
        // every pushed panel — its view tiles ARE the navigation — and every
        // overlay attached before this line (toast, queue sheet, queue menu)
        // reports up by preference and fades the button out of its way, as
        // does the hub's own menu.
        .imFloatingActions(
            isPresented: $showMenu,
            disabled: catalog == nil,
            offset: $fabOffset,
            accessibilityLabel: "Music menu"
        ) {
            fabMenu
        }
        // A user drag on the scrubber and the sync loop both write `currentTime`;
        // only a jump larger than the tick's own cadence is treated as a seek.
        .onChange(of: currentTime) { _, newValue in
            if let audioPlayer, abs(newValue - audioPlayer.currentTime) > 1.0 {
                audioPlayer.currentTime = newValue
            }
        }
        // Hoisted off the carousel to the always-present scene root: a track change
        // (swipe, auto-advance, next/prev, or a library-initiated play) rewinds the
        // scrubber and reloads the new track's audio — continuing playback if it
        // was already playing — regardless of which view is on screen.
        .onChange(of: trackIndex) { _, _ in
            currentTime = 0
            loadAudio(autoplay: isPlaying)
        }
        .task {
            guard catalog == nil else { return }        // idempotent: load once
            let loaded = await MusicCatalog.load()
            catalog = loaded
            if !loaded.tracks.isEmpty {
                playOrder = loaded.tracks
                loadAudio(autoplay: false)
            }
        }
        .onDisappear {
            playbackTimer?.cancel()
            playbackTimer = nil
            audioPlayer?.stop()
            audioPlayer = nil
            try? AVAudioSession.sharedInstance().setActive(false)
        }
    }

    // MARK: - Top-level content

    /// Loading (catalog scanning) → empty (no MP3s) → player/library. The gradient
    /// backs everything but the library, which is a "normal" page surface.
    @ViewBuilder
    private var content: some View {
        if let catalog {
            if catalog.tracks.isEmpty {
                ZStack {
                    currentPalette.gradient(for: colorScheme).ignoresSafeArea()
                    emptyLayout
                }
            } else if currentView == .player {
                ZStack {
                    currentPalette.gradient(for: colorScheme).ignoresSafeArea()
                    playerLayout
                }
            } else {
                MusicLibraryView(
                    catalog: catalog,
                    onOpenArtist: { path.append(.artist) },
                    onLongPress: { queueMenuTarget = $0 }
                )
            }
        } else {
            ZStack {
                MusicPalette.neutral.gradient(for: colorScheme).ignoresSafeArea()
                loadingLayout
            }
        }
    }

    /// The pushed-panel content for a route — the artist's album list or an
    /// album's track list, each dressed with `.imPanelChrome`. Rendered only
    /// once the catalog has loaded (routes are never appended before then).
    /// Reading `@Environment(\.dismiss)` here would pop the *panel*; the scene's
    /// own dismiss (captured at the root) is what the Exit tile uses instead.
    @ViewBuilder
    private func destination(for route: MusicRoute) -> some View {
        if let catalog {
            switch route {
            case .artist:
                MusicArtistPanelContent(
                    catalog: catalog,
                    onOpenAlbum: { path.append(.album($0.id)) },
                    onLongPress: { queueMenuTarget = $0 }
                )
                .imPanelChrome(title: catalog.artistName)
            case .album(let albumID):
                let album = catalog.album(albumID)
                MusicAlbumPanelContent(
                    catalog: catalog,
                    album: album,
                    nowPlayingID: currentTrack?.id,
                    onPlayTrack: { track in
                        let tracks = catalog.tracks(in: album)
                        play(tracks, startingAt: tracks.firstIndex(of: track) ?? 0)
                    },
                    onLongPress: { queueMenuTarget = $0 }
                )
                .imPanelChrome(title: album.title)
            }
        }
    }

    /// The scene's single FAB. Overlaid on the root so every view shares literally
    /// the same button; disabled while the catalog scan is still running. The
    /// reader ignores the bottom safe area so `edgeGap` keeps one consistent gap
    /// above the true screen edge. Only the FAB circle hit-tests — the rest of
    /// the overlay is transparent to touches.
    /// The bottom keep-out inset shared by the FAB overlay and the player
    /// layouts: the real safe-area bottom inset, floored at `lg` so there's
    /// always a gap above the screen edge even on devices without a home
    /// indicator.
    private func edgeGap(_ proxy: GeometryProxy) -> CGFloat {
        max(proxy.safeAreaInsets.bottom, IMTheme.Spacing.lg)
    }

    // MARK: - Player layout

    /// The gradient screen's content: a full-bleed cover-art carousel with the
    /// flat transport band connected directly beneath it, so art and controls
    /// read as one sheet. The sheet pins to the top and a bottom spacer drops
    /// the leftover space beneath it — the bottom padding reserves the FAB zone
    /// so that lower gap is measured to the button, not the screen edge.
    private var playerLayout: some View {
        GeometryReader { proxy in
            playerScreen(proxy: proxy, track: currentTrack) {
                IMCarousel(playOrder, id: \.id, currentIndex: $trackIndex, sideInset: 0) { track in
                    IMRemoteImage(
                        url: track.coverURL,
                        size: proxy.size.width,
                        cornerRadius: 0,
                        fallback: {
                            IMSkeleton.rect(width: proxy.size.width, height: proxy.size.width, cornerRadius: 0)
                        }
                    )
                }
                .frame(height: proxy.size.width)
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }

    // MARK: - Loading layout

    /// The loading state IS the real player layout: `playerScreen` rendered from
    /// a placeholder track (a plain cover block plus the live `playerControls`),
    /// then redacted and shimmered. No separate skeleton twin to keep in sync —
    /// the shimmer sweeps the finished silhouette. Disabled so the redacted
    /// controls don't take taps while the catalog scans.
    private var loadingLayout: some View {
        GeometryReader { proxy in
            playerScreen(proxy: proxy, track: Self.placeholderTrack) {
                Rectangle()
                    .fill(IMTheme.separator)
                    .frame(width: proxy.size.width, height: proxy.size.width)
            }
            .redacted(reason: .placeholder)
            .imShimmer()
            .disabled(true)
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }

    /// Shared player-screen recipe: the square cover (a live carousel or a
    /// loading block) atop the flat `playerControls` band, top-aligned with a
    /// bottom spacer that reserves the FAB zone below. `track` supplies the
    /// band's meta/scrubber — the placeholder track while loading.
    @ViewBuilder
    private func playerScreen<Cover: View>(
        proxy: GeometryProxy,
        track: MusicTrack?,
        @ViewBuilder cover: () -> Cover
    ) -> some View {
        VStack(spacing: 0) {
            cover()

            if let track {
                playerControls(track)
                    .background(IMTheme.Surface.primary)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, edgeGap(proxy) + IMFloatingActionButton.diameter)
    }

    // MARK: - Empty layout

    /// Shown when the scan finds no MP3s. The root-overlay FAB still switches to
    /// the (empty) library or exits.
    private var emptyLayout: some View {
        IMEmptyState(
            title: "No Music",
            systemImage: "music.note",
            description: "Add MP3 files to the app's Audio folder to build your library."
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Sections

    /// Track meta + transport + scrubber — the shared interior of the
    /// card-framed contexts (FAB menu, queue sheet) and the player screen's
    /// flat band.
    private func playerControls(_ track: MusicTrack) -> some View {
        VStack(spacing: IMTheme.Spacing.md) {
            trackMeta(track)
            transportRow
            scrubber(track)
        }
        .padding(IMTheme.Spacing.md)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func playerCard() -> some View {
        if let track = currentTrack {
            playerControls(track)
                .imCard()
        }
    }

    private func trackMeta(_ track: MusicTrack) -> some View {
        VStack(spacing: Self.trackMetaSpacing) {
            Text(track.title)
                .font(.title2.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .lineLimit(1)
            Text(track.artist)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }

    private var transportRow: some View {
        HStack(spacing: 0) {
            IMIconButton(
                systemImage: "shuffle",
                active: isShuffling,
                accessibilityLabel: "Shuffle"
            ) {
                toggleShuffle()
            }
            Spacer()
            IMIconButton(
                systemImage: "backward.fill",
                disabled: trackIndex == 0,
                accessibilityLabel: "Previous"
            ) {
                goTo(trackIndex - 1)
            }
            Spacer()

            IMToolbarButton(
                systemImage: isPlaying ? "pause.fill" : "play.fill",
                size: .prominent,
                accessibilityLabel: isPlaying ? "Pause" : "Play"
            ) {
                togglePlay()
            }

            Spacer()
            IMIconButton(
                systemImage: "forward.fill",
                disabled: trackIndex >= playOrder.count - 1 && repeatMode != .all,
                accessibilityLabel: "Next"
            ) {
                if trackIndex < playOrder.count - 1 {
                    goTo(trackIndex + 1)
                } else if repeatMode == .all {
                    goTo(0)
                }
            }
            Spacer()
            IMIconButton(
                systemImage: "repeat",
                active: repeatMode.isActive,
                badge: repeatMode == .one ? .count(1) : nil,
                accessibilityLabel: "Repeat"
            ) {
                repeatMode = repeatMode.next
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    private func scrubber(_ track: MusicTrack) -> some View {
        IMSlider(
            value: $currentTime,
            in: 0...track.durationSeconds,
            leading: .text(musicTimeLabel(seconds: currentTime)),
            trailing: .text("-\(musicTimeLabel(seconds: max(0, track.durationSeconds - currentTime)))")
        )
    }

    // MARK: - FAB menu

    /// The FAB's IMActionsOverlay grid: both views are always one tap away
    /// (Social's fixed-row pattern — no context-aware tiles). Top 3-up row is
    /// Library plus the Artist/Album library jump-ins (those two grey out while
    /// no track is loaded); bottom 3-up row is Player, Queue, Exit. Every view
    /// tile resets the navigation `path` to exactly its destination — the FAB is
    /// reachable from inside the panels, so a tile that only flipped
    /// `currentView` would leave a stale panel covering the chosen view. The
    /// path/view swap runs inside `imInstantSwitch`, so it lands settled with no
    /// slide, tab-bar style, while the menu itself still fades out.
    private var fabMenu: some View {
        IMActionGrid {
            IMActionGridRow(
                IMActionGridButton(systemImage: "books.vertical", title: "Library") {
                    showMenu = false
                    imInstantSwitch {
                        currentView = .library
                        path = []
                    }
                },
                IMActionGridButton(
                    systemImage: "music.mic",
                    title: "Artist",
                    disabled: currentTrack == nil
                ) {
                    showMenu = false
                    imInstantSwitch {
                        currentView = .library
                        path = [.artist]
                    }
                },
                IMActionGridButton(
                    systemImage: "rectangle.stack",
                    title: "Album",
                    disabled: currentTrack == nil
                ) {
                    showMenu = false
                    imInstantSwitch {
                        currentView = .library
                        if let currentAlbum { path = [.album(currentAlbum.id)] }
                    }
                }
            )
            IMActionGridRow(
                IMActionGridButton(systemImage: "play.circle", title: "Player") {
                    showMenu = false
                    imInstantSwitch {
                        currentView = .player
                        path = []
                    }
                },
                IMActionGridButton(systemImage: "list.bullet", title: "Queue") {
                    showMenu = false
                    showQueue = true
                },
                IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                    dismiss()
                }
            )
        }
    }

    /// Long-press menu: a header naming the pressed target over a 2-up
    /// [Play, Add to Queue] row.
    private var queueTargetMenu: some View {
        VStack {
            Spacer()
            if let target = queueMenuTarget, let catalog {
                VStack(spacing: IMTheme.Spacing.md) {
                    Text(label(for: target, in: catalog))
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                        .lineLimit(1)
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "play.fill", title: "Play") {
                            switch target {
                            case .track(let t):
                                let tracks = catalog.tracks(in: catalog.album(t.albumID))
                                play(tracks, startingAt: tracks.firstIndex(of: t) ?? 0)
                            case .album, .artist:
                                play(target.tracks(in: catalog), startingAt: 0)
                            }
                        },
                        IMActionGridButton(systemImage: "text.badge.plus", title: "Add to Queue") {
                            addToQueue(target, catalog: catalog)
                        }
                    )
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.bottom, IMTheme.Spacing.xxl)
            }
        }
    }

    /// Display label for a long-press target — the `.artist` case resolves to the
    /// live catalog artist name.
    private func label(for target: MusicQueueTarget, in catalog: MusicCatalog) -> String {
        if case .artist = target { return catalog.artistName }
        return target.label
    }

    // MARK: - Queue sheet

    private var queueSheet: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text("Up Next")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .padding(.top, IMTheme.Spacing.sm)

            // The queue fills the upper area and scrolls; the now-playing summary
            // and card-framed transport controls sit at the bottom, within thumb
            // reach. An empty queue shows IMEmptyState in the fill area instead
            // of the list.
            if upNext.wrappedValue.isEmpty {
                IMEmptyState(
                    title: "Nothing up next",
                    systemImage: "music.note.list"
                )
                .frame(maxHeight: .infinity)
            } else {
                IMReorderableRowList(items: upNext, id: \.id) { track in
                    IMListRow(
                        title: track.title,
                        subtitle: track.artist,
                        leading: {
                            IMRemoteImage(
                                url: track.coverURL,
                                size: musicCoverThumbSize,
                                cornerRadius: IMTheme.Radius.sm,
                                fallback: {
                                    IMSkeleton.rect(
                                        width: musicCoverThumbSize,
                                        height: musicCoverThumbSize,
                                        cornerRadius: IMTheme.Radius.sm
                                    )
                                }
                            )
                        },
                        trailing: {
                            Text(musicTimeLabel(seconds: track.durationSeconds))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    )
                }
                .onChange(of: upNext.wrappedValue.map(\.id)) { _, _ in
                    toast = IMToast.Item(text: "Queue updated")
                }
            }

            playerCard()
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity)
    }

    // MARK: - Bool bridges

    private var queueMenuPresented: Binding<Bool> {
        Binding(get: { queueMenuTarget != nil }, set: { if !$0 { queueMenuTarget = nil } })
    }

    // MARK: - Playback engine

    private var currentTrack: MusicTrack? {
        guard !playOrder.isEmpty else { return nil }
        return playOrder[max(0, min(playOrder.count - 1, trackIndex))]
    }

    private var currentAlbum: MusicAlbum? {
        guard let catalog, let currentTrack else { return nil }
        return catalog.album(currentTrack.albumID)
    }

    /// Player gradient — the current album's palette, or neutral while loading /
    /// empty.
    private var currentPalette: MusicPalette {
        currentAlbum?.palette ?? .neutral
    }

    /// Jump without stopping playback (auto-advance, carousel select, next/prev).
    private func goTo(_ index: Int) {
        // The reload normally happens via the scene-root `.onChange(of: trackIndex)`,
        // which fires whenever the index actually changes. The one case it can't
        // fire is a no-op index (single-track playOrder wrapping to itself, or a
        // library play that lands on the same index the player already showed) —
        // there the collection changed but the index didn't, so reload directly.
        let needsDirectReload = index == trackIndex
        trackIndex = index
        currentTime = 0
        if needsDirectReload {
            loadAudio(autoplay: isPlaying)
        }
    }

    /// Called by the tick when currentTime reaches the track's duration.
    private func advanceAtTrackEnd() {
        switch repeatMode {
        case .one:
            currentTime = 0                                     // replay, stay playing
            audioPlayer?.currentTime = 0
            audioPlayer?.play()
        case .off, .all:
            if trackIndex < playOrder.count - 1 {
                goTo(trackIndex + 1)
            } else if repeatMode == .all {
                goTo(0)
            } else {
                isPlaying = false                               // parked at the end
                audioPlayer?.pause()
            }
        }
    }

    /// Loads `currentTrack`'s bundled MP3 into a fresh player, replacing any
    /// previous one. No current track (still loading / empty catalog) leaves
    /// `audioPlayer` nil so the UI keeps working in simulated silence (see the
    /// tick's fallback branch).
    private func loadAudio(autoplay: Bool) {
        audioPlayer?.stop()
        audioPlayer = nil
        guard let url = currentTrack?.audioURL else { return }
        if !didConfigureAudioSession {
            try? AVAudioSession.sharedInstance().setCategory(.playback)
            try? AVAudioSession.sharedInstance().setActive(true)
            didConfigureAudioSession = true
        }
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        player?.currentTime = currentTime
        audioPlayer = player
        if autoplay {
            audioPlayer?.play()
        }
    }

    private func toggleShuffle() {
        isShuffling.toggle()
        guard trackIndex + 1 < playOrder.count else { return }
        let upcoming: [MusicTrack]
        if isShuffling {
            upcoming = Array(playOrder[(trackIndex + 1)...]).shuffled()
        } else {                                                // restore catalog order
            let ids = Set(playOrder[(trackIndex + 1)...].map(\.id))
            upcoming = (catalog?.tracks ?? playOrder).filter { ids.contains($0.id) }
        }
        playOrder = Array(playOrder[...trackIndex]) + upcoming
    }

    /// The queue sheet's binding: everything after the current track.
    private var upNext: Binding<[MusicTrack]> {
        Binding(
            get: { trackIndex + 1 < playOrder.count ? Array(playOrder[(trackIndex + 1)...]) : [] },
            set: { playOrder = Array(playOrder[...trackIndex]) + $0 }
        )
    }

    /// Long-press "Play": context = the pressed thing. For `.track` the context
    /// is the track's collection when pressed inside a panel.
    private func play(_ tracks: [MusicTrack], startingAt index: Int) {
        guard !tracks.isEmpty else { return }
        playOrder = tracks
        // Set before `goTo`: the reload runs via the scene-root
        // `.onChange(of: trackIndex)` (or, when the index doesn't change, `goTo`'s
        // own direct reload), and both read `isPlaying` to decide autoplay — so it
        // must already be `true` here.
        isPlaying = true
        goTo(index)
        startPlaybackTick()
        queueMenuTarget = nil
        imInstantSwitch {
            currentView = .player
            path = []
        }
    }

    private func addToQueue(_ target: MusicQueueTarget, catalog: MusicCatalog) {
        playOrder.append(contentsOf: target.tracks(in: catalog))
        queueMenuTarget = nil
        toast = IMToast.Item(text: "Added to queue")
    }

    private func togglePlay() {
        isPlaying.toggle()
        if isPlaying {
            if audioPlayer == nil {
                loadAudio(autoplay: true)
            } else {
                audioPlayer?.play()
            }
            startPlaybackTick()
        } else {
            audioPlayer?.pause()
            playbackTimer?.cancel()
            playbackTimer = nil
        }
    }

    private func startPlaybackTick() {
        playbackTimer?.cancel()
        playbackTimer = Task { @MainActor in
            while isPlaying {
                do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
                if let audioPlayer {
                    // Sync from the real player instead of incrementing a
                    // simulated clock; track end is the player having stopped
                    // on its own after actually making progress.
                    currentTime = audioPlayer.currentTime
                    if !audioPlayer.isPlaying && currentTime > 0 {
                        advanceAtTrackEnd()
                    }
                } else if let track = currentTrack, currentTime < track.durationSeconds {
                    currentTime += 0.5                          // missing resource: simulate
                } else {
                    advanceAtTrackEnd()
                }
            }
        }
    }
}

// MARK: - Private types

/// Scene-local navigation route for the drill-in panels pushed onto the scene's
/// `NavigationStack`: the artist's album list, then an album's track list (keyed
/// by album id so the route stays `Hashable`).
private enum MusicRoute: Hashable {
    case artist
    case album(String)          // album id
}

private enum RepeatMode {
    case off, all, one
    var next: RepeatMode {
        switch self {
        case .off: return .all
        case .all: return .one
        case .one: return .off
        }
    }
    var isActive: Bool { self != .off }
}

#Preview {
    NowPlayingScene()
}
