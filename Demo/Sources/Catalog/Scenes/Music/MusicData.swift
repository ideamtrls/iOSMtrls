import SwiftUI
import AVFoundation

/// Data layer for the `NowPlayingScene` player + library. The catalog is built at
/// launch by scanning the bundled `Audio/` directory and reading each MP3's ID3
/// tags — titles, artist, album, track order, durations, and embedded artwork
/// (extracted to the caches directory at runtime). Per-album gradient palettes
/// come from a slug-keyed table with a neutral default for unknown albums. No app
/// logic lives here — this file is pure data plus the value types describing it
/// and the async loader that produces them.

/// Two-stop gradient palette with light/dark variants.
struct MusicPalette: Hashable {
    let light: [Color]   // exactly 2 stops
    let dark: [Color]    // exactly 2 stops
    func gradient(for scheme: ColorScheme) -> LinearGradient {
        LinearGradient(colors: scheme == .dark ? dark : light,
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct MusicTrack: Identifiable, Hashable {
    let id: String              // slug of the filename (lowercased, alphanumerics-and-hyphens)
    let title: String           // ID3 title tag; fallback = filename without extension
    let artist: String
    let albumID: String
    let trackNumber: Int        // ID3 track tag; fallback 0
    let durationSeconds: Double // from the asset
    let audioURL: URL           // the bundled file
    let coverURL: URL?          // extracted-artwork cache file (nil if the file has no art)
}

struct MusicAlbum: Identifiable, Hashable {
    let id: String              // slug of the album title
    let title: String
    let artist: String
    let trackIDs: [String]      // sorted by trackNumber (ties: by title)
    let palette: MusicPalette
    let coverURL: URL?
}

struct MusicCatalog: Hashable {
    let albums: [MusicAlbum]    // sorted by title
    let tracks: [MusicTrack]    // album order: albums[0]'s tracks, then albums[1]'s, …
    var artistName: String      // most common track artist; "Unknown Artist" if empty

    func album(_ id: String) -> MusicAlbum {
        albums.first { $0.id == id } ?? albums[0]
    }

    func track(_ id: String) -> MusicTrack {
        tracks.first { $0.id == id }!
    }

    func tracks(in album: MusicAlbum) -> [MusicTrack] {
        album.trackIDs.compactMap { id in tracks.first { $0.id == id } }
    }

    /// Scans the bundled `Audio/` directory and builds the whole library from the
    /// MP3s' ID3 metadata. Pure I/O — runs off the main actor; callers await it
    /// from a `.task`. A missing directory or zero files yields an empty catalog.
    static func load() async -> MusicCatalog {
        let empty = MusicCatalog(albums: [], tracks: [], artistName: "Unknown Artist")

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

        // Group into albums; each album's cover is its first track's artwork.
        var albums: [MusicAlbum] = []
        var covers: [String: URL] = [:]                 // track/album id → cover file
        for (albumID, group) in Dictionary(grouping: raws, by: \.albumID) {
            let sorted = group.sorted { ($0.trackNumber, $0.title) < ($1.trackNumber, $1.title) }
            var albumCover: URL?
            if let data = sorted.first?.artwork {
                let file = artDir.appendingPathComponent("\(albumID).art")
                if (try? data.write(to: file)) != nil { albumCover = file }
            }
            if let albumCover { for raw in sorted { covers[raw.id] = albumCover } }
            albums.append(MusicAlbum(
                id: albumID,
                title: sorted[0].albumTitle,
                artist: mostCommon(sorted.map(\.artist)) ?? "Unknown Artist",
                trackIDs: sorted.map(\.id),
                palette: palettes[albumID] ?? .neutral,
                coverURL: albumCover
            ))
        }
        albums.sort { $0.title < $1.title }

        // Flatten to a catalog-ordered track list (album order, then track order).
        let byID = Dictionary(uniqueKeysWithValues: raws.map { ($0.id, $0) })
        var tracks: [MusicTrack] = []
        for album in albums {
            for id in album.trackIDs {
                guard let raw = byID[id] else { continue }
                tracks.append(MusicTrack(
                    id: raw.id,
                    title: raw.title,
                    artist: raw.artist,
                    albumID: album.id,
                    trackNumber: raw.trackNumber,
                    durationSeconds: raw.durationSeconds,
                    audioURL: raw.audioURL,
                    coverURL: covers[raw.id]
                ))
            }
        }

        return MusicCatalog(
            albums: albums,
            tracks: tracks,
            artistName: mostCommon(tracks.map(\.artist)) ?? "Unknown Artist"
        )
    }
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
/// "Some Track (live)" → "some-track-live".
private func musicSlug(_ text: String) -> String {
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

// MARK: - Palettes

extension MusicPalette {
    /// Default gradient for albums without a tuned palette (and for the loading /
    /// nil-catalog background).
    static let neutral = MusicPalette(
        light: [Color(red: 0.90, green: 0.90, blue: 0.93), Color(red: 0.82, green: 0.83, blue: 0.89)],
        dark: [Color(red: 0.11, green: 0.11, blue: 0.14), Color(red: 0.07, green: 0.07, blue: 0.10)]
    )
}

/// Tuned light/dark gradients keyed by album slug; unknown albums fall back to
/// `MusicPalette.neutral`.
private let palettes: [String: MusicPalette] = [
    "internet-on-the-tv": MusicPalette(
        light: [Color(red: 0.91, green: 0.86, blue: 0.96), Color(red: 0.84, green: 0.78, blue: 0.96)],
        dark: [Color(red: 0.16, green: 0.10, blue: 0.24), Color(red: 0.10, green: 0.08, blue: 0.18)]
    ),
    "silent-artillery-of-time": MusicPalette(
        light: [Color(red: 0.88, green: 0.90, blue: 0.94), Color(red: 0.78, green: 0.82, blue: 0.91)],
        dark: [Color(red: 0.10, green: 0.11, blue: 0.15), Color(red: 0.07, green: 0.08, blue: 0.11)]
    ),
    "street-fight": MusicPalette(
        light: [Color(red: 0.93, green: 0.87, blue: 0.87), Color(red: 0.80, green: 0.84, blue: 0.93)],
        dark: [Color(red: 0.13, green: 0.08, blue: 0.10), Color(red: 0.07, green: 0.09, blue: 0.16)]
    ),
]

// MARK: - Shared view-state types

/// Standard leading cover-art thumbnail edge for track/album rows — the library
/// rows and the queue sheet's up-next rows.
let musicCoverThumbSize: CGFloat = 40

/// Shared "m:ss" duration label used by the player card, queue rows, and
/// library track rows.
func musicTimeLabel(seconds: Double) -> String {
    let total = Int(seconds.rounded())
    return String(format: "%d:%02d", total / 60, total % 60)
}

/// Which top-level view the scene shows. Root owns it; the FAB grid switches it.
enum MusicView { case player, library }

/// Long-press target for the [Play, Add to Queue] menu. Resolution takes the
/// catalog so tracks come from the loaded library rather than static data.
enum MusicQueueTarget: Identifiable, Hashable {
    case artist                 // the one artist = whole catalog
    case album(MusicAlbum)
    case track(MusicTrack)
    var id: String { switch self { case .artist: "artist"; case .album(let a): "qa-\(a.id)"; case .track(let t): "qt-\(t.id)" } }
    /// Display label. The `.artist` case is a placeholder — the call site resolves
    /// the real name via `catalog.artistName`.
    var label: String { switch self { case .artist: "Artist"; case .album(let a): a.title; case .track(let t): t.title } }
    func tracks(in catalog: MusicCatalog) -> [MusicTrack] {
        switch self {
        case .artist: catalog.tracks
        case .album(let a): catalog.tracks(in: a)
        case .track(let t): [t]
        }
    }
}
