import SwiftUI
import Observation
import AVFoundation
import iOSMtrls

// MARK: - Scene types

/// The two root views, swapped instantly from the FAB: the Artists stack and
/// the Player.
enum MusicRootView {
    case artists, player
}

/// The pages the Artists stack pushes, by artist id and album id.
enum MusicRoute: Hashable {
    case artist(String)
    case album(String)
}

/// The Repeat button's three states, in the order it cycles.
enum MusicRepeat {
    case off, all, one

    var next: MusicRepeat {
        switch self {
        case .off: .all
        case .all: .one
        case .one: .off
        }
    }

    var systemImage: String {
        self == .one ? "repeat.1" : "repeat"
    }

    /// What VoiceOver reads as the Repeat button's value.
    var spokenValue: String {
        switch self {
        case .off: "Off"
        case .all: "All"
        case .one: "One"
        }
    }
}

// MARK: - Model

/// Owns the Music scene: the site's catalog, the queue and playback, where
/// the scene stands (the root view and the Artists stack's pushed pages),
/// and every overlay. Every surface reads and changes this one model.
///
/// The queue is history, the current entry, then up next. History is the
/// list's songs before the one play began on, then what played after it,
/// shuffle included, so stepping back walks it in that order. Playback is one
/// `AVPlayer` per track, streaming the site's MP3; a half-second tick syncs
/// `currentTime` from it and moves on when a track ends, wherever the scene
/// is showing.
@MainActor @Observable
final class MusicModel {
    // Library
    /// `nil` until `load()` runs.
    private(set) var catalog: MusicCatalog?
    /// Each album's own cover, read from its first track's MP3 tags and held
    /// for the session, by album id. An album has none while its cover loads
    /// or when it can't be read, and shows its project photo instead.
    private(set) var covers: [String: UIImage] = [:]

    // Navigation
    var rootView: MusicRootView = .artists
    /// The Artists stack's pushed pages. Only the stack's own pushes and
    /// pops change it, so it holds while the Player shows, and the Artists
    /// tile comes back to the same place.
    var path: [MusicRoute] = []

    // Queue and playback
    /// History, the current entry, then up next.
    private(set) var queue: [MusicQueueEntry] = []
    private(set) var currentIndex = 0
    private(set) var currentTime: Double = 0
    private(set) var isPlaying = false
    private(set) var isShuffling = false
    private(set) var repeatMode: MusicRepeat = .off

    // Overlays
    var showingQueue = false
    var showingMenu = false
    var queueMenuTarget: MusicQueueTarget?
    var toast: IMToast.Item?

    // Engine
    /// Every entry in the order it was queued; turning shuffle off puts up
    /// next back in this order.
    @ObservationIgnored private var queuedOrder: [MusicQueueEntry] = []
    @ObservationIgnored private var player: AVPlayer?
    @ObservationIgnored private var tick: Task<Void, Never>?
    @ObservationIgnored private var sessionIsSet = false

    /// How far short of a track's end a seek stops, in seconds.
    private static let seekEndMargin: Double = 1

    // MARK: Derived state

    var currentEntry: MusicQueueEntry? {
        queue.indices.contains(currentIndex) ? queue[currentIndex] : nil
    }

    var currentTrack: MusicTrack? {
        currentEntry?.track
    }

    var currentAlbum: MusicAlbum? {
        currentTrack.flatMap { catalog?.album($0.albumID) }
    }

    var currentArtist: MusicArtist? {
        currentAlbum.flatMap { catalog?.artist($0.artistID) }
    }

    /// The entries after the current one. Setting it reorders or removes up
    /// next; history and the current entry stay put.
    var upNext: [MusicQueueEntry] {
        get { Array(queue.dropFirst(currentIndex + 1)) }
        set { queue = Array(queue.prefix(currentIndex + 1)) + newValue }
    }

    /// Repeat All wraps Next from the last entry to the first, and Previous
    /// the other way.
    var wraps: Bool {
        repeatMode == .all
    }

    var canGoBack: Bool {
        previousIndex != nil
    }

    var canGoForward: Bool {
        nextIndex != nil
    }

    func isCurrent(_ track: MusicTrack) -> Bool {
        currentTrack?.id == track.id
    }

