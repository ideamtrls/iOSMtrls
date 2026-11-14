import Synchronization
import UIKit
import XCTest
@testable import iOSMtrls

/// `IMImagePipeline` memory cache, in-flight dedupe, failure handling,
/// routing (the loader, the network, opt-in files, other schemes) and the
/// downsampled pixel size.
/// Each pipeline runs on its own session whose only protocol is
/// `ImageStubURLProtocol`, so the process-wide `OfflineURLProtocol` that
/// `SnapshotProcess.pin()` registers on `URLSession.shared` stays untouched.
@MainActor
final class ImagePipelineTests: XCTestCase {
    private func makePipeline() -> IMImagePipeline {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [ImageStubURLProtocol.self]
        return IMImagePipeline(session: URLSession(configuration: configuration))
    }

    /// Unique per call so tests never share stub request counts.
    private func stubURL(_ kind: String) -> URL {
        URL(string: "https://stub.invalid/\(kind)/\(UUID().uuidString).png")!
    }

    func testLoadFillsMemoryCache() async throws {
        let pipeline = makePipeline()
        let url = stubURL("ok")
        XCTAssertNil(pipeline.cachedImage(for: IMImageRequest(url: url)))

        let image = try await pipeline.image(for: IMImageRequest(url: url))
        XCTAssertEqual(image.size, CGSize(width: 1, height: 1))
        XCTAssertTrue(pipeline.cachedImage(for: IMImageRequest(url: url)) === image)

        // A second load is a cache hit: same instance, no new request.
        let again = try await pipeline.image(for: IMImageRequest(url: url))
        XCTAssertTrue(again === image)
        XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), 1)
    }

    func testConcurrentLoadsShareOneRequest() async throws {
        let pipeline = makePipeline()
        let url = stubURL("ok")

        async let first = pipeline.image(for: IMImageRequest(url: url))
        async let second = pipeline.image(for: IMImageRequest(url: url))
        let (a, b) = try await (first, second)

        XCTAssertTrue(a === b)
        XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), 1)
    }

    func testFailuresAreNotCached() async {
        let pipeline = makePipeline()
        let url = stubURL("missing")

        for attempt in 1...2 {
            do {
                _ = try await pipeline.image(for: IMImageRequest(url: url))
                XCTFail("404 must throw")
            } catch {}
            XCTAssertNil(pipeline.cachedImage(for: IMImageRequest(url: url)))
            // Every attempt goes back to the network.
            XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), attempt)
        }
    }

    func testUndecodableBytesThrow() async {
        let pipeline = makePipeline()
        let url = stubURL("garbage")
        do {
            _ = try await pipeline.image(for: IMImageRequest(url: url))
            XCTFail("non-image bytes must throw")
        } catch {}
        XCTAssertNil(pipeline.cachedImage(for: IMImageRequest(url: url)))
    }

    // MARK: Routing

    /// A 256 × 128 px PNG.
    private func widePNG() -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 256, height: 128), format: format)
            .pngData { context in
                UIColor.systemTeal.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 256, height: 128))
            }
    }

    private func temporaryFile(_ data: Data) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appending(path: "ImagePipelineTests-\(UUID().uuidString).png")
        try data.write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func assertFails(
        _ pipeline: IMImagePipeline,
        _ url: URL,
        with code: URLError.Code,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            _ = try await pipeline.image(for: IMImageRequest(url: url))
            XCTFail("\(url) must fail", file: file, line: line)
        } catch {
            XCTAssertEqual((error as? URLError)?.code, code, file: file, line: line)
        }
        XCTAssertNil(pipeline.cachedImage(for: IMImageRequest(url: url)), file: file, line: line)
    }

    func testFileURLsAreOffByDefault() async throws {
        let pipeline = makePipeline()
        XCTAssertFalse(pipeline.allowsFileURLs)
        XCTAssertFalse(IMImagePipeline.shared.allowsFileURLs)
        let url = try temporaryFile(widePNG())
        await assertFails(pipeline, url, with: .unsupportedURL)
    }

    func testFileURLsLoadWhenAllowed() async throws {
        let pipeline = makePipeline()
        pipeline.allowsFileURLs = true
        let url = try temporaryFile(widePNG())
        let image = try await pipeline.image(for: IMImageRequest(url: url))
        XCTAssertEqual(image.cgImage?.width, 256)
        XCTAssertEqual(image.cgImage?.height, 128)
    }

    func testAllowedFileURLsReadOnlyRegularFiles() async throws {
        let pipeline = makePipeline()
        pipeline.allowsFileURLs = true
        await assertFails(pipeline, FileManager.default.temporaryDirectory, with: .cannotOpenFile)
        await assertFails(pipeline, URL(filePath: "/dev/zero"), with: .cannotOpenFile)
    }

    func testOtherSchemesFail() async {
        let pipeline = makePipeline()
        pipeline.allowsFileURLs = true
        for string in ["ftp://stub.invalid/a.png", "data:image/png;base64,AAAA", "app-art://cover/1"] {
            await assertFails(pipeline, URL(string: string)!, with: .unsupportedURL)
        }
    }

    func testLoaderComesBeforeTheNetwork() async throws {
        let pipeline = makePipeline()
        let png = widePNG()
        let asked = LoaderLog()
        pipeline.loader = { url in
            asked.record(url)
            return png
        }
        let url = stubURL("ok")
        let image = try await pipeline.image(for: IMImageRequest(url: url))
        XCTAssertEqual(image.cgImage?.width, 256)
        XCTAssertEqual(asked.urls, [url])
        XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), 0)

        // It serves any scheme, a file URL with files off among them.
        let custom = URL(string: "app-art://cover/1")!
        _ = try await pipeline.image(for: IMImageRequest(url: custom))
        let file = URL(filePath: "/nonexistent/cover.png")
        _ = try await pipeline.image(for: IMImageRequest(url: file))
        XCTAssertEqual(asked.urls, [url, custom, file])
    }

    func testLoaderReturningNilFallsThrough() async throws {
        let pipeline = makePipeline()
        let asked = LoaderLog()
        pipeline.loader = { url in
            asked.record(url)
            return nil
        }
        let url = stubURL("ok")
        let image = try await pipeline.image(for: IMImageRequest(url: url))
        XCTAssertEqual(image.size, CGSize(width: 1, height: 1))
        XCTAssertEqual(asked.urls, [url])
        XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), 1)

        // With files off, a file URL the loader passes on still fails.
        let file = try temporaryFile(widePNG())
        await assertFails(pipeline, file, with: .unsupportedURL)
        XCTAssertEqual(asked.urls, [url, file])
    }

    // MARK: Downsampling

    func testDecodeCoversTheDisplaySizeAndNoMore() async throws {
        let pipeline = makePipeline()
        let png = widePNG()
        pipeline.loader = { _ in png }
        let url = stubURL("ok")

        // 20 pt at 3x is 60 px, which rounds up to 64: the image's short side
        // covers 64 px, so 128 × 64.
        let small = try XCTUnwrap(IMImageRequest(url: url, pointSize: CGSize(width: 20, height: 20), scale: 3))
        XCTAssertEqual(small.pixelSize, CGSize(width: 64, height: 64))
        let thumbnail = try await pipeline.image(for: small)
        XCTAssertEqual(thumbnail.cgImage?.width, 128)
        XCTAssertEqual(thumbnail.cgImage?.height, 64)

        // A wide strip: the long side covers 128 px; the short side, 64.
        let strip = try XCTUnwrap(IMImageRequest(url: url, pointSize: CGSize(width: 128, height: 10), scale: 1))
        let stripImage = try await pipeline.image(for: strip)
        XCTAssertEqual(stripImage.cgImage?.width, 128)
        XCTAssertEqual(stripImage.cgImage?.height, 64)

        // Never upscaled past the source.
        let large = try XCTUnwrap(IMImageRequest(url: url, pointSize: CGSize(width: 300, height: 300), scale: 3))
        let full = try await pipeline.image(for: large)
        XCTAssertEqual(full.cgImage?.width, 256)
        XCTAssertEqual(full.cgImage?.height, 128)

        // Each display size keeps its own entry.
        XCTAssertTrue(pipeline.cachedImage(for: small) === thumbnail)
        XCTAssertTrue(pipeline.cachedImage(for: large) === full)
    }

    func testRequestsRoundUpAndWaitForLayout() throws {
        let url = stubURL("ok")
        XCTAssertNil(IMImageRequest(url: url, pointSize: .zero, scale: 3))
        XCTAssertNil(IMImageRequest(url: url, pointSize: CGSize(width: 40, height: CGFloat.infinity), scale: 3))
        // 44 pt at 3x is 132 px → 192; 44.5 pt rounds into the same bucket.
        let a = try XCTUnwrap(IMImageRequest(url: url, pointSize: CGSize(width: 44, height: 44), scale: 3))
        let b = try XCTUnwrap(IMImageRequest(url: url, pointSize: CGSize(width: 44.5, height: 44.5), scale: 3))
        XCTAssertEqual(a.pixelSize, CGSize(width: 192, height: 192))
        XCTAssertEqual(a, b)
        XCTAssertNotEqual(a, IMImageRequest(url: url))
    }
}

/// The URLs a test loader was asked for, in order.
private final class LoaderLog: Sendable {
    private let storage = Mutex<[URL]>([])

    var urls: [URL] { storage.withLock { $0 } }

    func record(_ url: URL) {
        storage.withLock { $0.append(url) }
    }
}

/// Serves a 1x1 PNG for `/ok/…`, non-image bytes for `/garbage/…`, and a 404
/// for anything else, after a short delay so concurrent loads overlap. Counts
/// requests per URL.
final class ImageStubURLProtocol: URLProtocol, @unchecked Sendable {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var counts: [URL: Int] = [:]

    private static let png = Data(base64Encoded:
        "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="
    )!

    static func requestCount(for url: URL) -> Int {
        lock.withLock { counts[url, default: 0] }
    }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else { return }
        Self.lock.withLock { Self.counts[url, default: 0] += 1 }

        let kind = url.pathComponents.dropFirst().first
        let status = (kind == "ok" || kind == "garbage") ? 200 : 404
        let body = kind == "ok" ? Self.png : Data("not an image".utf8)
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: nil)!

        DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) { [self] in
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
        }
    }

    override func stopLoading() {}
}
