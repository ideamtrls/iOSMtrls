import SwiftUI
import Observation
import iOSMtrls

// MARK: - Data types

struct SocialUser: Identifiable, Hashable {
    let id: String          // handle without "@", e.g. "countess"
    let name: String
    let handle: String      // "@countess"
    let initials: String
    let avatarURL: URL?
    let bio: String
    let joined: String
    let location: String
    let link: String
    let followers: Int
    let following: Int
    var isFollowed: Bool = false
    var isMuted: Bool = false
    var isSelf: Bool = false
}

struct SocialPost: Identifiable, Hashable {
    let id = UUID()
    let authorID: String
    let text: String
    var imageURL: URL? = nil
    let timestamp: String
    var likes: Int
    var reposts: Int
    var likedByMe: Bool = false
    var repostedByMe: Bool = false
}

struct SocialReply: Identifiable, Hashable {
    let id = UUID()
    let postID: UUID
    let authorID: String
    let text: String
    let timestamp: String
}

enum SocialNotificationKind: Hashable {
    case like, repost, reply, follow

    var verb: String {
        switch self {
        case .like: "liked your post"
        case .repost: "reposted your post"
        case .reply: "replied to your post"
        case .follow: "followed you"
        }
    }

    var systemImage: String {
        switch self {
        case .like: "heart.fill"
        case .repost: "arrow.2.squarepath"
        case .reply: "bubble.left.fill"
        case .follow: "person.fill.badge.plus"
        }
    }
}

struct SocialNotification: Identifiable, Hashable {
    let id = UUID()
    let kind: SocialNotificationKind
    let actorID: String
    var postID: UUID? = nil
    let timestamp: String
    var isRead: Bool
}

enum SocialView: Hashable {
    case feed, alerts
}

/// A pushed panel in the Social scene's navigation stack. Scene-local; drives
/// `NavigationStack(path:)` via `SocialModel.path`.
enum SocialRoute: Hashable {
    /// The post-detail panel, keyed by the post's id.
    case postDetail(UUID)
    /// A user's profile panel, keyed by the user's id.
    case profile(String)
}

// MARK: - Model

@MainActor @Observable
final class SocialModel {
    // Data
    var users: [SocialUser]
    var posts: [SocialPost]
    var replies: [SocialReply]
    var notifications: [SocialNotification]

    // Navigation
    var currentView: SocialView = .feed
    /// Native navigation stack of pushed panels (post detail, profile). Owned by
    /// the model so its semantic methods drive pushes; bound to the scene's
    /// `NavigationStack(path:)`.
    var path: [SocialRoute] = []
    var postMenuID: UUID? = nil
    var composing: Bool = false
    /// When non-nil, the compose sheet is in reply mode and targets this post.
    var replyTargetID: UUID? = nil
    var searching: Bool = false
    var searchQuery: String = ""

    // Lifecycle
    var isLoading: Bool = true
    private var hasLoaded: Bool = false
    private var refreshIndex: Int = 0

    // Feedback
    var toast: IMToast.Item? = nil
    var banner: IMBanner.Item? = nil
    var alert: IMAlert.Item? = nil

    init() {
        let posts = Self.seedPosts
        self.users = Self.seedUsers
        self.posts = posts
        self.replies = Self.seedReplies(posts: posts)
        self.notifications = Self.seedNotifications(posts: posts)
    }

    // MARK: Lookups

    private static let unknownUser = SocialUser(
        id: "unknown", name: "Unknown", handle: "@unknown", initials: "?",
        avatarURL: nil, bio: "", joined: "", location: "", link: "",
        followers: 0, following: 0
    )

    func user(_ id: String) -> SocialUser {
        users.first { $0.id == id } ?? Self.unknownUser
    }

    var selfUser: SocialUser {
        users.first { $0.isSelf } ?? Self.unknownUser
    }

    var visibleFeed: [SocialPost] {
        posts.filter { !user($0.authorID).isMuted }
    }

    var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    var postMenuPost: SocialPost? {
        postMenuID.flatMap { id in posts.first { $0.id == id } }
    }

    func replies(for postID: UUID) -> [SocialReply] {
        replies.filter { $0.postID == postID }
    }

    func replyCount(for postID: UUID) -> Int {
        replies(for: postID).count
    }

