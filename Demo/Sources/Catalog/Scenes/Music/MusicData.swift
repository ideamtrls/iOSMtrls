import SwiftUI
import AVFoundation
import iOSMtrls

/// The Music scene's data: the value types and the async loader that builds
/// the catalog at launch by scanning the bundled `Audio/` directory and
/// reading each MP3's ID3 tags — titles, artist, album, track order,
/// durations, and embedded artwork (extracted to the caches directory at
/// runtime). Albums group into artists by the album's artist, and an artist's
/// photo is the bundled `Artists/<artist id>.jpg`. No views and no playback
/// live here.

struct MusicTrack: Identifiable, Hashable {
    let id: String              // slug of the filename (lowercased, alphanumerics-and-hyphens)
    let title: String           // ID3 title tag; fallback = filename without extension
    let artist: String
    let albumID: String
    let trackNumber: Int        // ID3 track tag; fallback 0
    let durationSeconds: Double // from the asset
    let audioURL: URL           // the bundled file (a missing one runs the model's simulated clock)
    let coverURL: URL?          // extracted-artwork cache file (nil if the file has no art)
}

struct MusicAlbum: Identifiable, Hashable {
    let id: String              // slug of the album title
    let title: String
    let artistID: String        // slug of `artist`
    let artist: String          // the most common track artist
    let trackIDs: [String]      // sorted by trackNumber (ties: by title)
    let coverURL: URL?
}

struct MusicArtist: Identifiable, Hashable {
    let id: String              // slug of the name
    let name: String
    let imageURL: URL?          // the bundled `Artists/<id>.jpg`, else their first album cover, else nil
    let albumIDs: [String]      // in album title order
}

struct MusicCatalog: Hashable {
    let artists: [MusicArtist]  // sorted by name
    let albums: [MusicAlbum]    // sorted by title
    let tracks: [MusicTrack]    // album order: albums[0]'s tracks, then albums[1]'s, …

    func artist(_ id: String) -> MusicArtist? {
        artists.first { $0.id == id }
    }

    func album(_ id: String) -> MusicAlbum? {
        albums.first { $0.id == id }
    }

    func albums(by artist: MusicArtist) -> [MusicAlbum] {
        artist.albumIDs.compactMap(album)
    }

    func tracks(in album: MusicAlbum) -> [MusicTrack] {
        album.trackIDs.compactMap { id in tracks.first { $0.id == id } }
    }

    func tracks(by artist: MusicArtist) -> [MusicTrack] {
        albums(by: artist).flatMap(tracks(in:))
    }

