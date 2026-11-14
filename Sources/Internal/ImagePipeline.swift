import ImageIO
import Synchronization
import UIKit

// The image pipeline behind `IMAsyncImageContent` and the art picture. The
// type and its app-facing settings are public despite the directory; the
// loading machinery is internal. Non-component file, so it carries no
// `#Preview`.

/// Loads, downsamples and memory-caches the images behind `IMAvatar`,
/// `IMRemoteImage`, `IMArtThumbnail`, `IMArtCard`, and the art backdrop and
/// art rows.
///
/// Every image is decoded at the size it's displayed at, times the screen
/// scale, so a 3000-pixel cover shown as a 44 pt thumbnail costs a 44 pt
/// thumbnail's memory. The memory cache keeps one entry per URL and display
/// size, so one picture shown at two sizes keeps both. Failures are never
/// cached: the next load retries.
///
/// An image not in memory comes from, in order:
/// 1. ``loader``, when the app sets one;
/// 2. the network, for an `http` or `https` URL, through `URLSession.shared`
///    (so `URLCache` applies);
/// 3. the file, for a `file` URL, only when ``allowsFileURLs`` is on.
///
/// Any other URL fails. The library keeps no lasting offline store: keeping
/// images on disk between launches is the app's job, and ``loader`` is
/// where it hands them back.
///
/// Set both properties once, at launch, on ``shared``:
/// ```swift
/// IMImagePipeline.shared.loader = { url in
///     await artworkStore.data(for: url)
/// }
/// ```
public final class IMImagePipeline: Sendable {
    /// The pipeline every image view loads through.
    public static let shared = IMImagePipeline(session: .shared)

    /// Asked first for every image not in memory: return the image's encoded
    /// bytes (PNG, JPEG, HEIC, …) from the app's own store, or `nil` to fall
    /// through to the network (or, for a `file` URL, ``allowsFileURLs``).
    ///
    /// It may run concurrently, for several URLs at once, and off the main
    /// actor. Bytes it returns are decoded and downsampled like any others,
    /// and they don't count against the network's size and time limits.
    /// This is the way to serve images an app keeps on disk: a store the app
    /// owns answers here, keyed by the URL the app gave the view.
    public var loader: (@Sendable (URL) async -> Data?)? {
        get { settings.withLock { $0.loader } }
        set { settings.withLock { $0.loader = newValue } }
    }

    /// Whether a `file` URL reads the file it names. Off by default.
    ///
    /// Leave it off when image URLs can come from outside the app (an artwork
    /// URL in a feed, say), so no such URL can make the app read its own
    /// private files. An app's own store should answer through ``loader``
    /// instead. When on, only regular files load, under the same size and
    /// time limits as the network.
    public var allowsFileURLs: Bool {
        get { settings.withLock { $0.allowsFileURLs } }
        set { settings.withLock { $0.allowsFileURLs = newValue } }
    }

    /// Decoded-byte budget for the memory cache (~64 MB).
    static let defaultCostLimit = 64 * 1024 * 1024

    /// The most encoded bytes one network or file load reads (32 MB).
    static let maxEncodedBytes = 32 * 1024 * 1024

    /// The longest one network or file load may take.
    static let loadTimeLimit: Duration = .seconds(30)

    private struct Settings {
        var loader: (@Sendable (URL) async -> Data?)?
        var allowsFileURLs = false
    }

    private let session: URLSession
    private let cache: IMDecodedImageCache
    private let loads = IMImageLoadCoalescer()
    private let settings = Mutex(Settings())

    init(session: URLSession, costLimit: Int = IMImagePipeline.defaultCostLimit) {
        self.session = session
        self.cache = IMDecodedImageCache(costLimit: costLimit)
    }

    /// Synchronous memory-cache lookup — safe to call from `body`.
    func cachedImage(for request: IMImageRequest) -> UIImage? {
        cache.image(for: request)
    }

    /// Returns the decoded image for `request`, from memory when cached,
    /// otherwise joining (or starting) the one in-flight load for it. A
    /// successful load lands in the memory cache; a failure throws and
    /// caches nothing.
    func image(for request: IMImageRequest) async throws -> UIImage {
        if let image = cache.image(for: request) { return image }
        let source = settings.withLock { $0 }
        return try await loads.image(for: request) { [session, cache] in
            let image = try await Self.fetchDecoded(
                request,
                session: session,
                loader: source.loader,
                allowsFileURLs: source.allowsFileURLs
            )
            cache.insert(image, for: request)
            return image
        }
    }

