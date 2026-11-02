import SwiftUI

// MARK: - Value types

/// What a post is about. Search filters by it, and the post detail and
/// catch-up card show it as a tag. Composed posts have none.
enum SocialTopic: String, CaseIterable, Identifiable, Hashable {
    case engines, bugs, information, chess, space, languages

    var id: Self { self }

    var title: String { rawValue.capitalized }
}

struct SocialUser: Identifiable, Hashable {
    /// The handle without "@", e.g. "countess".
    let id: String
    let name: String
    /// "@countess".
    let handle: String
    let avatarURL: URL?
    let bio: String
    let joined: String
    let location: String
    let website: String
    let followers: Int
    let following: Int
    var isFollowed = false
    var isMuted = false
    var isSelf = false

    /// The follower count, counting you while you follow them.
    var followerCount: Int { followers + (isFollowed ? 1 : 0) }

    var firstName: String { name.split(separator: " ").first.map(String.init) ?? name }
}

struct SocialPost: Identifiable, Hashable {
    let id: UUID
    let authorID: String
    let text: String
    /// `nil` for posts composed in the scene.
    let topic: SocialTopic?
    let imageURL: URL?
    /// What VoiceOver reads for the image.
    let imageDescription: String?
    /// Width over height of the image's frame.
    let imageAspectRatio: CGFloat
    let timestamp: String
    var likes: Int
    var reposts: Int
    var likedByMe: Bool
    var repostedByMe: Bool
    /// Waiting in Catch up; a seen post sits in the feed.
    var isUnseen: Bool

    init(
        authorID: String,
        text: String,
        topic: SocialTopic?,
        imageURL: URL? = nil,
        imageDescription: String? = nil,
        imageAspectRatio: CGFloat = 4 / 3,
        timestamp: String,
        likes: Int,
        reposts: Int,
        likedByMe: Bool = false,
        repostedByMe: Bool = false,
        isUnseen: Bool = false
    ) {
        self.id = UUID()
        self.authorID = authorID
        self.text = text
        self.topic = topic
        self.imageURL = imageURL
        self.imageDescription = imageDescription
        self.imageAspectRatio = imageAspectRatio
        self.timestamp = timestamp
        self.likes = likes
        self.reposts = reposts
        self.likedByMe = likedByMe
        self.repostedByMe = repostedByMe
        self.isUnseen = isUnseen
    }
}

struct SocialReply: Identifiable, Hashable {
    let id = UUID()
    let postID: UUID
    let authorID: String
    let text: String
    let timestamp: String
}

enum SocialNotificationKind: Hashable {
    case like, repost, reply, mention, follow

    var verb: String {
        switch self {
        case .like: "liked your post"
        case .repost: "reposted your post"
        case .reply: "replied to your post"
        case .mention: "mentioned you"
        case .follow: "followed you"
        }
    }

    var systemImage: String {
        switch self {
        case .like: "heart.fill"
        case .repost: "arrow.2.squarepath"
        case .reply: "bubble.left.fill"
        case .mention: "at"
        case .follow: "person.fill.badge.plus"
        }
    }

    /// Listed under Mentions: a reply addresses you as much as a mention.
    var isMention: Bool { self == .reply || self == .mention }
}

struct SocialNotification: Identifiable, Hashable {
    let id = UUID()
    let kind: SocialNotificationKind
    let actorID: String
    /// `nil` for a follow.
    var postID: UUID? = nil
    /// The words that mention or reply to you.
    var snippet: String? = nil
    let timestamp: String
    var isRead: Bool
}

// MARK: - Samples

/// Everything the scene starts with, built once. Posts list Catch up first,
/// oldest to newest, then the feed, newest to oldest.
struct SocialSamples {
    let users: [SocialUser]
    let posts: [SocialPost]
    let replies: [SocialReply]
    let notifications: [SocialNotification]
    /// What pull to refresh adds, one post per pull, in order.
    let refreshPool: [SocialPost]

