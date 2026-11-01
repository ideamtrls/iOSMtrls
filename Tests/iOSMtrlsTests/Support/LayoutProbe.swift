import SwiftUI

/// Records sizes and frames reported from inside a laid-out view, so tests can
/// assert on geometry produced by layout code (`IMFlowLayout`, and the
/// calendar's private month grid through the public component that uses it).
@MainActor
final class GeometryRecorder {
    private(set) var size: CGSize?
    /// Every size recorded, in order — one per layout pass that reached it.
    private(set) var sizes: [CGSize] = []
    private(set) var frames: [Int: CGRect] = [:]

    func record(size: CGSize) {
        self.size = size
        sizes.append(size)
    }

    func record(frame: CGRect, for id: Int) {
        frames[id] = frame
    }
}

extension View {
    /// Reports this view's laid-out size to `recorder`.
    func recordSize(into recorder: GeometryRecorder) -> some View {
        background(GeometryReader { proxy in
            let _ = recorder.record(size: proxy.size)
            Color.clear
        })
    }

    /// Reports this view's frame in `space` to `recorder` under `id`.
    func recordFrame(into recorder: GeometryRecorder, id: Int, in space: NamedCoordinateSpace) -> some View {
        background(GeometryReader { proxy in
            let _ = recorder.record(frame: proxy.frame(in: space), for: id)
            Color.clear
        })
    }
}

/// Runs one offscreen layout + render pass of `view` (no window needed).
@MainActor
func performLayout<V: View>(of view: V, width: CGFloat? = nil) {
    let renderer = ImageRenderer(content: view)
    renderer.proposedSize = ProposedViewSize(width: width, height: nil)
    renderer.scale = 1
    _ = renderer.cgImage
}
