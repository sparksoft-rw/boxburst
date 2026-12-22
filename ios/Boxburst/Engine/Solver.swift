import Foundation

extension Engine {
    /// Finds an order and a spot for every piece left in the tray, counting the clears
    /// between moves. Prefers a plan that empties the board, then the most lines.
    /// Returns nil when no order places them all.
    ///
    /// `anyPlan: true` stops at the first plan that works (used to check fair deals).
    static func solve(_ board: Board, _ tray: [Piece?], anyPlan: Bool = false) -> [Placement]? {
        var search = Search(tray: tray, anyPlan: anyPlan)
        search.run(bits: board.occupancy, left: Array(tray.indices).filter { tray[$0] != nil })
        return search.best
    }
}

private struct Search {
    let shapes: [PieceShape?]
    let anyPlan: Bool
    var best: [Placement]?
    var bestLines = -1
    var bestSweeps = false
    var isDone = false
    var path: [Placement] = []

    init(tray: [Piece?], anyPlan: Bool) {
        self.shapes = tray.map { $0?.shape }
        self.anyPlan = anyPlan
    }

    mutating func run(bits: UInt64, left: [Int]) {
        guard !left.isEmpty else { return }
        step(bits: bits, left: left, lines: 0)
    }

    private mutating func step(bits: UInt64, left: [Int], lines: Int) {
        if left.isEmpty {
            finish(bits: bits, lines: lines)
            return
        }
        if best != nil && !canImprove(bits: bits, left: left, lines: lines) { return }
        for index in left {
            guard let shape = shapes[index] else { continue }
            let rest = left.filter { $0 != index }
            for row in 0...(Board.size - shape.rows) {
                for col in 0...(Board.size - shape.cols) {
                    let mask = Engine.mask(shape, row: row, col: col)
                    if bits & mask != 0 { continue }
                    let result = Search.clear(bits | mask)
                    path.append(Placement(trayIndex: index, row: row, col: col))
                    step(bits: result.bits, left: rest, lines: lines + result.lines)
                    path.removeLast()
                    if isDone { return }
                }
            }
        }
    }

    private mutating func finish(bits: UInt64, lines: Int) {
        let sweeps = bits == 0
        let isBetter: Bool
        if sweeps != bestSweeps {
            isBetter = sweeps
        } else {
            isBetter = lines > bestLines
        }
        guard best == nil || isBetter else { return }
        best = path
        bestLines = lines
        bestSweeps = sweeps
        isDone = anyPlan
    }

    /// An optimistic look ahead: a line can only be completed if the pieces left are
    /// long enough to fill its gaps, and the board can only empty if every filled cell
    /// lies on such a line.
    private func canImprove(bits: UInt64, left: [Int], lines: Int) -> Bool {
        var width = 0
        var height = 0
        for index in left {
            width += shapes[index]?.cols ?? 0
            height += shapes[index]?.rows ?? 0
        }
        var possible = 0
        var reach: UInt64 = 0
        for index in 0..<Board.size {
            let row = Engine.rowMask(index)
            let rowGaps = 8 - (bits & row).nonzeroBitCount
            if rowGaps <= width {
                possible += 1 + (width - rowGaps) / 8
                reach |= row
            }
            let col = Engine.colMask(index)
            let colGaps = 8 - (bits & col).nonzeroBitCount
            if colGaps <= height {
                possible += 1 + (height - colGaps) / 8
                reach |= col
            }
        }
        let couldSweep = bits & ~reach == 0
        if couldSweep && !bestSweeps { return true }
        if !couldSweep && bestSweeps { return false }
        return lines + possible > bestLines
    }

    private static func clear(_ bits: UInt64) -> (bits: UInt64, lines: Int) {
        var gone: UInt64 = 0
        var lines = 0
        for index in 0..<Board.size {
            let row = Engine.rowMask(index)
            if bits & row == row {
                gone |= row
                lines += 1
            }
            let col = Engine.colMask(index)
            if bits & col == col {
                gone |= col
                lines += 1
            }
        }
        return (bits & ~gone, lines)
    }
}