    /// Fetches and decodes off the caller's executor.
    @concurrent
    private static func fetchDecoded(
        _ request: IMImageRequest,
        session: URLSession,
        loader: (@Sendable (URL) async -> Data?)?,
        allowsFileURLs: Bool
    ) async throws -> UIImage {
        let data = try await encodedData(
            for: request.url,
            session: session,
            loader: loader,
            allowsFileURLs: allowsFileURLs
        )
        try Task.checkCancellation()
        return try decode(data, fitting: request.pixelSize)
    }

    /// The image's encoded bytes: the loader's, else the network's or the
    /// file's, by scheme. Any other scheme throws `unsupportedURL`.
    static func encodedData(
        for url: URL,
        session: URLSession,
        loader: (@Sendable (URL) async -> Data?)?,
        allowsFileURLs: Bool
    ) async throws -> Data {
        if let loader, let data = await loader(url) { return data }
        switch url.scheme?.lowercased() {
        case "http", "https":
            return try await withTimeLimit { try await download(url, session: session) }
        case "file" where allowsFileURLs:
            return try await withTimeLimit { try readFile(url) }
        default:
            throw URLError(.unsupportedURL)
        }
    }

    /// Non-2xx responses and bodies over `maxEncodedBytes` throw.
    private static func download(_ url: URL, session: URLSession) async throws -> Data {
        let (bytes, response) = try await session.bytes(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let expected = response.expectedContentLength
        guard expected <= maxEncodedBytes else { throw URLError(.dataLengthExceedsMaximum) }
        var data = Data()
        data.reserveCapacity(Int(max(expected, 0)))
        for try await byte in bytes {
            guard data.count < maxEncodedBytes else { throw URLError(.dataLengthExceedsMaximum) }
            data.append(byte)
        }
        return data
    }

    /// Reads a regular file, judged on the opened descriptor (so a symlink
    /// to a device or a pipe fails), up to `maxEncodedBytes`, in chunks that
    /// stop on cancellation.
    private static func readFile(_ url: URL) throws -> Data {
        let descriptor = open(url.path(percentEncoded: false), O_RDONLY | O_NONBLOCK | O_CLOEXEC)
        guard descriptor >= 0 else { throw URLError(.fileDoesNotExist) }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        var info = stat()
        guard fstat(descriptor, &info) == 0, info.st_mode & S_IFMT == S_IFREG else {
            throw URLError(.cannotOpenFile)
        }
        guard info.st_size <= maxEncodedBytes else { throw URLError(.dataLengthExceedsMaximum) }
        var data = Data()
        data.reserveCapacity(Int(info.st_size))
        while let chunk = try handle.read(upToCount: 1 << 16), !chunk.isEmpty {
            try Task.checkCancellation()
            data.append(chunk)
            guard data.count <= maxEncodedBytes else { throw URLError(.dataLengthExceedsMaximum) }
        }
        return data
    }

    /// Runs `work`, throwing `timedOut` (and cancelling it) once it has run
    /// for `loadTimeLimit`.
    private static func withTimeLimit(
        _ work: @escaping @Sendable () async throws -> Data
    ) async throws -> Data {
        try await withThrowingTaskGroup(of: Data.self) { group in
            group.addTask { try await work() }
            group.addTask {
                try await Task.sleep(for: loadTimeLimit)
                throw URLError(.timedOut)
            }
            defer { group.cancelAll() }
            guard let data = try await group.next() else { throw CancellationError() }
            return data
        }
    }

    /// Decodes through ImageIO's thumbnail path, at the least size that
    /// covers `pixelSize` (the image's aspect kept, never upscaled), or at
    /// full size for `nil`. Orientation is applied. Undecodable bytes throw.
    static func decode(_ data: Data, fitting pixelSize: CGSize?) throws -> UIImage {
        let sourceOptions: [CFString: Any] = [kCGImageSourceShouldCache: false]
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions as CFDictionary),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let rawWidth = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue,
              let rawHeight = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue,
              rawWidth > 0, rawHeight > 0
        else { throw URLError(.cannotDecodeContentData) }

        // Orientations 5–8 turn the image a quarter, swapping its sides.
        let orientation = (properties[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1
        let (width, height) = (5...8).contains(orientation) ? (rawHeight, rawWidth) : (rawWidth, rawHeight)
        let longest = max(width, height)
        var maxPixelSize = longest
        if let pixelSize {
            let scale = min(1, max(pixelSize.width / CGFloat(width), pixelSize.height / CGFloat(height)))
            // The tolerance keeps float noise from adding a pixel.
            maxPixelSize = max(1, Int((CGFloat(longest) * scale - 0.001).rounded(.up)))
        }

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) else {
            throw URLError(.cannotDecodeContentData)
        }
        return UIImage(cgImage: image)
    }
}

// MARK: - Request

/// One image at one display size: the URL, and the pixel size it's drawn at
/// rounded up to a multiple of `step`, so a frame that changes by a few
/// points reuses the same decode. No pixel size means full size.
struct IMImageRequest: Hashable, Sendable {
    /// Pixel sizes round up to multiples of this.
    static let step = 64

