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
/// the last row clears the home indicator. `tokens.actionGrid`
/// (`IMActionGridMetrics`) says where the rows land, for a view placed
/// beside them.
public struct IMActionGrid<Rows: View>: View {
    /// Where an action grid puts its rows under a token set.
    public typealias Metrics = IMActionGridMetrics

    /// The tile rows — one or more `IMActionGridRow`s, top to bottom.
    @ViewBuilder public let rows: Rows

    @Environment(\.imTokens) private var tokens

    /// Creates an action grid from a stack of `IMActionGridRow`s.
    public init(@ViewBuilder rows: () -> Rows) {
        self.rows = rows()
    }

    public var body: some View {
        let metrics = tokens.actionGrid
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(spacing: metrics.rowSpacing) {
                rows
            }
            .padding(.horizontal, metrics.sideInset)
            .padding(.bottom, metrics.bottomInset)
        }
    }
}

// MARK: - IMActionGridMetrics

/// Where `IMActionGrid` puts its rows of `IMActionGridButton` tiles, so a
/// view placed beside them — a card resting just above the bottom row, where
/// the menu would show it — reads the real layout instead of re-deriving it.
/// Rows count up from the bottom: row 0 is the bottom row. Heights are
/// measured up from the bottom of the grid's frame, which inside
/// `.imActionsOverlay` is the bottom of the safe area.
///
/// ```swift
/// @Environment(\.imTokens) private var tokens
///
/// card
///     .padding(.horizontal, tokens.actionGrid.sideInset)
///     .padding(.bottom, tokens.actionGrid.rowBottom(1))
/// ```
public struct IMActionGridMetrics: Sendable, Equatable {
    /// The inset from the leading and trailing edges to the rows: `spacing.lg`.
    public let sideInset: CGFloat
    /// The gap between two rows: `spacing.md`.
    public let rowSpacing: CGFloat
    /// The bottom row's height off the bottom edge: `spacing.xxl`.
    public let bottomInset: CGFloat

    /// The metrics `IMActionGrid` lays out by under `tokens`.
    public init(tokens: IMTokens) {
        sideInset = tokens.spacing.lg
        rowSpacing = tokens.spacing.md
        bottomInset = tokens.spacing.xxl
    }

    /// The height of row `row`'s bottom edge above the bottom edge, with 0
    /// the bottom row: `bottomInset + row × (tileHeight + rowSpacing)`.
    public func rowBottom(_ row: Int) -> CGFloat {
        bottomInset + CGFloat(row) * (IMTheme.ActionGrid.tileHeight + rowSpacing)
    }

    /// The height of row `row`'s top edge above the bottom edge, with 0 the
    /// bottom row: `rowBottom(row) + tileHeight`.
    public func rowTop(_ row: Int) -> CGFloat {
        rowBottom(row) + IMTheme.ActionGrid.tileHeight
    }
}

extension IMTokens {
    /// Where `IMActionGrid` puts its rows under this token set.
    public var actionGrid: IMActionGridMetrics {
        IMActionGridMetrics(tokens: self)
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
    /// Read as a held item's VoiceOver actions (`.imHoldable(_:)`), not
    /// drawn: the row is then just its tiles, one action each.
    @Environment(\.imTilesAsActions) private var isActions
    private let content: Content

    public var body: some View {
        if isActions {
            content
        } else {
            HStack(spacing: tokens.spacing.md) {
                content
            }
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

struct ActionGridPreviewContent: View {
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