    func posts(by userID: String) -> [SocialPost] {
        posts.filter { $0.authorID == userID }
    }

    /// Posts whose text, author name, or handle contains the trimmed query
    /// (case-insensitive). An empty query returns nothing.
    var searchResults: [SocialPost] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        return posts.filter { post in
            let author = user(post.authorID)
            return post.text.lowercased().contains(q)
                || author.name.lowercased().contains(q)
                || author.handle.lowercased().contains(q)
        }
    }

    // MARK: Private mutation helpers

    private func withPost(_ id: UUID, _ body: (inout SocialPost) -> Void) {
        guard let i = posts.firstIndex(where: { $0.id == id }) else { return }
        body(&posts[i])
    }

    private func withUser(_ id: String, _ body: (inout SocialUser) -> Void) {
        guard let i = users.firstIndex(where: { $0.id == id }) else { return }
        body(&users[i])
    }

    // MARK: Navigation

    /// Pushes the post-detail panel for `postID`.
    func openPost(_ postID: UUID) {
        path.append(.postDetail(postID))
    }

    /// Pushes the profile panel for `userID`.
    func openProfile(_ userID: String) {
        path.append(.profile(userID))
    }

    // MARK: Lifecycle

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        try? await Task.sleep(for: .milliseconds(1200))
        isLoading = false
    }

    func refresh() async {
        try? await Task.sleep(for: .seconds(1))
        let pool = Self.refreshPool
        guard !pool.isEmpty else { return }
        let entry = pool[refreshIndex % pool.count]
        refreshIndex += 1
        posts.insert(
            SocialPost(authorID: entry.authorID, text: entry.text, timestamp: "now",
                       likes: 0, reposts: 0),
            at: 0
        )
        toast = IMToast.Item(text: "Feed updated", systemImage: "arrow.clockwise")
    }

    // MARK: Post interactions

    func toggleLike(_ postID: UUID) {
        withPost(postID) { post in
            post.likedByMe.toggle()
            post.likes += post.likedByMe ? 1 : -1
        }
    }

    func toggleRepost(_ postID: UUID) {
        withPost(postID) { post in
            post.repostedByMe.toggle()
            post.reposts += post.repostedByMe ? 1 : -1
        }
    }

    func copyText(of postID: UUID) {
        guard let post = posts.first(where: { $0.id == postID }) else { return }
        UIPasteboard.general.string = post.text
        postMenuID = nil
        toast = IMToast.Item(text: "Copied", systemImage: "doc.on.doc")
    }

    func muteAuthor(of postID: UUID) {
        guard let post = posts.first(where: { $0.id == postID }) else { return }
        let author = user(post.authorID)
        let hidden = posts(by: author.id).count
        withUser(author.id) { $0.isMuted = true }
        postMenuID = nil
        banner = IMBanner.Item(
            title: "Muted \(author.handle)",
            message: "\(hidden) post\(hidden == 1 ? "" : "s") hidden from your feed.",
            style: .info
        )
    }

    func confirmDelete(_ postID: UUID) {
        postMenuID = nil
        alert = IMAlert.Item(
            title: "Delete post?",
            message: "This removes the post from the feed.",
            confirm: IMAlert.Action(label: "Delete", role: .destructive) { [weak self] in
                self?.deletePost(postID)
            },
            cancel: IMAlert.Action(label: "Cancel")
        )
    }

    private func deletePost(_ postID: UUID) {
        posts.removeAll { $0.id == postID }
        replies.removeAll { $0.postID == postID }
        notifications.removeAll { $0.postID == postID }
        // Pop the detail panel if it's showing the post being deleted.
        path.removeAll { $0 == .postDetail(postID) }
        toast = IMToast.Item(text: "Post deleted", systemImage: "trash.fill")
    }

    // MARK: Compose & reply

    func addPost(text: String) {
        posts.insert(
            SocialPost(authorID: selfUser.id, text: text, timestamp: "now",
                       likes: 0, reposts: 0),
            at: 0
        )
        composing = false
        toast = IMToast.Item(text: "Posted", systemImage: "checkmark.circle.fill")
    }

    /// Opens the compose sheet in reply mode, targeting `postID`.
    func beginReply(to postID: UUID) {
        replyTargetID = postID
        composing = true
    }

    func addReply(text: String) {
        // The compose sheet only calls this in reply mode, which always sets
        // `replyTargetID` via `beginReply(to:)`.
        guard let postID = replyTargetID else { return }
        replies.append(
            SocialReply(postID: postID, authorID: selfUser.id, text: text, timestamp: "now")
        )
        composing = false
        replyTargetID = nil
        toast = IMToast.Item(text: "Reply added", systemImage: "bubble.left.fill")
    }

    // MARK: Search

    /// Closes the search sheet and opens the chosen post's detail.
    func openSearchResult(_ postID: UUID) {
        searching = false
        searchQuery = ""
        path = [.postDetail(postID)]
    }

    // MARK: Profile & notifications

    func toggleFollow(_ userID: String) {
        withUser(userID) { $0.isFollowed.toggle() }
        let u = user(userID)
        toast = IMToast.Item(
            text: u.isFollowed ? "Following \(u.handle)" : "Unfollowed \(u.handle)",
            systemImage: u.isFollowed ? "person.fill.checkmark" : "person.fill.xmark"
        )
    }

    func open(_ notification: SocialNotification) {
        if let i = notifications.firstIndex(where: { $0.id == notification.id }) {
            notifications[i].isRead = true
        }
        switch notification.kind {
        case .follow:
            path.append(.profile(notification.actorID))
        case .like, .repost, .reply:
            guard let postID = notification.postID,
                  posts.contains(where: { $0.id == postID }) else { return }
            path.append(.postDetail(postID))
        }
    }
}