    static func make() -> SocialSamples {
        // Catch up, oldest first.
        let u1 = SocialPost(
            authorID: "aturing",
            text: "Played my paper chess machine against a friend this afternoon. I was the machine, flipping through the rules by hand for every move. It lost, slowly, and every blunder followed the rules exactly.",
            topic: .chess, timestamp: "58m", likes: 61, reposts: 8, isUnseen: true
        )
        let u2 = SocialPost(
            authorID: "cshannon",
            text: "Draft of the computer chess paper is out. There are about 10¹²⁰ possible games, so a machine can't list them all. It has to choose, the way a player does. @countess saw this coming.",
            topic: .chess, timestamp: "41m", likes: 74, reposts: 19, isUnseen: true
        )
        let u3 = SocialPost(
            authorID: "kjohnson",
            text: "Glenn asked for the numbers again before he'll fly. Running the whole orbit by hand one more time, launch to splashdown.",
            topic: .space, timestamp: "27m", likes: 112, reposts: 31, isUnseen: true
        )
        let u4 = SocialPost(
            authorID: "bliskov",
            text: "CLU has iterators now. Wrote one this morning, and the loop that uses it reads exactly like the loop I meant.",
            topic: .languages, timestamp: "15m", likes: 39, reposts: 6, isUnseen: true
        )
        let u5 = SocialPost(
            authorID: "amazinggrace",
            text: "I was told a computer couldn't understand English. A few years later, FLOW-MATIC was reading it every day, payroll and all.",
            topic: .languages, timestamp: "6m", likes: 23, reposts: 4, isUnseen: true
        )

        // The feed, newest first.
        let l1 = SocialPost(
            authorID: "countess",
            text: "Just shipped a draft of the analytical engine notes. The bit about chess feels right; the bit about poetry needs a rewrite before tomorrow.",
            topic: .engines, timestamp: "2h", likes: 48, reposts: 3
        )
        let l2 = SocialPost(
            authorID: "amazinggrace",
            text: "Found a moth in relay 70 today. The actual bug. Taped it into the logbook so the night shift wouldn't lose its mind looking for the cause. @countess, one for your notes.",
            topic: .bugs,
            imageURL: commons("First_Computer_Bug%2C_1945.jpg", width: 800),
            imageDescription: "The logbook page with the moth taped in",
            timestamp: "3h", likes: 92, reposts: 18
        )
        let l3 = SocialPost(
            authorID: "mhamilton",
            text: "Apollo software stack printed and stacked next to me, taller than my four-year-old. Reviewing the abort routines tonight.",
            topic: .space,
            imageURL: commons("Margaret_Hamilton_-_restoration.jpg", width: 800),
            imageDescription: "Margaret Hamilton beside the printed Apollo code",
            imageAspectRatio: 4 / 5,
            timestamp: "5h", likes: 31, reposts: 4
        )
        let l4 = SocialPost(
            authorID: "cshannon",
            text: "Juggling on the unicycle again in the hallway. Useful for thinking about information loss — every dropped pin is a bit you can't get back.",
            topic: .information, timestamp: "7h", likes: 167, reposts: 14
        )
        let l5 = SocialPost(
            authorID: "dknuth",
            text: "Mailed another batch of $2.56 reward checks this morning, one hexadecimal dollar for each error found in my books. Most get framed instead of cashed.",
            topic: .bugs, timestamp: "9h", likes: 203, reposts: 25
        )
        let l6 = SocialPost(
            authorID: "aturing",
            text: "The question \"can machines think?\" is meaningless without first defining what we mean by thinking. Spent the afternoon on a more tractable replacement.",
            topic: .information, timestamp: "12h", likes: 134, reposts: 22
        )
        let l7 = SocialPost(
            authorID: "dmr",
            text: "Spent the morning convincing a colleague that void* is not an admission of defeat. It's a contract that says: I'll know the type at the boundary.",
            topic: .languages, timestamp: "1d", likes: 64, reposts: 7
        )
        let l8 = SocialPost(
            authorID: "jvn",
            text: "Stored-program architecture sketch on the back of a napkin at lunch. The whole thing fits on one page if you don't draw the bus.",
            topic: .engines, timestamp: "1d", likes: 210, reposts: 41
        )
        let l9 = SocialPost(
            authorID: "kjohnson",
            text: "Recomputed the Mercury trajectory by hand to double-check the IBM. Numbers agreed. Glenn says he won't fly unless I confirm.",
            topic: .space, timestamp: "2d", likes: 88, reposts: 27
        )
        let l10 = SocialPost(
            authorID: "dmr",
            text: "Late night at the PDP-11 with Ken again. The Teletype is slow; the ideas aren't. The system gets a little bigger every night.",
            topic: .engines, timestamp: "2d", likes: 97, reposts: 12
        )
        let l11 = SocialPost(
            authorID: "bliskov",
            text: "If S is a subtype of T, anywhere a T is expected an S should work without surprises. Re-derived the principle on the whiteboard with the seminar group today.",
            topic: .languages, timestamp: "3d", likes: 76, reposts: 9
        )
        let l12 = SocialPost(
            authorID: "countess",
            text: "Note G is finished: the full table of operations for the Engine to compute the Bernoulli numbers. Mr. Babbage thinks my notes run longer than the paper they annotate. They do.",
            topic: .engines, timestamp: "4d", likes: 156, reposts: 21
        )
        let l13 = SocialPost(
            authorID: "dknuth",
            text: "Premature optimization is still the root of all evil — but mature optimization, after profiling, is the only path to a fast inner loop.",
            topic: .languages, timestamp: "5d", likes: 245, reposts: 36
        )

        let turingOnAda = SocialReply(
            postID: l1.id, authorID: "aturing",
            text: "Keen to read the chess section. Machines playing games is the right wedge.", timestamp: "1h"
        )
        let jvnOnNoteG = SocialReply(
            postID: l12.id, authorID: "jvn",
            text: "A program is exactly as long as it is. Keep the table; it's the proof.", timestamp: "2d"
        )
        let replies = [
            SocialReply(postID: u2.id, authorID: "aturing",
                        text: "Mine only looks two moves ahead and still loses. Choosing is the hard part.", timestamp: "30m"),
            SocialReply(postID: u2.id, authorID: "countess",
                        text: "I only said the Engine might play chess. I never promised it would play well.", timestamp: "22m"),
            SocialReply(postID: u3.id, authorID: "mhamilton",
                        text: "Numbers you'd sign your name to. That's the only kind worth flying on.", timestamp: "12m"),
            SocialReply(postID: l1.id, authorID: "amazinggrace",
                        text: "Ship the chess bit. The poetry will follow — it always does.", timestamp: "1h"),
            turingOnAda,
            SocialReply(postID: l1.id, authorID: "mhamilton",
                        text: "Draft now, rewrite at altitude. Works for software too.", timestamp: "30m"),
            SocialReply(postID: l2.id, authorID: "countess",
                        text: "First actual bug. The logbook entry will outlive us all.", timestamp: "2h"),
            SocialReply(postID: l2.id, authorID: "dknuth",
                        text: "Filed under: literal debugging.", timestamp: "1h"),
            SocialReply(postID: l4.id, authorID: "jvn",
                        text: "Channel capacity of a hallway juggler — there's a paper in that.", timestamp: "6h"),
            SocialReply(postID: l4.id, authorID: "kjohnson",
                        text: "The dropped pins are recoverable if you model the bounce.", timestamp: "5h"),
            SocialReply(postID: l6.id, authorID: "cshannon",
                        text: "Define the game, then play it. Imitation seems tractable.", timestamp: "10h"),
            SocialReply(postID: l6.id, authorID: "bliskov",
                        text: "Behavioral definitions beat introspective ones every time.", timestamp: "9h"),
            SocialReply(postID: l8.id, authorID: "dmr",
                        text: "One page, no bus. Sounds like a spec I'd actually read.", timestamp: "20h"),
            jvnOnNoteG,
            SocialReply(postID: l13.id, authorID: "amazinggrace",
                        text: "Profile first. A nanosecond saved in the wrong loop is still wasted.", timestamp: "4d")
        ]

        let notifications = [
            SocialNotification(kind: .like, actorID: "amazinggrace", postID: l1.id,
                               timestamp: "12m", isRead: false),
            SocialNotification(kind: .mention, actorID: "cshannon", postID: u2.id, snippet: u2.text,
                               timestamp: "41m", isRead: false),
            SocialNotification(kind: .reply, actorID: "aturing", postID: l1.id, snippet: turingOnAda.text,
                               timestamp: "1h", isRead: false),
            SocialNotification(kind: .follow, actorID: "kjohnson",
                               timestamp: "2h", isRead: false),
            SocialNotification(kind: .repost, actorID: "mhamilton", postID: l12.id,
                               timestamp: "3h", isRead: true),
            SocialNotification(kind: .mention, actorID: "amazinggrace", postID: l2.id, snippet: l2.text,
                               timestamp: "3h", isRead: true),
            SocialNotification(kind: .like, actorID: "dknuth", postID: l12.id,
                               timestamp: "1d", isRead: true),
            SocialNotification(kind: .follow, actorID: "bliskov",
                               timestamp: "1d", isRead: true),
            SocialNotification(kind: .reply, actorID: "jvn", postID: l12.id, snippet: jvnOnNoteG.text,
                               timestamp: "2d", isRead: true),
            SocialNotification(kind: .like, actorID: "dmr", postID: l12.id,
                               timestamp: "3d", isRead: true)
        ]

        let refreshPool = [
            SocialPost(authorID: "amazinggrace",
                       text: "A compiler should let you say it in English and argue about the semicolons later.",
                       topic: .languages, timestamp: "now", likes: 0, reposts: 0),
            SocialPost(authorID: "dknuth",
                       text: "Programs are meant to be read by humans and only incidentally for computers to execute. Drafting chapter notes.",
                       topic: .languages, timestamp: "now", likes: 0, reposts: 0),
            SocialPost(authorID: "cshannon",
                       text: "Built a mechanical mouse that learns the maze. It cheats — it remembers.",
                       topic: .information, timestamp: "now", likes: 0, reposts: 0)
        ]

        return SocialSamples(
            users: users,
            posts: [u1, u2, u3, u4, u5, l1, l2, l3, l4, l5, l6, l7, l8, l9, l10, l11, l12, l13],
            replies: replies,
            notifications: notifications,
            refreshPool: refreshPool
        )
    }

