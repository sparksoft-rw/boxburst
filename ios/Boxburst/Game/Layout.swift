import CoreGraphics

/// Where things sit, in points on a 402x874 iPhone (y grows downward).
/// Other iPhones scale this canvas to fit.
enum Layout {
    static let canvas = CGSize(width: 402, height: 874)

    static let cell: CGFloat = 44
    static let gap: CGFloat = 3
    static let tile: CGFloat = 41
    static let boardSide: CGFloat = 352
    static let boardLeft: CGFloat = 25
    static let boardTop: CGFloat = 236
    static let boardMargin: CGFloat = 7

    static let trayY: CGFloat = 655
    static let trayScale: CGFloat = 0.55
    static let slotSpacing: CGFloat = 122
    /// The part of the screen where a touch can pick up a piece.
    static let trayTouch = CGRect(x: 0, y: 598, width: 402, height: 132)

    static let powerUps = CGRect(x: 0, y: 735, width: 402, height: 70)

    /// How far a dragged piece floats above the finger.
    static let lift: CGFloat = 70

    static let hudY: CGFloat = 97
    static let scoreY: CGFloat = 190

    /// The invisible HOOK MODE button.
    static let hookButton = CGRect(x: 12, y: 64, width: 44, height: 44)

    static var boardCenter: CGPoint {
        CGPoint(x: boardLeft + boardSide / 2, y: boardTop + boardSide / 2)
    }

    static func slot(_ index: Int) -> CGPoint {
        CGPoint(x: canvas.width / 2 + CGFloat(index - 1) * slotSpacing, y: trayY)
    }

    static func nearestSlot(to point: CGPoint) -> Int {
        let raw = (point.x - canvas.width / 2) / slotSpacing + 1
        return min(2, max(0, Int(raw.rounded())))
    }

    static func center(of cell: Cell) -> CGPoint {
        CGPoint(
            x: boardLeft + (CGFloat(cell.col) + 0.5) * Layout.cell,
            y: boardTop + (CGFloat(cell.row) + 0.5) * Layout.cell
        )
    }

    /// The space a piece covers at board size.
    static func frame(of piece: Piece, at placement: Placement) -> CGRect {
        CGRect(
            x: boardLeft + CGFloat(placement.col) * cell,
            y: boardTop + CGFloat(placement.row) * cell,
            width: CGFloat(piece.cols) * cell,
            height: CGFloat(piece.rows) * cell
        )
    }

    /// Where the finger must be to hold a piece exactly over a spot.
    static func finger(for piece: Piece, at placement: Placement) -> CGPoint {
        let area = Layout.frame(of: piece, at: placement)
        return CGPoint(x: area.midX, y: area.maxY + lift)
    }

    /// The centre of a piece held by a finger.
    static func heldCenter(of piece: Piece, finger: CGPoint) -> CGPoint {
        CGPoint(x: finger.x, y: finger.y - lift - CGFloat(piece.rows) * cell / 2)
    }

    /// Goal counters sit side by side where the score would be.
    static func goal(_ index: Int, of count: Int) -> CGPoint {
        let offset = CGFloat(index) - CGFloat(count - 1) / 2
        return CGPoint(x: canvas.width / 2 + offset * 128, y: scoreY)
    }

    static let goalIconOffset: CGFloat = -26

    /// SpriteKit's y axis points up.
    static func flip(_ point: CGPoint) -> CGPoint {
        CGPoint(x: point.x, y: canvas.height - point.y)
    }
}