    /// The album's embedded cover, once it's read.
    func cover(_ albumID: String?) -> UIImage? {
        albumID.flatMap { covers[$0] }
    }

    // The step rule: Repeat All wraps, and a one-entry queue never steps.

    private var nextIndex: Int? {
        guard queue.count > 1 else { return nil }
        if currentIndex < queue.count - 1 { return currentIndex + 1 }
        return wraps ? 0 : nil
    }

    private var previousIndex: Int? {
        guard queue.count > 1 else { return nil }
        if currentIndex > 0 { return currentIndex - 1 }
        return wraps ? queue.count - 1 : nil
    }

    // MARK: Loading

    /// Loads the site's catalog once and queues every track, paused on the
    /// first, then reads every album's cover from its stream, all at once,
    /// each landing in `covers` as it's read.
    func load() async {
        guard catalog == nil else { return }
        let loaded = MusicCatalog.site()
        catalog = loaded
        replaceQueue(with: loaded.tracks, current: 0)
        await withTaskGroup(of: (String, UIImage?).self) { group in
            for album in loaded.albums {
                guard let url = loaded.tracks(in: album).first?.audioURL else { continue }
                let id = album.id
                group.addTask {
                    let cover = await musicEmbeddedCover(from: url)
                    return (id, cover)
                }
            }
            for await (id, cover) in group {
                covers[id] = cover
            }
        }
    }