// MARK: - Seed data

extension SocialModel {
    /// Wikimedia Commons portrait by file name. The file name must be
    /// percent-encoded already (so `URL(string:)` parses commas/parens);
    /// `Special:FilePath` resolves to the current file and `width` thumbnails it.
    private static func commons(_ file: String) -> URL? {
        URL(string: "https://commons.wikimedia.org/wiki/Special:FilePath/\(file)?width=320")
    }

    private static func picsum(_ seed: String) -> URL? {
        URL(string: "https://picsum.photos/seed/\(seed)/600/600")
    }

    static let seedUsers: [SocialUser] = [
        SocialUser(id: "countess", name: "Ada Lovelace", handle: "@countess", initials: "AL",
                   avatarURL: commons("Ada_Lovelace_daguerreotype_by_Antoine_Claudet_1843_-_cropped.png"),
                   bio: "Notes on analytical engines. Poetry on weekends.",
                   joined: "March 1836", location: "London", link: "analyticalengine.io",
                   followers: 842, following: 121, isSelf: true),
        SocialUser(id: "amazinggrace", name: "Grace Hopper", handle: "@amazinggrace", initials: "GH",
                   avatarURL: commons("Commodore_Grace_M._Hopper%2C_USN_%28covered%29_head_and_shoulders_crop.jpg"),
                   bio: "Compilers, nanoseconds, and the occasional moth.",
                   joined: "December 1943", location: "Arlington, VA", link: "cobol.dev",
                   followers: 1893, following: 77),
        SocialUser(id: "cshannon", name: "Claude Shannon", handle: "@cshannon", initials: "CS",
                   avatarURL: commons("C.E._Shannon._Tekniska_museet_43069_%282x3_crop%29.jpg"),
                   bio: "Information, juggling, unicycles. Mostly entropy.",
                   joined: "July 1948", location: "Murray Hill, NJ", link: "bell-labs.example",
                   followers: 2048, following: 64),
        SocialUser(id: "aturing", name: "Alan Turing", handle: "@aturing", initials: "AT",
                   avatarURL: commons("Alan_turing_header.jpg"),
                   bio: "Machines, morphogenesis, marathon running.",
                   joined: "June 1936", location: "Bletchley", link: "halting.example",
                   followers: 3141, following: 89),
        SocialUser(id: "mhamilton", name: "Margaret Hamilton", handle: "@mhamilton", initials: "MH",
                   avatarURL: commons("Margaret_Hamilton_1995.jpg"),
                   bio: "Software engineering — I named it.",
                   joined: "August 1961", location: "Cambridge, MA", link: "apollo11.example",
                   followers: 1969, following: 102),
        SocialUser(id: "kjohnson", name: "Katherine Johnson", handle: "@kjohnson", initials: "KJ",
                   avatarURL: commons("Katherine_Johnson_1983.jpg"),
                   bio: "Orbital mechanics by hand. Check my numbers.",
                   joined: "June 1953", location: "Hampton, VA", link: "friendship7.example",
                   followers: 1620, following: 58),
        SocialUser(id: "jvn", name: "John von Neumann", handle: "@jvn", initials: "JN",
                   avatarURL: commons("JohnvonNeumann-LosAlamos.gif"),
                   bio: "Architecture sketches on napkins.",
                   joined: "June 1945", location: "Princeton, NJ", link: "edvac.example",
                   followers: 2718, following: 33),
        SocialUser(id: "bliskov", name: "Barbara Liskov", handle: "@bliskov", initials: "BL",
                   avatarURL: commons("Barbara_Liskov_MIT_computer_scientist_2010.jpg"),
                   bio: "Substitution without surprises.",
                   joined: "September 1968", location: "Cambridge, MA", link: "clu.example",
                   followers: 1407, following: 95),
        SocialUser(id: "dknuth", name: "Donald Knuth", handle: "@dknuth", initials: "DK",
                   avatarURL: commons("Donald_Ervin_Knuth_%28cropped%29.jpg"),
                   bio: "TAOCP volume 4 is coming along nicely.",
                   joined: "January 1962", location: "Stanford, CA", link: "tex.example",
                   followers: 4096, following: 1),
        SocialUser(id: "dmr", name: "Dennis Ritchie", handle: "@dmr", initials: "DR",
                   avatarURL: commons("Dennis_Ritchie_2011.jpg"),
                   bio: "hello, world",
                   joined: "1969", location: "Murray Hill, NJ", link: "unix.example",
                   followers: 2501, following: 42)
    ]

