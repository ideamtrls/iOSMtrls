import SwiftUI
import AVFoundation
import iOSMtrls

/// The Music scene's data: the value types and the owner's catalog from
/// jmsdnns.com/music, hardcoded — artists, their albums, and each album's
/// songs with the site's own MP3 URLs, which the model streams. An artist's
/// photo and an album's project photo are images on the site; an album's own
/// cover is the art embedded in its MP3s, read over the network. No views
/// and no playback live here.

struct MusicTrack: Identifiable, Hashable {
    let id: String              // the album id, a hyphen, then the slug of the title
    let title: String           // as the site's player lists it
    let artist: String
    let albumID: String
    let trackNumber: Int        // its place in the album, from 1
    let durationSeconds: Double // the MP3's length
    let audioURL: URL?          // the site's MP3, streamed
    let coverURL: URL?          // the album's project photo
}

struct MusicAlbum: Identifiable, Hashable {
    let id: String              // slug of the album title
    let title: String
    let artistID: String        // slug of `artist`
    let artist: String
    let trackIDs: [String]      // in track order
    let coverURL: URL?          // the project photo, shown until the embedded cover is read
    let year: Int               // its year; some are invented to set the artists' order (`musicSiteAlbums`)
}

struct MusicArtist: Identifiable, Hashable {
    let id: String              // slug of the name
    let name: String
    let imageURL: URL?          // their photo from the site, else their first album cover, else nil
    let imageAspectRatio: CGFloat // the image's width over its height; 1 for an album cover
    let albumIDs: [String]      // in album title order
}

struct MusicCatalog: Hashable {
    let artists: [MusicArtist]  // newest album first, by year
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
}

extension MusicCatalog {
    /// Assembles a catalog from albums and their tracks, given in any order:
    /// albums A–Z, grouped into artists by the album's artist (grouping
    /// keeps each artist's albums in title order), the artists by their
    /// newest album's year, newest first (a tie goes A–Z), and the tracks in
    /// album then track order. `artistImage` gives each artist's image and
    /// its aspect ratio by the artist's id; an artist it has none for takes
    /// their first album cover, square.
    init(
        albums: [MusicAlbum],
        tracks: [MusicTrack],
        artistImage: (_ artistID: String) -> (url: URL, aspectRatio: CGFloat)?
    ) {
        let albums = albums.sorted { isAscending($0.title, $1.title) }
        let byArtist = Dictionary(grouping: albums, by: \.artistID)
        let newest = byArtist.mapValues { $0.map(\.year).max() ?? 0 }
        let artists = byArtist
            .map { id, albums in
                let image = artistImage(id)
                return MusicArtist(
                    id: id,
                    name: albums[0].artist,
                    imageURL: image?.url ?? albums.first { $0.coverURL != nil }?.coverURL,
                    imageAspectRatio: image?.aspectRatio ?? 1,
                    albumIDs: albums.map(\.id)
                )
            }
            .sorted { a, b in
                let (yearA, yearB) = (newest[a.id] ?? 0, newest[b.id] ?? 0)
                return yearA != yearB ? yearA > yearB : isAscending(a.name, b.name)
            }
        let byID = Dictionary(uniqueKeysWithValues: tracks.map { ($0.id, $0) })
        self.init(
            artists: artists,
            albums: albums,
            tracks: albums.flatMap { $0.trackIDs.compactMap { byID[$0] } }
        )
    }
}

// MARK: - The site's catalog

extension MusicCatalog {
    /// The owner's music from jmsdnns.com/music: every project the page
    /// lists, American Food in the present and six bands in the past, each
    /// album with its songs as the site's players list them. Each artist's
    /// photo is one from their project page, with its aspect ratio, and each
    /// album's `coverURL` is the project page's header image, which shows
    /// until `musicEmbeddedCover(from:)` reads the album's own cover: the
    /// site keeps its cover art inside the MP3s' tags, with no image file of
    /// its own.
    static func site() -> MusicCatalog {
        let built = musicSiteAlbums.map(\.built)
        return MusicCatalog(albums: built.map(\.album), tracks: built.flatMap(\.tracks)) { artistID in
            musicSiteArtistPhotos[artistID].flatMap { photo in
                musicSiteURL(photo.path).map { ($0, photo.aspectRatio) }
            }
        }
    }
}

/// Each artist's photo on the site, by artist id, with its width over its
/// height (from its pixel size), so it shows whole at its own shape.
private let musicSiteArtistPhotos: [String: (path: String, aspectRatio: CGFloat)] = [
    "american-food": ("images/music/projects/amfoo.jpg", 1000 / 500),
    "adventure-capitalists": ("music/projects/a19s/live-pianos.jpg", 1000 / 500),
    "sea-graves": ("music/projects/seagraves/live-collage.jpg", 1000 / 500),
    "medio": ("music/projects/medio/band-dumbo.jpg", 1000 / 500),
    "shipyards": ("images/music/projects/shipyards.jpg", 1000 / 500),
    "first-aid-kit": ("music/projects/first-aid-kit/live-ct-show.jpg", 2000 / 1000),
    "counterfit": ("images/music/projects/counterfit.jpg", 1000 / 451),
]