    let url: URL
    private let pixelWidth: Int
    private let pixelHeight: Int

    /// Full size.
    init(url: URL) {
        self.url = url
        self.pixelWidth = 0
        self.pixelHeight = 0
    }

    /// Drawn at `pointSize` on a screen of `scale`; `nil` when the size has
    /// no area yet (before layout).
    init?(url: URL, pointSize: CGSize, scale: CGFloat) {
        let width = pointSize.width * scale
        let height = pointSize.height * scale
        guard width.isFinite, height.isFinite, width > 0, height > 0 else { return nil }
        self.url = url
        self.pixelWidth = Self.bucket(width)
        self.pixelHeight = Self.bucket(height)
    }

    /// The pixel size the decode covers; `nil` for full size.
    var pixelSize: CGSize? {
        pixelWidth == 0 ? nil : CGSize(width: pixelWidth, height: pixelHeight)
    }

    private static func bucket(_ pixels: CGFloat) -> Int {
        Int((pixels / CGFloat(step)).rounded(.up)) * step
    }
}

// MARK: - Memory cache

/// `NSCache` of decoded images keyed by request, costed by decoded bytes.
/// `NSCache` is internally synchronized but not annotated `Sendable`, hence
/// the unchecked conformance; the wrapper exposes only its thread-safe
/// get/set.
private final class IMDecodedImageCache: @unchecked Sendable {
    private let storage = NSCache<Key, UIImage>()

    /// `NSCache` needs an object key with `NSObject` equality.
    private final class Key: NSObject {
        let request: IMImageRequest

        init(_ request: IMImageRequest) {
            self.request = request
        }

        override var hash: Int { request.hashValue }

        override func isEqual(_ object: Any?) -> Bool {
            (object as? Key)?.request == request
        }
    }

    init(costLimit: Int) {
        storage.totalCostLimit = costLimit
    }

    func image(for request: IMImageRequest) -> UIImage? {
        storage.object(forKey: Key(request))
    }

    func insert(_ image: UIImage, for request: IMImageRequest) {
        storage.setObject(image, forKey: Key(request), cost: Self.decodedByteCount(of: image))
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

/// One shared load per request. Every caller for a request awaits the same
/// task; the task is cancelled only once every waiter has been cancelled
/// (all views showing that image went away), so one view leaving never
/// starves another.
private actor IMImageLoadCoalescer {
    private struct Load {
        let task: Task<UIImage, any Error>
        var waiters: Int
    }

    private var loads: [IMImageRequest: Load] = [:]

    func image(
        for request: IMImageRequest,
        load: @escaping @Sendable () async throws -> UIImage
    ) async throws -> UIImage {
        let task: Task<UIImage, any Error>
        if let existing = loads[request] {
            task = existing.task
            loads[request]?.waiters += 1
        } else {
            task = Task { try await load() }
            loads[request] = Load(task: task, waiters: 1)
        }
        defer { finish(request, task) }
        return try await withTaskCancellationHandler {
            try await task.value
        } onCancel: {
            Task { await self.leave(request, task) }
        }
    }

    /// The load settled: drop its entry so the next request after a failure
    /// starts fresh (successes are served from the memory cache by then).
    private func finish(_ request: IMImageRequest, _ task: Task<UIImage, any Error>) {
        if loads[request]?.task == task { loads[request] = nil }
    }

    /// A waiter was cancelled; cancel the shared load once nobody is left.
    private func leave(_ request: IMImageRequest, _ task: Task<UIImage, any Error>) {
        guard var load = loads[request], load.task == task else { return }
        load.waiters -= 1
        if load.waiters > 0 {
            loads[request] = load
        } else {
            loads[request] = nil
            task.cancel()
        }
    }
}
