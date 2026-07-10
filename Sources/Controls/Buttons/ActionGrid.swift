import SwiftUI

/// The bottom-anchored menu layout for a screen's actions — the recipe every
/// scene's FAB menu hand-builds: a `Spacer` pushes a stack of tile rows to the
/// bottom of the screen, inset from the page edges. This is the container you
/// fill an `.imActionsOverlay` with; drop a few `IMActionGridRow`s inside.
///
/// ```swift
/// .imActionsOverlay(isPresented: $showMenu) {
///     IMActionGrid {
///         IMActionGridRow(
///             IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") { … },
///             IMActionGridButton(systemImage: "magnifyingglass", title: "Search") { … }
///         )
///         IMActionGridRow(
///             IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed") { … },
///             IMActionGridButton(systemImage: "bell", title: "Alerts") { … },
///             IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") { … }
///         )
///     }
/// }
/// ```
///
/// The outer recipe is fixed: rows are spaced by `spacing.md`, inset by
/// `spacing.lg` horizontally, and lifted `spacing.xxl` off the bottom edge so
/// the last row clears the home indicator.
public struct IMActionGrid<Rows: View>: View {
    /// The tile rows — one or more `IMActionGridRow`s, top to bottom.
    @ViewBuilder public let rows: Rows

    @Environment(\.imTokens) private var tokens

    /// Creates an action grid from a stack of `IMActionGridRow`s.
    public init(@ViewBuilder rows: () -> Rows) {
        self.rows = rows()
    }

    public var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(spacing: tokens.spacing.md) {
                rows
            }
            .padding(.horizontal, tokens.spacing.lg)
            .padding(.bottom, tokens.spacing.xxl)
        }
    }
}

// MARK: - IMActionGridRow

/// A single row of action tiles, holding **exactly 2, 3, or 4** tiles laid out
/// edge-to-edge with equal treatment (`spacing.md` between them). The
/// two/three/four-tile arity is enforced *structurally*: the only initializers
/// take exactly two, three, or four positional views — there is no one-tile
/// init and no array/variadic path, so a row with the wrong number of tiles
/// does not compile. This encodes the scene design rule ("rows hold 2, 3, or 4
/// tiles, never a lone tile") in the type system.
///
/// Tiles are normally `IMActionGridButton`s, which expand to fill their share
/// of the row, so N tiles split the width into N equal columns.
public struct IMActionGridRow<Content: View>: View {
    @Environment(\.imTokens) private var tokens
    private let content: Content

    public var body: some View {
        HStack(spacing: tokens.spacing.md) {
            content
        }
    }
}

extension IMActionGridRow {
    /// A row of exactly two tiles.
    public init<A: View, B: View>(
        _ a: A,
        _ b: B
    ) where Content == TupleView<(A, B)> {
        content = TupleView((a, b))
    }

    /// A row of exactly three tiles.
    public init<A: View, B: View, C: View>(
        _ a: A,
        _ b: B,
        _ c: C
    ) where Content == TupleView<(A, B, C)> {
        content = TupleView((a, b, c))
    }

    /// A row of exactly four tiles.
    public init<A: View, B: View, C: View, D: View>(
        _ a: A,
        _ b: B,
        _ c: C,
        _ d: D
    ) where Content == TupleView<(A, B, C, D)> {
        content = TupleView((a, b, c, d))
    }
}

// MARK: - Previews

private struct ActionGridPreviewContent: View {
    var body: some View {
        ZStack {
            IMTheme.Surface.page.ignoresSafeArea()
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") {},
                    IMActionGridButton(systemImage: "magnifyingglass", title: "Search") {}
                )
                IMActionGridRow(
                    IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed") {},
                    IMActionGridButton(systemImage: "bell", title: "Alerts") {},
                    IMActionGridButton(
                        systemImage: "rectangle.portrait.and.arrow.right",
                        title: "Exit"
                    ) {}
                )
            }
        }
    }
}

#Preview("IMActionGrid") {
    ActionGridPreviewContent()
}

#Preview("IMActionGrid · Dark") {
    ActionGridPreviewContent()
        .preferredColorScheme(.dark)
}