    /// Seed order is load-bearing: index 0 is Ada's post — notifications reference it.
    static let seedPosts: [SocialPost] = [
        SocialPost(authorID: "countess",
                   text: "Just shipped a draft of the analytical engine notes. The bit about chess feels right; the bit about poetry needs a rewrite before tomorrow.",
                   timestamp: "2h", likes: 48, reposts: 3),
        SocialPost(authorID: "amazinggrace",
                   text: "Found a moth in relay 70 today. The actual bug. Taped it into the logbook so the night shift wouldn't lose its mind looking for the cause.",
                   imageURL: picsum("iosmtrls-social-moth"),
                   timestamp: "5h", likes: 92, reposts: 18),
        SocialPost(authorID: "cshannon",
                   text: "Juggling on the unicycle again in the hallway. Useful for thinking about information loss — every dropped pin is a bit you can't get back.",
                   timestamp: "8h", likes: 167, reposts: 14),
        SocialPost(authorID: "aturing",
                   text: "The question \"can machines think?\" is meaningless without first defining what we mean by thinking. Spent the afternoon on a more tractable replacement.",
                   timestamp: "1d", likes: 134, reposts: 22),
        SocialPost(authorID: "mhamilton",
                   text: "Apollo software stack printed and stacked next to me, taller than my four-year-old. Reviewing the abort routines tonight.",
                   imageURL: picsum("iosmtrls-social-apollo"),
                   timestamp: "2d", likes: 31, reposts: 4),
        SocialPost(authorID: "kjohnson",
                   text: "Recomputed the Mercury trajectory by hand to double-check the IBM. Numbers agreed. Glenn says he won't fly unless I confirm.",
                   timestamp: "3d", likes: 88, reposts: 27),
        SocialPost(authorID: "jvn",
                   text: "Stored-program architecture sketch on the back of a napkin at lunch. The whole thing fits on one page if you don't draw the bus.",
                   imageURL: picsum("iosmtrls-social-napkin"),
                   timestamp: "4d", likes: 210, reposts: 41),
        SocialPost(authorID: "bliskov",
                   text: "If S is a subtype of T, anywhere a T is expected an S should work without surprises. Re-derived the principle on the whiteboard with the seminar group today.",
                   timestamp: "5d", likes: 76, reposts: 9),
        SocialPost(authorID: "dknuth",
                   text: "Premature optimization is still the root of all evil — but mature optimization, after profiling, is the only path to a fast inner loop.",
                   timestamp: "6d", likes: 245, reposts: 36),
        SocialPost(authorID: "dmr",
                   text: "Spent the morning convincing a colleague that void* is not an admission of defeat. It's a contract that says: I'll know the type at the boundary.",
                   timestamp: "1w", likes: 64, reposts: 7)
    ]