    /// Stops playback for good: the scene is going away.
    func stop() {
        stopTick()
        player?.pause()
        player = nil
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false)
        sessionIsSet = false
    }

    // MARK: Transport

    /// Makes the entry at `index` (clamped) current from 0:00, playing on if
    /// playback was on. The same index starts the track over.
    func goTo(_ index: Int) {
        guard !queue.isEmpty else { return }
        currentIndex = min(max(index, 0), queue.count - 1)
        currentTime = 0
        loadAudio()
    }

    func next() {
        if let nextIndex { goTo(nextIndex) }
    }

    func previous() {
        if let previousIndex { goTo(previousIndex) }
    }

    func togglePlay() {
        guard currentEntry != nil else { return }
        isPlaying.toggle()
        if isPlaying {
            if let player { player.play() } else { loadAudio() }
            startTick()
        } else {
            player?.pause()
            stopTick()
        }
    }

    /// Shuffle on shuffles up next; off puts it back in queued order. The
    /// current entry and history never move.
    func toggleShuffle() {
        isShuffling.toggle()
        if isShuffling {
            upNext.shuffle()
        } else {
            let ids = Set(upNext.map(\.id))
            upNext = queuedOrder.filter { ids.contains($0.id) }
        }
    }

    func cycleRepeat() {
        repeatMode = repeatMode.next
    }

    /// Moves playback to `seconds`, stopping `seekEndMargin` short of the
    /// track's end: a seek never ends a track, so a scrubber held at its far
    /// end can't skip. Only playback reaching the end moves the queue on.
    func seek(to seconds: Double) {
        let end = max((currentTrack?.durationSeconds ?? 0) - Self.seekEndMargin, 0)
        currentTime = min(max(seconds, 0), end)
        player?.seek(to: Self.playerTime(currentTime), toleranceBefore: .zero, toleranceAfter: .zero)
    }

    // MARK: Playing and queueing

    /// Replaces the queue with fresh entries for `tracks` and plays from
    /// `index` on the Player; the Artists stack keeps its place. `true` /
    /// `false` turn shuffle on / off; `nil` keeps the setting, shuffling what
    /// follows while it's on.
    func play(_ tracks: [MusicTrack], from index: Int, shuffled: Bool? = nil) {
        guard !tracks.isEmpty else { return }
        if let shuffled { isShuffling = shuffled }
        isPlaying = true
        replaceQueue(with: tracks, current: index)
        startTick()
        switchTo(.player)
    }

    /// The queue menu's Play and Shuffle: an artist's or album's songs from
    /// the first, or a song from its place in the list it was held in. For
    /// an artist or album, `shuffled` turns shuffle on or off, as the Play
    /// and Shuffle buttons do; a song keeps the setting, as tapping its row
    /// does.
    func play(_ target: MusicQueueTarget, shuffled: Bool = false) {
        guard let catalog else { return }
        queueMenuTarget = nil
        switch target {
        case .artist, .album:
            play(target.tracks(in: catalog), from: 0, shuffled: shuffled)
        case .track(let track, let context):
            play(context, from: context.firstIndex(of: track) ?? 0)
        }
    }

    /// The queue menu's Add to Queue: fresh entries at the end of up next.
    func addToQueue(_ target: MusicQueueTarget) {
        guard let catalog else { return }
        let entries = target.tracks(in: catalog).map(MusicQueueEntry.init(track:))
        queue += entries
        queuedOrder += entries
        queueMenuTarget = nil
        toast = IMToast.Item(
            text: entries.count == 1
                ? "Added to the queue"
                : "Added \(musicCount(entries.count, "song")) to the queue"
        )
    }

    /// Removes an up-next entry; history and the current entry stay.
    func removeFromQueue(_ id: UUID) {
        upNext.removeAll { $0.id == id }
    }

    /// Moves an up-next entry `offset` places, stopping at either end.
    func moveInQueue(_ id: UUID, by offset: Int) {
        var entries = upNext
        guard let from = entries.firstIndex(where: { $0.id == id }) else { return }
        let to = min(max(from + offset, 0), entries.count - 1)
        guard to != from else { return }
        entries.insert(entries.remove(at: from), at: to)
        upNext = entries
    }

    // MARK: Navigation

    /// A root-view tile: lands on `view`, instantly. The menu closes outside
    /// the switch, so its fade plays over the swapped view. `path` is left
    /// alone, so the Artists stack comes back exactly where it was.
    func switchTo(_ view: MusicRootView) {
        showingMenu = false
        imInstantSwitch { rootView = view }
    }

    // MARK: Engine

    /// Fresh entries for `tracks`, the one at `index` current; while shuffle
    /// is on, what follows it is shuffled.
    private func replaceQueue(with tracks: [MusicTrack], current index: Int) {
        let entries = tracks.map(MusicQueueEntry.init(track:))
        queue = entries
        queuedOrder = entries
        goTo(index)
        if isShuffling { upNext.shuffle() }
    }

    /// Streams the current track into a fresh player from `currentTime`,
    /// playing it while playback is on.
    private func loadAudio() {
        player?.pause()
        player = nil
        guard let url = currentTrack?.audioURL else { return }
        if !sessionIsSet {
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.playback)
            try? session.setActive(true)
            sessionIsSet = true
        }
        let player = AVPlayer(url: url)
        if currentTime > 0 {
            player.seek(to: Self.playerTime(currentTime), toleranceBefore: .zero, toleranceAfter: .zero)
        }
        if isPlaying { player.play() }
        self.player = player
    }

    private static func playerTime(_ seconds: Double) -> CMTime {
        CMTime(seconds: seconds, preferredTimescale: 600)
    }

    private func startTick() {
        tick?.cancel()
        tick = Task { [weak self] in
            while true {
                do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
                // A pause can land between the sleep ending and this line.
                guard let self, !Task.isCancelled else { return }
                self.advanceClock()
            }
        }
    }

    private func stopTick() {
        tick?.cancel()
        tick = nil
    }

    /// One tick: `currentTime` follows the player while it plays, and holds
    /// while it buffers, so a seek's target stays put until the stream gets
    /// there. The track has ended when the player pauses on its own after
    /// making progress, as it does at the end of the stream. A stream that
    /// fails stops playback, and the next Play streams it again.
    private func advanceClock() {
        guard let player else { return }
        if player.currentItem?.status == .failed {
            isPlaying = false
            stopTick()
            self.player = nil
            return
        }
        let time = player.currentTime().seconds
        switch player.timeControlStatus {
        case .playing:
            if time.isFinite { currentTime = time }
        case .paused:
            if currentTime > 0 || time > 0 { trackEnded() }
        default:
            break
        }
    }

    /// Repeat One plays the track again, and so does Repeat All on a
    /// one-entry queue, which never steps; otherwise playback moves on, or
    /// parks paused at 0:00 when nothing follows.
    private func trackEnded() {
        if repeatMode == .one || (wraps && queue.count == 1) {
            seek(to: 0)
            player?.play()
        } else if canGoForward {
            next()
        } else {
            isPlaying = false
            stopTick()
            seek(to: 0)
        }
    }
}
