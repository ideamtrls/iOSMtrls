import SwiftUI
import Observation
import iOSMtrls

// MARK: - Scene types

/// The two root views, swapped from the FAB.
enum SocialView: Hashable {
    case feed, alerts
}

/// The Alerts view's segments.
enum SocialAlertFilter: Hashable, CaseIterable {
    case all, mentions

    var title: String {
        switch self {
        case .all: "All"
        case .mentions: "Mentions"
        }
    }
}

/// A pushed panel on the scene's `NavigationStack(path:)`.
enum SocialRoute: Hashable {
    /// The post-detail panel, keyed by the post's id.
    case postDetail(UUID)
    /// A user's profile panel, keyed by the user's id.
    case profile(String)
}

/// What the compose sheet writes: a new post, or a reply to a post.
enum SocialComposeMode: Hashable {
    case post
    case reply(UUID)
}

// MARK: - Model

/// The whole Social scene: posts, people, alerts, navigation and every
/// overlay. Each surface reads it and calls its actions.
@MainActor @Observable
final class SocialModel {
    // Data
    private(set) var users: [SocialUser]
    /// Catch up first, oldest to newest, then the feed, newest to oldest.
    private(set) var posts: [SocialPost]
    private(set) var replies: [SocialReply]
    private(set) var notifications: [SocialNotification]
    private(set) var isLoading = true

    // Navigation
    var currentView: SocialView = .feed
    /// The showing view's panels. Each view keeps its own, so it comes back
    /// as it was left.
    var path: [SocialRoute] {
        get { paths[currentView, default: []] }
        set { paths[currentView] = newValue }
    }
    private var paths: [SocialView: [SocialRoute]] = [:]
    var alertFilter: SocialAlertFilter = .all

    // Overlays
    var showingMenu = false
    var postMenuID: UUID?
    var composing = false
    /// Set when the sheet opens and never cleared on dismiss, so the title
    /// holds while the sheet slides away.
    private(set) var composeMode: SocialComposeMode = .post
    var searching = false
    var searchQuery = ""
    var searchTopics: Set<SocialTopic> = []

    // Feedback
    var toast: IMToast.Item?
    var banner: IMBanner.Item?
    var alert: IMAlert.Item?

    private var hasLoaded = false
    private var refreshPool: [SocialPost]
    /// The last person muted, for the banner's undo.
    private var mutedUserID: String?

    init() {
        let samples = SocialSamples.make()
        users = samples.users
        posts = samples.posts
        replies = samples.replies
        notifications = samples.notifications
        refreshPool = samples.refreshPool
    }

    // MARK: Lookups

    private static let unknownUser = SocialUser(
        id: "unknown", name: "Unknown", handle: "@unknown", avatarURL: nil,
        bio: "", joined: "", location: "", website: "", followers: 0, following: 0
    )

    var selfUser: SocialUser {
        users.first { $0.isSelf } ?? Self.unknownUser
    }

    func user(_ id: String) -> SocialUser {
        users.first { $0.id == id } ?? Self.unknownUser
    }

    func post(_ id: UUID) -> SocialPost? {
        posts.first { $0.id == id }
    }

    /// Unseen posts by people you haven't muted, oldest first.
    var catchUp: [SocialPost] {
        posts.filter { $0.isUnseen && !isMuted($0.authorID) }
    }

    /// Seen posts by people you haven't muted, newest first.
    var feed: [SocialPost] {
        posts.filter { !$0.isUnseen && !isMuted($0.authorID) }
    }

    /// Unread alerts from people you haven't muted.
    var unreadCount: Int {
        notifications.filter { !$0.isRead && !isMuted($0.actorID) }.count
    }

    /// The alerts the Alerts view lists under its filter.
    var shownNotifications: [SocialNotification] {
        notifications.filter { notification in
            !isMuted(notification.actorID)
                && (alertFilter == .all || notification.kind.isMention)
        }
    }

    var postMenuPost: SocialPost? {
        postMenuID.flatMap { post($0) }
    }

