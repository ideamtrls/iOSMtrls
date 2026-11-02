import Foundation

/// A made-up library for checking the Music layouts at a bigger size than
/// the bundled one: three more artists and a 15-song American Food album.
/// The `-musicStressLibrary YES` launch argument, or a preview's
/// `MusicModel(stressLibrary: true)`, adds it to the scanned catalog. Nothing
/// is bundled for it: its art comes from picsum, and its songs have no audio,
/// so the model's simulated clock plays them.

extension MusicCatalog {
    /// This catalog plus the stress library. The artists already here keep
    /// their images; the made-up ones get picsum art.
    func appendingStressLibrary() -> MusicCatalog {
        let built = musicStressAlbums.map(\.built)
        return MusicCatalog(
            albums: albums + built.map(\.album),
            tracks: tracks + built.flatMap(\.tracks)
        ) { id in
            if let existing = artist(id) { return existing.imageURL }
            return musicStressArt(id)
        }
    }
}

// MARK: - The albums

/// Harbor Lights Collective: 2 albums, 21 songs. Moth & Neon: 4 albums, 38
/// songs. The Quiet Mondays: 1 album, 11 songs. American Food: Unfack The
/// World, 15 songs, with the mock's titles and lengths.
private let musicStressAlbums: [MusicStressAlbum] = [
    MusicStressAlbum(artist: "Harbor Lights Collective", title: "Tidewater", generated: 11),
    MusicStressAlbum(artist: "Harbor Lights Collective", title: "Signal Fires", generated: 10),
    MusicStressAlbum(artist: "Moth & Neon", title: "Porch Light", generated: 10),
    MusicStressAlbum(artist: "Moth & Neon", title: "Wings at the Window", generated: 9),
    MusicStressAlbum(artist: "Moth & Neon", title: "After Hours Glow", generated: 10),
    MusicStressAlbum(artist: "Moth & Neon", title: "Paper Lanterns", generated: 9),
    MusicStressAlbum(artist: "The Quiet Mondays", title: "Slow Start", generated: 11),
    MusicStressAlbum(artist: "American Food", title: "Unfack The World", songs: [
        ("Sticker Wall", 3, 12),
        ("Coffee Before Anything", 2, 48),
        ("Unfack The World", 4, 5),
        ("Dial Tone Summer", 3, 31),
        ("Small Hours", 5, 2),
        ("Graffiti Weather", 3, 44),
        ("Two Lanes Home", 2, 59),
        ("Paper Satellites", 4, 20),
        ("Loud Library", 3, 8),
        ("Borrowed Static", 3, 55),
        ("Glass Block Hymn", 6, 12),
        ("Night Bus Choir", 3, 27),
        ("Polite Riot", 2, 41),
        ("Low Battery", 3, 36),
        ("Last Train Out", 7, 18),
    ]),
]

/// One made-up album: its artist, its title, and its songs' titles and
/// lengths in seconds.
private struct MusicStressAlbum {
    let artist: String
    let title: String
    let songs: [(title: String, seconds: Double)]

    /// Songs with their lengths as minutes and seconds.
    init(artist: String, title: String, songs: [(String, Int, Int)]) {
        self.artist = artist
        self.title = title
        self.songs = songs.map { ($0.0, Double($0.1 * 60 + $0.2)) }
    }

    /// `count` songs titled "Song 1", "Song 2", …, each between 2:30 and
    /// 4:59 long.
    init(artist: String, title: String, generated count: Int) {
        self.artist = artist
        self.title = title
        songs = (1...count).map { n in ("Song \(n)", Double(150 + n * 47 % 150)) }
    }

    /// The album and its tracks, with ids made the way the scan makes them;
    /// a track's id leads with the album's, so generated titles repeat
    /// safely across albums.
    var built: (album: MusicAlbum, tracks: [MusicTrack]) {
        let albumID = musicSlug(title)
        let cover = musicStressArt(albumID)
        let tracks = songs.enumerated().map { index, song in
            MusicTrack(
                id: "\(albumID)-\(musicSlug(song.title))",
                title: song.title,
                artist: artist,
                albumID: albumID,
                trackNumber: index + 1,
                durationSeconds: song.seconds,
                audioURL: musicStressNoAudio,
                coverURL: cover
            )
        }
        let album = MusicAlbum(
            id: albumID,
            title: title,
            artistID: musicSlug(artist),
            artist: artist,
            trackIDs: tracks.map(\.id),
            coverURL: cover
        )
        return (album, tracks)
    }
}

/// Art for a made-up artist or album: a picsum photo seeded by its id, so
/// it's the same picture every launch.
private func musicStressArt(_ id: String) -> URL? {
    URL(string: "https://picsum.photos/seed/\(id)/1200")
}

/// Where a made-up song's audio would be: nowhere, so no player loads and
/// the model's simulated clock runs instead.
private let musicStressNoAudio = URL(filePath: "/dev/null/no-audio.mp3")