    /// Scans the bundled `Audio/` directory and builds the whole library from the
    /// MP3s' ID3 metadata. Pure I/O — runs off the main actor; callers await it
    /// from a `.task`. A missing directory or zero files yields an empty catalog.
    static func load() async -> MusicCatalog {
        let empty = MusicCatalog(artists: [], albums: [], tracks: [])

        guard let audioDir = Bundle.main.resourceURL?.appendingPathComponent("Audio"),
              let contents = try? FileManager.default.contentsOfDirectory(
                  at: audioDir, includingPropertiesForKeys: nil)
        else { return empty }

        let files = contents
            .filter { $0.pathExtension.lowercased() == "mp3" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        guard !files.isEmpty else { return empty }

        // Scan every file into a raw record (metadata as tagged, artwork bytes held
        // for later per-album extraction).
        var raws: [RawTrack] = []
        for url in files {
            let asset = AVURLAsset(url: url)
            guard let loaded = try? await asset.load(.metadata, .duration) else { continue }
            let (metadata, duration) = loaded

            let filenameTitle = url.deletingPathExtension().lastPathComponent
            let title = await commonString(metadata, .commonIdentifierTitle) ?? filenameTitle
            let artist = await commonString(metadata, .commonIdentifierArtist) ?? "Unknown Artist"
            let albumTitle = await commonString(metadata, .commonIdentifierAlbumName) ?? "Unknown Album"
            let trackNumber = await trackNumber(from: metadata)
            let artwork = await artworkData(from: metadata)
            let seconds = duration.seconds.isFinite ? duration.seconds : 0

            raws.append(RawTrack(
                id: musicSlug(filenameTitle),
                title: title,
                artist: artist,
                albumTitle: albumTitle,
                albumID: musicSlug(albumTitle),
                trackNumber: trackNumber,
                durationSeconds: seconds,
                audioURL: url,
                artwork: artwork
            ))
        }
        guard !raws.isEmpty else { return empty }

        // Fresh artwork cache directory (overwritten each launch — cheap, always
        // matches the current MP3s).
        let artDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MusicArt")
        try? FileManager.default.createDirectory(at: artDir, withIntermediateDirectories: true)

        // Group into albums; each album's cover is its first track's artwork,
        // and every track in it shares that cover.
        var albums: [MusicAlbum] = []
        var tracks: [MusicTrack] = []
        for (albumID, group) in Dictionary(grouping: raws, by: \.albumID) {
            let sorted = group.sorted { ($0.trackNumber, $0.title) < ($1.trackNumber, $1.title) }
            var albumCover: URL?
            if let data = sorted.first?.artwork {
                let file = artDir.appendingPathComponent("\(albumID).art")
                if (try? data.write(to: file)) != nil { albumCover = file }
            }
            let artist = mostCommon(sorted.map(\.artist)) ?? "Unknown Artist"
            albums.append(MusicAlbum(
                id: albumID,
                title: sorted[0].albumTitle,
                artistID: musicSlug(artist),
                artist: artist,
                trackIDs: sorted.map(\.id),
                coverURL: albumCover
            ))
            tracks += sorted.map { raw in
                MusicTrack(
                    id: raw.id,
                    title: raw.title,
                    artist: raw.artist,
                    albumID: albumID,
                    trackNumber: raw.trackNumber,
                    durationSeconds: raw.durationSeconds,
                    audioURL: raw.audioURL,
                    coverURL: albumCover
                )
            }
        }

        return MusicCatalog(albums: albums, tracks: tracks, artistImage: musicBundledArtistImage)
    }
}

extension MusicCatalog {
    /// Assembles a catalog from albums and their tracks, given in any order:
    /// albums A–Z, grouped into artists A–Z by the album's artist (grouping
    /// keeps each artist's albums in title order), and the tracks in album
    /// then track order. `artistImage` gives each artist's image by its id;
    /// an artist it has none for takes their first album cover.
    init(albums: [MusicAlbum], tracks: [MusicTrack], artistImage: (_ artistID: String) -> URL?) {
        let albums = albums.sorted { isAscending($0.title, $1.title) }
        let artists = Dictionary(grouping: albums, by: \.artistID)
            .map { id, albums in
                MusicArtist(
                    id: id,
                    name: albums[0].artist,
                    imageURL: artistImage(id) ?? albums.first { $0.coverURL != nil }?.coverURL,
                    albumIDs: albums.map(\.id)
                )
            }
            .sorted { isAscending($0.name, $1.name) }
        let byID = Dictionary(uniqueKeysWithValues: tracks.map { ($0.id, $0) })
        self.init(
            artists: artists,
            albums: albums,
            tracks: albums.flatMap { $0.trackIDs.compactMap { byID[$0] } }
        )
    }
}

/// An artist's bundled photo, `Artists/<artist id>.jpg`, or nil when the app
/// ships none for them.
func musicBundledArtistImage(_ artistID: String) -> URL? {
    Bundle.main.url(forResource: artistID, withExtension: "jpg", subdirectory: "Artists")
}

// MARK: - Scan helpers

/// One file's tagged values, before albums are assembled and artwork extracted.
private struct RawTrack {
    let id: String
    let title: String
    let artist: String
    let albumTitle: String
    let albumID: String
    let trackNumber: Int
    let durationSeconds: Double
    let audioURL: URL
    let artwork: Data?
}

/// Non-empty common string value for an identifier, or nil.
private func commonString(_ metadata: [AVMetadataItem], _ id: AVMetadataIdentifier) async -> String? {
    guard let item = AVMetadataItem.metadataItems(from: metadata, filteredByIdentifier: id).first else {
        return nil
    }
    if let s = try? await item.load(.stringValue), !s.isEmpty { return s }
    return nil
}

/// Embedded cover-art bytes, or nil when the file carries no artwork.
private func artworkData(from metadata: [AVMetadataItem]) async -> Data? {
    guard let item = AVMetadataItem.metadataItems(
        from: metadata, filteredByIdentifier: .commonIdentifierArtwork).first else { return nil }
    return try? await item.load(.dataValue)
}

/// Track number: the leading integer of the ID3 track frame (handles "3/9"),
/// falling back to the iTunes `trkn` atom, then 0. Filtering by identifier only
/// catches ID3 v2.3/v2.4 (`TRCK`); v2.2 frames (`TRK`) arrive with a nil
/// identifier, so match those by raw key as a fallback.
private func trackNumber(from metadata: [AVMetadataItem]) async -> Int {
    if let item = AVMetadataItem.metadataItems(
        from: metadata, filteredByIdentifier: .id3MetadataTrackNumber).first,
       let n = await intValue(of: item) { return n }
    if let item = AVMetadataItem.metadataItems(
        from: metadata, filteredByIdentifier: .iTunesMetadataTrackNumber).first,
       let n = await intValue(of: item) { return n }
    for item in metadata where item.keySpace == .id3 {
        guard let key = item.key as? String, key == "TRK" || key == "TRCK" else { continue }
        if let n = await intValue(of: item) { return n }
    }
    return 0
}

/// Leading integer of an item's string/number/data value (e.g. "3/9" → 3), or nil.
private func intValue(of item: AVMetadataItem) async -> Int? {
    if let s = try? await item.load(.stringValue), let n = leadingInt(s) { return n }
    if let num = try? await item.load(.numberValue) { return num.intValue }
    if let d = try? await item.load(.dataValue),
       let n = leadingInt(String(decoding: d, as: UTF8.self)) { return n }
    return nil
}

/// Leading run of digits parsed as an Int (e.g. "3/9" → 3), or nil.
private func leadingInt(_ s: String) -> Int? {
    Int(s.trimmingCharacters(in: .whitespaces).prefix { $0.isNumber })
}

/// Most frequent element (ties broken by first appearance), or nil when empty.
private func mostCommon<T: Hashable>(_ values: [T]) -> T? {
    var counts: [T: Int] = [:]
    for v in values { counts[v, default: 0] += 1 }
    return values.max { counts[$0]! < counts[$1]! }
}

/// Lowercased slug of alphanumerics and single hyphens, e.g.
/// "Some Track (live)" → "some-track-live". Every catalog id is one.
func musicSlug(_ text: String) -> String {
    var slug = ""
    var pendingHyphen = false
    for ch in text.lowercased() {
        if ch.isASCII && (ch.isLetter || ch.isNumber) {
            if pendingHyphen && !slug.isEmpty { slug.append("-") }
            pendingHyphen = false
            slug.append(ch)
        } else {
            pendingHyphen = true
        }
    }
    return slug
}

/// The library's A–Z order: Finder-style, so case and numbers sort as people
/// expect ("Track 2" before "Track 10").
private func isAscending(_ a: String, _ b: String) -> Bool {
    a.localizedStandardCompare(b) == .orderedAscending
}

// MARK: - The queue

/// One place in the queue. Each entry has its own id, so the same song can
/// be queued twice and the two rows reorder and remove independently.
struct MusicQueueEntry: Identifiable, Hashable {
    let id: UUID
    let track: MusicTrack