    func replies(for postID: UUID) -> [SocialReply] {
        replies.filter { $0.postID == postID }
    }

    func replyCount(for postID: UUID) -> Int {
        replies(for: postID).count
    }

    /// Everything `userID` has posted, unseen posts included.
    func posts(by userID: String) -> [SocialPost] {
        posts.filter { $0.authorID == userID }
    }

    /// Posts by people you haven't muted whose text, author name or handle
    /// holds the trimmed query, in a chosen topic when any are chosen. Empty
    /// while the search is idle.
    var searchResults: [SocialPost] {
        guard !isSearchIdle else { return [] }
        let query = trimmedQuery
        return posts.filter { post in
            let author = user(post.authorID)
            guard !author.isMuted else { return false }
            if !searchTopics.isEmpty {
                guard let topic = post.topic, searchTopics.contains(topic) else { return false }
            }
            return query.isEmpty
                || post.text.localizedCaseInsensitiveContains(query)
                || author.name.localizedCaseInsensitiveContains(query)
                || author.handle.localizedCaseInsensitiveContains(query)
        }
    }

    /// No query and no topics: nothing to search for yet.
    var isSearchIdle: Bool {
        trimmedQuery.isEmpty && searchTopics.isEmpty
    }

    var composeTitle: String {
        switch composeMode {
        case .post: "New Post"
        case .reply: "Reply"
        }
    }

    /// The post being replied to while the compose sheet writes a reply.
    var replyTarget: SocialPost? {
        guard case .reply(let postID) = composeMode else { return nil }
        return post(postID)
    }

    // MARK: Lifecycle