/// The albums in the site's order: American Food's three EPs (the demos in
/// the journal's "Finished Tracking 3 EPs"), then the past projects' records
/// as each project page lists them. Lengths are whole seconds.
///
/// The years set the artists' order — each artist's newest album, newest
/// first: American Food, Adventure Capitalists, Sea Graves, Medio,
/// Shipyards, First Aid Kit, Counterfit. Adventure Capitalists', Medio's and
/// First Aid Kit's are the site's, and American Food's 2024 is the
/// journal entry's date. Three are invented for the order: Sea Graves'
/// Congratulations 2016 (the site says 2013, which would put it after
/// Medio), Shipyards' A Dream Is A Town 2008, and Counterfit's On The
/// Downside 2000 (the site dates neither).
private let musicSiteAlbums: [MusicSiteAlbum] = [
    MusicSiteAlbum("Silent Artillery Of Time", by: "American Food", year: 2024, cover: "images/music/projects/amfoo.jpg", songs: [
        ("Cant Sleep Crew", 375, "audio/American%20Food/Silent%20Artillery%20of%20Time/01%20Cant%20Sleep%20Crew.mp3"),
        ("Sigh Lens", 332, "audio/American%20Food/Silent%20Artillery%20of%20Time/02%20Sigh%20Lens.mp3"),
        ("Fade To Wack", 219, "audio/American%20Food/Silent%20Artillery%20of%20Time/03%20Fade%20To%20Wack.mp3"),
    ]),
    MusicSiteAlbum("Internet On The TV", by: "American Food", year: 2024, cover: "images/music/projects/amfoo.jpg", songs: [
        ("Wanna Be A Cat", 129, "audio/American%20Food/Internet%20On%20The%20TV/01%20Wanna%20Be%20A%20Cat.mp3"),
        ("My Take On Take On Me", 232, "audio/American%20Food/Internet%20On%20The%20TV/02%20My%20Take%20On%20Take%20On%20Me.mp3"),
        ("Cane Spiders (misspoke)", 525, "audio/American%20Food/Internet%20On%20The%20TV/03%20Cane%20Spiders%20%28misspoke%29.mp3"),
    ]),
    MusicSiteAlbum("Street Fight", by: "American Food", year: 2024, cover: "images/music/projects/amfoo.jpg", songs: [
        ("Cognitive Bosses", 200, "audio/American%20Food/Street%20Fight/01%20Cognitive%20Bosses.mp3"),
        ("You See Revolution", 285, "audio/American%20Food/Street%20Fight/02%20You%20See%20Revolution.mp3"),
        ("Never Forget pt Deux", 184, "audio/American%20Food/Street%20Fight/03%20Never%20Forget%20pt%20Deux.mp3"),
    ]),
    MusicSiteAlbum("Unicore", by: "Adventure Capitalists", year: 2018, cover: "images/music/projects/adcap.jpg", songs: [
        ("Founder Not Found", 141, "audio/Adventure%20Capitalists/Unicore/01%20Founder%20Not%20Found.mp3"),
        ("Startup Douchebag", 141, "audio/Adventure%20Capitalists/Unicore/02%20Startup%20Douchebag.mp3"),
        ("Alone On Demo Day", 291, "audio/Adventure%20Capitalists/Unicore/03%20Alone%20On%20Demo%20Day.mp3"),
        ("You Can Take It Away", 245, "audio/Adventure%20Capitalists/Unicore/04%20You%20Can%20Take%20It%20Away.mp3"),
        ("Moving Mt Fuji", 290, "audio/Adventure%20Capitalists/Unicore/05%20Moving%20Mt%20Fuji.mp3"),
        ("Raise Another Round", 170, "audio/Adventure%20Capitalists/Unicore/06%20Raise%20Another%20Round.mp3"),
    ]),
    MusicSiteAlbum("MVP", by: "Adventure Capitalists", year: 2015, cover: "images/music/projects/adcap.jpg", songs: [
        ("I'm Not Sick", 215, "audio/Adventure%20Capitalists/MVP/01%20I%27m%20Not%20Sick.mp3"),
        ("WFH", 175, "audio/Adventure%20Capitalists/MVP/02%20WFH.mp3"),
        ("Prosecuted", 167, "audio/Adventure%20Capitalists/MVP/03%20Prosecuted.mp3"),
        ("No Spoilers Allowed", 136, "audio/Adventure%20Capitalists/MVP/04%20No%20Spoilers%20Allowed.mp3"),
        ("Someone on the Internet (is wrong)", 166, "audio/Adventure%20Capitalists/MVP/05%20Someone%20on%20the%20Internet%20%28is%20wrong%29.mp3"),
        ("Heartbleed", 178, "audio/Adventure%20Capitalists/MVP/06%20Heartbleed.mp3"),
    ]),
    MusicSiteAlbum("No Spoilers Allowed", by: "Adventure Capitalists", year: 2013, cover: "images/music/projects/adcap.jpg", songs: [
        ("No Spoilers Allowed", 136, "audio/Adventure%20Capitalists/No%20Spoilers%20Allowed/No%20Spoilers%20Allowed.mp3"),
    ]),
    MusicSiteAlbum("Congratulations", by: "Sea Graves", year: 2016, cover: "images/music/projects/seagraves.jpg", songs: [
        ("Movement", 261, "audio/Sea%20Graves/Congratulations/01%20Movement.mp3"),
        ("Bad Decisions", 284, "audio/Sea%20Graves/Congratulations/02%20Bad%20Decisions.mp3"),
        ("Saw Yr Ghost", 228, "audio/Sea%20Graves/Congratulations/03%20Saw%20Yr%20Ghost.mp3"),
        ("Winter Hearts", 252, "audio/Sea%20Graves/Congratulations/04%20Winter%20Hearts.mp3"),
        ("Small Step", 216, "audio/Sea%20Graves/Congratulations/05%20Small%20Step.mp3"),
        ("Don't Try", 187, "audio/Sea%20Graves/Congratulations/06%20Don%27t%20Try.mp3"),
    ]),
    MusicSiteAlbum("Live @ Pianos 07.11.15", by: "Medio", year: 2015, cover: "images/music/projects/medio.jpg", songs: [
        ("SCLD", 260, "audio/Medio/Live%2007.11.15/02%20SCLD.mp3"),
        ("Shot Down", 242, "audio/Medio/Live%2007.11.15/03%20Shot%20Down.mp3"),
        ("Just Watch Me", 138, "audio/Medio/Live%2007.11.15/04%20Just%20Watch%20Me.mp3"),
        ("Werewulfgang", 265, "audio/Medio/Live%2007.11.15/05%20Werewulfgang.mp3"),
        ("Shout", 216, "audio/Medio/Live%2007.11.15/06%20Shout.mp3"),
        ("PSA", 199, "audio/Medio/Live%2007.11.15/07%20PSA.mp3"),
        ("Roku", 205, "audio/Medio/Live%2007.11.15/08%20Roku.mp3"),
    ]),
    MusicSiteAlbum("A Dream Is A Town", by: "Shipyards", year: 2008, cover: "images/music/projects/shipyards.jpg", songs: [
        ("Black And White", 249, "audio/Shipyards/A%20Dream%20Is%20A%20Town/01%20Black%20And%20White.mp3"),
        ("Eyes In Front", 207, "audio/Shipyards/A%20Dream%20Is%20A%20Town/02%20Eyes%20In%20Front.mp3"),
        ("Headfirst Dive", 207, "audio/Shipyards/A%20Dream%20Is%20A%20Town/03%20Headfirst%20Dive.mp3"),
        ("Nighty Night", 251, "audio/Shipyards/A%20Dream%20Is%20A%20Town/04%20Nighty%20Night.mp3"),
        ("Midnight Waltz", 410, "audio/Shipyards/A%20Dream%20Is%20A%20Town/05%20Midnight%20Waltz.mp3"),
    ]),
    MusicSiteAlbum("One Offs", by: "First Aid Kit", year: 2005, cover: "images/music/projects/first-aid-kit.jpg", songs: [
        ("Ships", 320, "audio/First%20Aid%20Kit/Ships%20and%20One%20Offs/01%20Ships.mp3"),
        ("One Offs", 259, "audio/First%20Aid%20Kit/Ships%20and%20One%20Offs/02%20One%20Offs.mp3"),
    ]),
    MusicSiteAlbum("Forgot ID", by: "First Aid Kit", year: 2003, cover: "images/music/projects/first-aid-kit.jpg", songs: [
        ("Living or Lively", 307, "audio/First%20Aid%20Kit/Forgot%20ID/01%20Living%20or%20Lively.mp3"),
        ("Sidewalk Antics", 249, "audio/First%20Aid%20Kit/Forgot%20ID/02%20Sidewalk%20Antics.mp3"),
        ("Return Retire", 275, "audio/First%20Aid%20Kit/Forgot%20ID/03%20Return%20Retire.mp3"),
    ]),
    MusicSiteAlbum("Frights And Shivers", by: "First Aid Kit", year: 2002, cover: "images/music/projects/first-aid-kit.jpg", songs: [
        ("The Unpaid", 220, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/01%20The%20Unpaid.mp3"),
        ("In Thread we Trust", 200, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/02%20In%20Thread%20we%20Trust.mp3"),
        ("Contingency Plan", 222, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/03%20Contingency%20Plan.mp3"),
        ("Cinematic Fix", 205, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/04%20Cinematic%20Fix.mp3"),
        ("Well Aware", 298, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/05%20Well%20Aware.mp3"),
        ("Untitled", 121, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/06%20Untitled.mp3"),
        ("Planting Inches", 241, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/07%20Planting%20Inches.mp3"),
        ("Here in the Electric Socket", 182, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/08%20Here%20in%20the%20Electric%20Socket.mp3"),
        ("Frights and Shivers", 223, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/09%20Frights%20and%20Shivers.mp3"),
        ("Wet Postered Walls", 333, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/10%20Wet%20Postered%20Walls.mp3"),
        ("Driver Passenger", 343, "audio/First%20Aid%20Kit/Frights%20+%20Shivers/11%20Driver%20Passenger.mp3"),
    ]),
    MusicSiteAlbum("On The Downside", by: "Counterfit", year: 2000, cover: "images/music/projects/counterfit.jpg", songs: [
        ("Regarding Regret", 204, "audio/Counterfit/On%20The%20Downside/01%20Regarding%20Regret.mp3"),
        ("Further On", 345, "audio/Counterfit/On%20The%20Downside/02%20Further%20On.mp3"),
        ("In Between The Black And White...", 196, "audio/Counterfit/On%20The%20Downside/03%20In%20Between%20The%20Black%20And%20White....mp3"),
        ("Shatter Proof", 235, "audio/Counterfit/On%20The%20Downside/04%20Shatter%20Proof.mp3"),
        ("Completely Incomplete", 235, "audio/Counterfit/On%20The%20Downside/05%20Completely%20Incomplete.mp3"),
    ]),
]

/// One album as the site lists it: its title, its artist, its year, its
/// cover's path on the site, and its songs' titles, lengths and MP3 paths in
/// track order.
private struct MusicSiteAlbum {
    let title: String
    let artist: String
    let year: Int
    let cover: String
    let songs: [(title: String, seconds: Int, audio: String)]

    init(
        _ title: String,
        by artist: String,
        year: Int,
        cover: String,
        songs: [(title: String, seconds: Int, audio: String)]
    ) {
        self.title = title
        self.artist = artist
        self.year = year
        self.cover = cover
        self.songs = songs
    }

    /// The album and its tracks. A track's id leads with the album's, so a
    /// song on two records ("No Spoilers Allowed") keeps two ids.
    var built: (album: MusicAlbum, tracks: [MusicTrack]) {
        let albumID = musicSlug(title)
        let coverURL = musicSiteURL(cover)
        let tracks = songs.enumerated().map { index, song in
            MusicTrack(
                id: "\(albumID)-\(musicSlug(song.title))",
                title: song.title,
                artist: artist,
                albumID: albumID,
                trackNumber: index + 1,
                durationSeconds: Double(song.seconds),
                audioURL: musicSiteURL(song.audio),
                coverURL: coverURL
            )
        }
        let album = MusicAlbum(
            id: albumID,
            title: title,
            artistID: musicSlug(artist),
            artist: artist,
            trackIDs: tracks.map(\.id),
            coverURL: coverURL,
            year: year
        )
        return (album, tracks)
    }
}

/// The cover art embedded in the MP3 at `url`, read from its tags over the
/// network, or nil when it can't be read. Covers over 1200 px are scaled
/// down to that, which the largest art card at @3x still fills.
func musicEmbeddedCover(from url: URL) async -> UIImage? {
    let asset = AVURLAsset(url: url)
    guard let metadata = try? await asset.load(.commonMetadata),
          let artwork = AVMetadataItem.metadataItems(
              from: metadata, filteredByIdentifier: .commonIdentifierArtwork).first,
          let data = try? await artwork.load(.dataValue),
          let image = UIImage(data: data)
    else { return nil }
    let longest = max(image.size.width, image.size.height)
    guard longest > 1200 else { return await image.byPreparingForDisplay() ?? image }
    let scale = 1200 / longest
    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
    return await image.byPreparingThumbnail(ofSize: size) ?? image
}

/// A file on the owner's site by its path, percent-encoded the way the
/// site's own pages link it, so `URL(string:)` parses the spaces,
/// apostrophes and parentheses.
private func musicSiteURL(_ path: String) -> URL? {
    URL(string: "https://jmsdnns.com/\(path)")
}

// MARK: - Ids and order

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
