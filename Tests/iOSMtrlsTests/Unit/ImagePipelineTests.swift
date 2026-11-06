import UIKit
import XCTest
@testable import iOSMtrls

/// `IMImagePipeline` memory cache, in-flight dedupe, and failure handling.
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
        XCTAssertNil(pipeline.cachedImage(for: url))

        let image = try await pipeline.image(for: url)
        XCTAssertEqual(image.size, CGSize(width: 1, height: 1))
        XCTAssertTrue(pipeline.cachedImage(for: url) === image)

        // A second load is a cache hit: same instance, no new request.
        let again = try await pipeline.image(for: url)
        XCTAssertTrue(again === image)
        XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), 1)
    }

    func testConcurrentLoadsShareOneRequest() async throws {
        let pipeline = makePipeline()
        let url = stubURL("ok")

        async let first = pipeline.image(for: url)
        async let second = pipeline.image(for: url)
        let (a, b) = try await (first, second)

        XCTAssertTrue(a === b)
        XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), 1)
    }

    func testFailuresAreNotCached() async {
        let pipeline = makePipeline()
        let url = stubURL("missing")

        for attempt in 1...2 {
            do {
                _ = try await pipeline.image(for: url)
                XCTFail("404 must throw")
            } catch {}
            XCTAssertNil(pipeline.cachedImage(for: url))
            // Every attempt goes back to the network.
            XCTAssertEqual(ImageStubURLProtocol.requestCount(for: url), attempt)
        }
    }

    func testUndecodableBytesThrow() async {
        let pipeline = makePipeline()
        let url = stubURL("garbage")
        do {
            _ = try await pipeline.image(for: url)
            XCTFail("non-image bytes must throw")
        } catch {}
        XCTAssertNil(pipeline.cachedImage(for: url))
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
