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
            return musicStressArtistArt[id].flatMap(musicStressArt)
        }
    }
}

// MARK: - The albums

/// The made-up artists' photos, as picsum seeds by artist id.
private let musicStressArtistArt: [String: String] = [
    "harbor-lights-collective": "night43",
    "moth-neon": "moth-neon",
    "the-quiet-mondays": "myrtle",
]

/// Harbor Lights Collective: 2 albums, 21 songs. Moth & Neon: 4 albums, 38
/// songs. The Quiet Mondays: 1 album, 11 songs. American Food: Unfack The
/// World, 15 songs, with the mock's titles and lengths. Each cover is a
/// picsum seed.
private let musicStressAlbums: [MusicStressAlbum] = [
    MusicStressAlbum(artist: "Harbor Lights Collective", title: "Tidewater", art: "eclipse", generated: 11),
    MusicStressAlbum(artist: "Harbor Lights Collective", title: "Signal Fires", art: "arbor", generated: 10),
    MusicStressAlbum(artist: "Moth & Neon", title: "Porch Light", art: "charcoal", generated: 10),
    MusicStressAlbum(artist: "Moth & Neon", title: "Wings at the Window", art: "wings-at-the-window", generated: 9),
    MusicStressAlbum(artist: "Moth & Neon", title: "After Hours Glow", art: "rubber", generated: 10),
    MusicStressAlbum(artist: "Moth & Neon", title: "Paper Lanterns", art: "dahlia", generated: 9),
    MusicStressAlbum(artist: "The Quiet Mondays", title: "Slow Start", art: "oxblood", generated: 11),
    MusicStressAlbum(artist: "American Food", title: "Unfack The World", art: "dune", songs: [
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

/// One made-up album: its artist, its title, its cover's picsum seed, and
/// its songs' titles and lengths in seconds.
private struct MusicStressAlbum {
    let artist: String
    let title: String
    let art: String
    let songs: [(title: String, seconds: Double)]

    /// Songs with their lengths as minutes and seconds.
    init(artist: String, title: String, art: String, songs: [(String, Int, Int)]) {
        self.artist = artist
        self.title = title
        self.art = art
        self.songs = songs.map { ($0.0, Double($0.1 * 60 + $0.2)) }
    }

    /// `count` songs titled "Song 1", "Song 2", …, each between 2:30 and
    /// 4:59 long.
    init(artist: String, title: String, art: String, generated count: Int) {
        self.artist = artist
        self.title = title
        self.art = art
        songs = (1...count).map { n in ("Song \(n)", Double(150 + n * 47 % 150)) }
    }

    /// The album and its tracks, with ids made the way the scan makes them;
    /// a track's id leads with the album's, so generated titles repeat
    /// safely across albums.
    var built: (album: MusicAlbum, tracks: [MusicTrack]) {
        let albumID = musicSlug(title)
        let cover = musicStressArt(art)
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

/// Art for a made-up artist or album: the picsum photo for `seed`, the same
/// picture every launch. The seeds are dark pictures, so white art text
/// holds 4.5:1 over their backdrops, and over an artist's photo on their
/// page, in light mode as well as dark.
private func musicStressArt(_ seed: String) -> URL? {
    URL(string: "https://picsum.photos/seed/\(seed)/1200")
}

/// Where a made-up song's audio would be: nowhere, so no player loads and
/// the model's simulated clock runs instead.
private let musicStressNoAudio = URL(filePath: "/dev/null/no-audio.mp3")
