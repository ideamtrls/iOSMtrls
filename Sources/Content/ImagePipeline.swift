import UIKit

// Internal remote-image pipeline behind `IMAsyncImageContent`. Not public API.
// Non-component file, so it carries no `#Preview`.

/// Loads and memory-caches decoded remote images for `IMAvatar` and
/// `IMRemoteImage`. Three layers:
/// - a memory cache of decoded images, read synchronously so a view that
///   re-appears (scrolled row, navigation pop) renders the image on its first
///   frame instead of flashing the fallback;
/// - an actor that dedupes in-flight loads by URL, so N views showing the
///   same avatar cost one request and one decode;
/// - `URLSession.shared` for the bytes, so `URLCache` still applies.
///
/// Decoding runs off the main thread via `UIImage(data:)` +
/// `byPreparingForDisplay()` — no resampling, so pixels match a plain
/// `AsyncImage`. Failures are never cached: the next load retries.
final class IMImagePipeline: Sendable {
    static let shared = IMImagePipeline(session: .shared)

    /// Decoded-byte budget for the memory cache (~64 MB).
    static let defaultCostLimit = 64 * 1024 * 1024

    private let session: URLSession
    private let cache: IMDecodedImageCache
    private let loads = IMImageLoadCoalescer()

    init(session: URLSession, costLimit: Int = IMImagePipeline.defaultCostLimit) {
        self.session = session
        self.cache = IMDecodedImageCache(costLimit: costLimit)
    }

    /// Synchronous memory-cache lookup — safe to call from `body`.
    func cachedImage(for url: URL) -> UIImage? {
        cache.image(for: url)
    }

    /// Returns the decoded image for `url`, from memory when cached, otherwise
    /// joining (or starting) the one in-flight load for that URL. A successful
    /// load lands in the memory cache; a failure throws and caches nothing.
    func image(for url: URL) async throws -> UIImage {
        if let image = cache.image(for: url) { return image }
        return try await loads.image(for: url) { [session, cache] in
            let image = try await Self.fetchDecoded(url, session: session)
            cache.insert(image, for: url)
            return image
        }
    }

    /// Fetches and decodes off the caller's executor. Non-2xx responses and
    /// undecodable bytes throw, matching `AsyncImage`'s `.failure` phase.
    @concurrent
    private static func fetchDecoded(_ url: URL, session: URLSession) async throws -> UIImage {
        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        guard let image = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }
        return await image.byPreparingForDisplay() ?? image
    }
}

// MARK: - Memory cache

/// `NSCache<NSURL, UIImage>` costed by decoded bytes. `NSCache` is internally
/// synchronized but not annotated `Sendable`, hence the unchecked conformance;
/// the wrapper exposes only its thread-safe get/set.
private final class IMDecodedImageCache: @unchecked Sendable {
    private let storage = NSCache<NSURL, UIImage>()

    init(costLimit: Int) {
        storage.totalCostLimit = costLimit
    }

    func image(for url: URL) -> UIImage? {
        storage.object(forKey: url as NSURL)
    }

    func insert(_ image: UIImage, for url: URL) {
        storage.setObject(image, forKey: url as NSURL, cost: Self.decodedByteCount(of: image))
    }

    /// Bytes the decoded bitmap occupies; estimates 4 bytes/pixel when the
    /// image has no backing `CGImage`.
    private static func decodedByteCount(of image: UIImage) -> Int {
        if let cgImage = image.cgImage {
            return cgImage.bytesPerRow * cgImage.height
        }
        let pixelWidth = image.size.width * image.scale
        let pixelHeight = image.size.height * image.scale
        return Int(pixelWidth * pixelHeight) * 4
    }
}

// MARK: - In-flight dedupe

/// One shared load per URL. Every caller for a URL awaits the same task; the
/// task is cancelled only once every waiter has been cancelled (all views
/// showing that URL went away), so one view leaving never starves another.
private actor IMImageLoadCoalescer {
    private struct Load {
        let task: Task<UIImage, any Error>
        var waiters: Int
    }

    private var loads: [URL: Load] = [:]

    func image(
        for url: URL,
        load: @escaping @Sendable () async throws -> UIImage
    ) async throws -> UIImage {
        let task: Task<UIImage, any Error>
        if let existing = loads[url] {
            task = existing.task
            loads[url]?.waiters += 1
        } else {
            task = Task { try await load() }
            loads[url] = Load(task: task, waiters: 1)
        }
        defer { finish(url, task) }
        return try await withTaskCancellationHandler {
            try await task.value
        } onCancel: {
            Task { await self.leave(url, task) }
        }
    }

    /// The load settled: drop its entry so the next request after a failure
    /// starts fresh (successes are served from the memory cache by then).
    private func finish(_ url: URL, _ task: Task<UIImage, any Error>) {
        if loads[url]?.task == task { loads[url] = nil }
    }

    /// A waiter was cancelled; cancel the shared load once nobody is left.
    private func leave(_ url: URL, _ task: Task<UIImage, any Error>) {
        guard var load = loads[url], load.task == task else { return }
        load.waiters -= 1
        if load.waiters > 0 {
            loads[url] = load
        } else {
            loads[url] = nil
            task.cancel()
        }
    }
}