    /// A fresh entry for `track`.
    init(track: MusicTrack) {
        id = UUID()
        self.track = track
    }
}

/// What a press and hold in the library acts on. A track carries the list it
/// was held in, so Play plays that list from it.
enum MusicQueueTarget: Hashable {
    case artist(MusicArtist)
    case album(MusicAlbum)
    case track(MusicTrack, context: [MusicTrack])

    /// What Add to Queue adds: the artist's or album's songs, or the one song.
    func tracks(in catalog: MusicCatalog) -> [MusicTrack] {
        switch self {
        case .artist(let artist): catalog.tracks(by: artist)
        case .album(let album): catalog.tracks(in: album)
        case .track(let track, _): [track]
        }
    }
}

// MARK: - Shared view constants and labels

/// Bottom room every Music scroll view leaves so its last entry clears the
/// FAB: the FAB's diameter plus an `xl` gap.
@MainActor let musicFabClearance: CGFloat = IMFloatingActionButton.diameter + IMTheme.Spacing.xl

/// A duration as "m:ss", e.g. "3:41".
func musicTimeLabel(seconds: Double) -> String {
    let total = Int(seconds.rounded())
    return String(format: "%d:%02d", total / 60, total % 60)
}

/// A count and its noun, plural past one: "1 song", "9 songs", "3 albums".
func musicCount(_ n: Int, _ noun: String) -> String {
    "\(n) \(noun)\(n == 1 ? "" : "s")"
}

/// A running time in whole minutes, e.g. "11 min".
func musicLengthLabel(seconds: Double) -> String {
    "\(Int((seconds / 60).rounded())) min"
}

// MARK: - Artwork sizes

/// A cover thumbnail's edge in a row: the `IMAvatar` `.md` diameter, the
/// size a list row's leading image takes.
let musicThumbSize: CGFloat = IMAvatar.Size.md.diameter