    func load() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        try? await Task.sleep(for: .milliseconds(1200))
        isLoading = false
    }

    /// Adds the next pool post to the top of the feed, once each.
    func refresh() async {
        try? await Task.sleep(for: .seconds(1))
        guard !refreshPool.isEmpty else {
            toast = IMToast.Item(text: "No new posts")
            return
        }
        posts.insert(refreshPool.removeFirst(), at: 0)
        toast = IMToast.Item(text: "Feed updated", systemImage: "arrow.clockwise")
    }

    // MARK: Navigation

    /// Swaps the root view instantly; each view keeps its own panels.
    func switchTo(_ view: SocialView) {
        showingMenu = false
        imInstantSwitch {
            currentView = view
        }
    }

    func openPost(_ id: UUID) {
        path.append(.postDetail(id))
    }

    func openProfile(_ id: String) {
        path.append(.profile(id))
    }

    /// Pushes your own profile over whichever root is showing, replacing any
    /// open panel.
    func openOwnProfile() {
        showingMenu = false
        let ownProfile: [SocialRoute] = [.profile(selfUser.id)]
        if path != ownProfile { path = ownProfile }
    }

    // MARK: Posts

    /// Marks a catch-up card seen and moves it to the top of the feed. A
    /// right swipe likes it; nothing ever unlikes it here.
    func catchUp(_ postID: UUID, liked: Bool) {
        guard let index = posts.firstIndex(where: { $0.id == postID }) else { return }
        var post = posts.remove(at: index)
        post.isUnseen = false
        if liked && !post.likedByMe {
            post.likedByMe = true
            post.likes += 1
        }
        posts.insert(post, at: 0)
    }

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

    func showPostMenu(_ postID: UUID) {
        postMenuID = postID
    }

    func copyText(of postID: UUID) {
        postMenuID = nil
        guard let post = self.post(postID) else { return }
        UIPasteboard.general.string = post.text
        toast = IMToast.Item(text: "Copied", systemImage: "doc.on.doc")
    }

    /// Hides the person's posts and alerts; the banner's tap undoes it.
    func mute(_ userID: String) {
        postMenuID = nil
        withUser(userID) { $0.isMuted = true }
        mutedUserID = userID
        banner = IMBanner.Item(
            title: "Muted \(user(userID).handle)",
            message: "Their posts and alerts are hidden. Tap to undo.",
            style: .info
        )
    }

    func undoMute() {
        guard let userID = mutedUserID else { return }
        mutedUserID = nil
        withUser(userID) { $0.isMuted = false }
        toast = IMToast.Item(text: "Unmuted \(user(userID).handle)")
    }

    func confirmDelete(_ postID: UUID) {
        postMenuID = nil
        alert = IMAlert.Item(
            title: "Delete post?",
            message: "It's removed from your profile and the feed.",
            confirm: IMAlert.Action(label: "Delete", role: .destructive) { [weak self] in
                self?.delete(postID)
            },
            cancel: IMAlert.Action(label: "Cancel")
        )
    }

    // MARK: Compose

    func beginPost() {
        showingMenu = false
        composeMode = .post
        composing = true
    }

    func beginReply(to postID: UUID) {
        composeMode = .reply(postID)
        composing = true
    }

    /// Posts or replies with the trimmed text and closes the sheet.
    func send(_ text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        switch composeMode {
        case .post:
            posts.insert(
                SocialPost(authorID: selfUser.id, text: text, topic: nil,
                           timestamp: "now", likes: 0, reposts: 0),
                at: 0
            )
            toast = IMToast.Item(text: "Posted", systemImage: "checkmark.circle.fill")
        case .reply(let postID):
            replies.append(
                SocialReply(postID: postID, authorID: selfUser.id, text: text, timestamp: "now")
            )
            toast = IMToast.Item(text: "Reply sent", systemImage: "bubble.left.fill")
        }
        composing = false
    }

    // MARK: Search

    /// Opens the search sheet fresh.
    func beginSearch() {
        showingMenu = false
        searchQuery = ""
        searchTopics = []
        searching = true
    }

    /// Closes the search sheet and opens the post over the root.
    func openSearchResult(_ postID: UUID) {
        searching = false
        path = [.postDetail(postID)]
    }

    // MARK: People and alerts

    func toggleFollow(_ userID: String) {
        withUser(userID) { $0.isFollowed.toggle() }
        let person = user(userID)
        toast = IMToast.Item(
            text: person.isFollowed ? "Following \(person.handle)" : "Unfollowed \(person.handle)",
            systemImage: person.isFollowed ? "person.fill.checkmark" : "person.fill.xmark"
        )
    }

    /// Marks the alert read and opens what it's about: the profile for a
    /// follow, otherwise its post while the post still exists.
    func open(_ notification: SocialNotification) {
        withNotification(notification.id) { $0.isRead = true }
        if notification.kind == .follow {
            path.append(.profile(notification.actorID))
        } else if let postID = notification.postID, post(postID) != nil {
            path.append(.postDetail(postID))
        }
    }

    func toggleRead(_ notificationID: UUID) {
        withNotification(notificationID) { $0.isRead.toggle() }
    }

    // MARK: Private

    private var trimmedQuery: String {
        searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func isMuted(_ userID: String) -> Bool {
        user(userID).isMuted
    }

    private func delete(_ postID: UUID) {
        posts.removeAll { $0.id == postID }
        replies.removeAll { $0.postID == postID }
        notifications.removeAll { $0.postID == postID }
        path.removeAll { $0 == .postDetail(postID) }
        toast = IMToast.Item(text: "Post deleted", systemImage: "trash.fill")
    }

    private func withPost(_ id: UUID, _ body: (inout SocialPost) -> Void) {
        guard let index = posts.firstIndex(where: { $0.id == id }) else { return }
        body(&posts[index])
    }

    private func withUser(_ id: String, _ body: (inout SocialUser) -> Void) {
        guard let index = users.firstIndex(where: { $0.id == id }) else { return }
        body(&users[index])
    }

    private func withNotification(_ id: UUID, _ body: (inout SocialNotification) -> Void) {
        guard let index = notifications.firstIndex(where: { $0.id == id }) else { return }
        body(&notifications[index])
    }
}
