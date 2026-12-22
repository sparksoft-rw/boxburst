import Foundation

/// Consecutive clearing moves. Survives two placements without a clear.
struct Streak: Hashable, Sendable {
    var count = 0
    var misses = 0

    func after(clear: Bool) -> Streak {
        if clear { return Streak(count: count + 1, misses: 0) }
        if misses >= 2 { return Streak() }
        return Streak(count: count, misses: misses + 1)
    }
}

struct ClearedLines: Hashable, Sendable {
    var rows: [Int] = []
    var cols: [Int] = []

    var count: Int { rows.count + cols.count }
    var isEmpty: Bool { count == 0 }

    /// Every cell on the lines, each listed once.
    var cells: [Cell] {
        var seen = Set<Cell>()
        var result: [Cell] = []
        for row in rows {
            for col in 0..<Board.size where seen.insert(Cell(row, col)).inserted {
                result.append(Cell(row, col))
            }
        }
        for col in cols {
            for row in 0..<Board.size where seen.insert(Cell(row, col)).inserted {
                result.append(Cell(row, col))
            }
        }
        return result
    }
}

/// Everything that happened in one placement.
struct Move: Sendable {
    let piece: Piece
    let placement: Placement
    /// The board after the piece landed and full lines were cleared.
    let board: Board
    let lines: ClearedLines
    /// The blocks that were cleared (the new piece's cells included).
    let cleared: [Cell: Block]
    let points: Int
    let streak: Streak
    /// True when a clear left the board empty.
    let isSweep: Bool
}

/// The rules. Pure functions: no UI, no clocks, no randomness.
enum Engine {
    static let sweepBonus = 300
    static let linePoints = [0, 10, 20, 60, 120, 200, 300]

    static func points(forLines count: Int) -> Int {
        if count < linePoints.count { return linePoints[count] }
        let extra = count - (linePoints.count - 1)
        return linePoints[linePoints.count - 1] + extra * 100
    }

    static func canPlace(_ piece: Piece, on board: Board, row: Int, col: Int) -> Bool {
        fits(piece.shape, on: board.occupancy, row: row, col: col)
    }

    static func fitsAnywhere(_ piece: Piece, on board: Board) -> Bool {
        let bits = board.occupancy
        for row in 0..<Board.size {
            for col in 0..<Board.size where fits(piece.shape, on: bits, row: row, col: col) {
                return true
            }
        }
        return false
    }

    /// The rows and columns that dropping `piece` here would complete.
    static func lines(placing piece: Piece, on board: Board, row: Int, col: Int) -> ClearedLines {
        let bits = board.occupancy | mask(piece.shape, row: row, col: col)
        return fullLines(in: bits)
    }

    /// Drops a piece. Call `canPlace` first.
    static func place(_ piece: Piece, at placement: Placement, on board: Board, streak: Streak) -> Move {
        var next = board
        for cell in piece.cells {
            next[placement.row + cell.row, placement.col + cell.col] = Block(piece.color)
        }
        let lines = fullLines(in: next.occupancy)
        var cleared: [Cell: Block] = [:]
        for cell in lines.cells {
            cleared[cell] = next[cell]
            next[cell] = nil
        }
        let newStreak = streak.after(clear: !lines.isEmpty)
        let isSweep = !lines.isEmpty && next.isEmpty
        var points = piece.cells.count
        if !lines.isEmpty {
            points += Engine.points(forLines: lines.count) * newStreak.count
        }
        if isSweep {
            points += sweepBonus
        }
        return Move(
            piece: piece,
            placement: placement,
            board: next,
            lines: lines,
            cleared: cleared,
            points: points,
            streak: newStreak,
            isSweep: isSweep
        )
    }

    // MARK: Bits

    static func bit(_ row: Int, _ col: Int) -> UInt64 {
        UInt64(1) << UInt64(row * 8 + col)
    }

    static func mask(_ shape: PieceShape, row: Int, col: Int) -> UInt64 {
        shape.mask << UInt64(row * 8 + col)
    }

    static func fits(_ shape: PieceShape, on bits: UInt64, row: Int, col: Int) -> Bool {
        guard row >= 0, col >= 0 else { return false }
        guard row + shape.rows <= Board.size, col + shape.cols <= Board.size else { return false }
        return bits & mask(shape, row: row, col: col) == 0
    }

    static func rowMask(_ row: Int) -> UInt64 {
        UInt64(0xFF) << UInt64(row * 8)
    }

    static func colMask(_ col: Int) -> UInt64 {
        UInt64(0x0101_0101_0101_0101) << UInt64(col)
    }

    static func fullLines(in bits: UInt64) -> ClearedLines {
        var lines = ClearedLines()
        for index in 0..<Board.size {
            if bits & rowMask(index) == rowMask(index) { lines.rows.append(index) }
            if bits & colMask(index) == colMask(index) { lines.cols.append(index) }
        }
        return lines
    }
}
