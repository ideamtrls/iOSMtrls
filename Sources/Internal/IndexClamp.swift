import Foundation

/// Clamps a page/card index into a collection's valid range, collapsing an
/// empty collection to `0`. Shared by the index-driven collection primitives
/// (`IMCarousel`, `IMPageIndicator`, `IMCardStack`) so the "a briefly out-of-range binding
/// never draws an empty strip" guard lives in exactly one place.
///
/// Returns `0` when `count <= 0` (no valid index exists); otherwise pins
/// `index` into `0...(count - 1)`.
func imClampIndex(_ index: Int, count: Int) -> Int {
    guard count > 0 else { return 0 }
    return min(max(0, index), count - 1)
}