    /// A Wikimedia Commons file by its percent-encoded name, so `URL(string:)`
    /// parses commas and parentheses. `Special:FilePath` resolves to the
    /// current file, and `width` thumbnails it.
    private static func commons(_ file: String, width: Int = 320) -> URL? {
        URL(string: "https://commons.wikimedia.org/wiki/Special:FilePath/\(file)?width=\(width)")
    }

    private static let users: [SocialUser] = [
        SocialUser(id: "countess", name: "Ada Lovelace", handle: "@countess",
                   avatarURL: commons("Ada_Lovelace_daguerreotype_by_Antoine_Claudet_1843_-_cropped.png"),
                   bio: "Notes on analytical engines. Poetry on weekends.",
                   joined: "March 1836", location: "London", website: "analyticalengine.io",
                   followers: 842, following: 121, isSelf: true),
        SocialUser(id: "amazinggrace", name: "Grace Hopper", handle: "@amazinggrace",
                   avatarURL: commons("Commodore_Grace_M._Hopper%2C_USN_%28covered%29_head_and_shoulders_crop.jpg"),
                   bio: "Compilers, nanoseconds, and the occasional moth.",
                   joined: "December 1943", location: "Arlington, VA", website: "cobol.dev",
                   followers: 1893, following: 77),
        SocialUser(id: "cshannon", name: "Claude Shannon", handle: "@cshannon",
                   avatarURL: commons("C.E._Shannon._Tekniska_museet_43069_%282x3_crop%29.jpg"),
                   bio: "Information, juggling, unicycles. Mostly entropy.",
                   joined: "July 1948", location: "Murray Hill, NJ", website: "bell-labs.example",
                   followers: 2048, following: 64),
        SocialUser(id: "aturing", name: "Alan Turing", handle: "@aturing",
                   avatarURL: commons("Alan_turing_header.jpg"),
                   bio: "Machines, morphogenesis, marathon running.",
                   joined: "June 1936", location: "Bletchley", website: "halting.example",
                   followers: 3141, following: 89),
        SocialUser(id: "mhamilton", name: "Margaret Hamilton", handle: "@mhamilton",
                   avatarURL: commons("Margaret_Hamilton_1995.jpg"),
                   bio: "Software engineering — I named it.",
                   joined: "August 1961", location: "Cambridge, MA", website: "apollo11.example",
                   followers: 1969, following: 102),
        SocialUser(id: "kjohnson", name: "Katherine Johnson", handle: "@kjohnson",
                   avatarURL: commons("Katherine_Johnson_1983.jpg"),
                   bio: "Orbital mechanics by hand. Check my numbers.",
                   joined: "June 1953", location: "Hampton, VA", website: "friendship7.example",
                   followers: 1620, following: 58),
        SocialUser(id: "jvn", name: "John von Neumann", handle: "@jvn",
                   avatarURL: commons("JohnvonNeumann-LosAlamos.gif"),
                   bio: "Architecture sketches on napkins.",
                   joined: "June 1945", location: "Princeton, NJ", website: "edvac.example",
                   followers: 2718, following: 33),
        SocialUser(id: "bliskov", name: "Barbara Liskov", handle: "@bliskov",
                   avatarURL: commons("Barbara_Liskov_MIT_computer_scientist_2010.jpg"),
                   bio: "Substitution without surprises.",
                   joined: "September 1968", location: "Cambridge, MA", website: "clu.example",
                   followers: 1407, following: 95),
        SocialUser(id: "dknuth", name: "Donald Knuth", handle: "@dknuth",
                   avatarURL: commons("Donald_Ervin_Knuth_%28cropped%29.jpg"),
                   bio: "TAOCP volume 4 is coming along nicely.",
                   joined: "January 1962", location: "Stanford, CA", website: "tex.example",
                   followers: 4096, following: 1),
        SocialUser(id: "dmr", name: "Dennis Ritchie", handle: "@dmr",
                   avatarURL: commons("Dennis_Ritchie_2011.jpg"),
                   bio: "hello, world",
                   joined: "1969", location: "Murray Hill, NJ", website: "unix.example",
                   followers: 2501, following: 42)
    ]
}