    static func seedReplies(posts: [SocialPost]) -> [SocialReply] {
        [
            // Ada's post (index 0) — 3 replies
            SocialReply(postID: posts[0].id, authorID: "amazinggrace",
                        text: "Ship the chess bit. The poetry will follow — it always does.", timestamp: "1h"),
            SocialReply(postID: posts[0].id, authorID: "aturing",
                        text: "Keen to read the chess section. Machines playing games is the right wedge.", timestamp: "1h"),
            SocialReply(postID: posts[0].id, authorID: "mhamilton",
                        text: "Draft now, rewrite at altitude. Works for software too.", timestamp: "30m"),
            // Grace's moth post (index 1) — 2 replies
            SocialReply(postID: posts[1].id, authorID: "countess",
                        text: "First actual bug. The logbook entry will outlive us all.", timestamp: "4h"),
            SocialReply(postID: posts[1].id, authorID: "dknuth",
                        text: "Filed under: literal debugging.", timestamp: "3h"),
            // Shannon's post (index 2) — 2 replies
            SocialReply(postID: posts[2].id, authorID: "jvn",
                        text: "Channel capacity of a hallway juggler — there's a paper in that.", timestamp: "7h"),
            SocialReply(postID: posts[2].id, authorID: "kjohnson",
                        text: "The dropped pins are recoverable if you model the bounce.", timestamp: "6h"),
            // Turing's post (index 3) — 2 replies
            SocialReply(postID: posts[3].id, authorID: "cshannon",
                        text: "Define the game, then play it. Imitation seems tractable.", timestamp: "20h"),
            SocialReply(postID: posts[3].id, authorID: "bliskov",
                        text: "Behavioral definitions beat introspective ones every time.", timestamp: "18h"),
            // von Neumann's post (index 6) — 1 reply
            SocialReply(postID: posts[6].id, authorID: "dmr",
                        text: "One page, no bus. Sounds like a spec I'd actually read.", timestamp: "3d"),
            // Knuth's post (index 8) — 1 reply
            SocialReply(postID: posts[8].id, authorID: "amazinggrace",
                        text: "Profile first. A nanosecond saved in the wrong loop is still wasted.", timestamp: "5d")
        ]
    }

    static func seedNotifications(posts: [SocialPost]) -> [SocialNotification] {
        let adaPost = posts[0].id
        return [
            SocialNotification(kind: .like, actorID: "amazinggrace", postID: adaPost,
                               timestamp: "1h", isRead: false),
            SocialNotification(kind: .reply, actorID: "aturing", postID: adaPost,
                               timestamp: "1h", isRead: false),
            SocialNotification(kind: .follow, actorID: "cshannon",
                               timestamp: "2h", isRead: false),
            SocialNotification(kind: .repost, actorID: "kjohnson", postID: adaPost,
                               timestamp: "3h", isRead: true),
            SocialNotification(kind: .like, actorID: "dknuth", postID: adaPost,
                               timestamp: "5h", isRead: true),
            SocialNotification(kind: .follow, actorID: "bliskov",
                               timestamp: "1d", isRead: true),
            SocialNotification(kind: .like, actorID: "mhamilton", postID: adaPost,
                               timestamp: "1d", isRead: true),
            SocialNotification(kind: .reply, actorID: "jvn", postID: adaPost,
                               timestamp: "2d", isRead: true)
        ]
    }

    /// Pull-to-refresh draws from this pool, cycling via `refreshIndex`.
    static let refreshPool: [(authorID: String, text: String)] = [
        ("amazinggrace", "A compiler should let you say it in English and argue about the semicolons later."),
        ("dknuth", "Programs are meant to be read by humans and only incidentally for computers to execute. Drafting chapter notes."),
        ("cshannon", "Built a mechanical mouse that learns the maze. It cheats — it remembers.")
    ]
}
