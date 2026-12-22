import Foundation

/// An 8x8 grid of optional blocks. A value type: copying it is how you "undo".
struct Board: Hashable, Sendable {
    static let size = 8

    private var cells: [Block?]

    init() {
        cells = Array(repeating: nil, count: Board.size * Board.size)
    }

    /// Builds a board from 8 strings of colour letters ("." is empty).
    /// `items` is an optional second drawing: "s" star, "d" diamond.
    init(rows: [String], items: [String] = []) {
        self.init()
        for (row, line) in rows.prefix(Board.size).enumerated() {
            for (col, letter) in line.prefix(Board.size).enumerated() {
                guard let color = BlockColor(rawValue: String(letter)) else { continue }
                self[row, col] = Block(color)
            }
        }
        for (row, line) in items.prefix(Board.size).enumerated() {
            for (col, letter) in line.prefix(Board.size).enumerated() {
                guard let item = GoalItem(rawValue: String(letter)) else { continue }
                self[row, col]?.item = item
            }
        }
    }

    subscript(row: Int, col: Int) -> Block? {
        get { cells[row * Board.size + col] }
        set { cells[row * Board.size + col] = newValue }
    }

    subscript(cell: Cell) -> Block? {
        get { self[cell.row, cell.col] }
        set { self[cell.row, cell.col] = newValue }
    }

    var isEmpty: Bool { occupancy == 0 }

    /// The filled cells as bits: row * 8 + col.
    var occupancy: UInt64 {
        var bits: UInt64 = 0
        for index in cells.indices where cells[index] != nil {
            bits |= UInt64(1) << UInt64(index)
        }
        return bits
    }

    var filledCells: [Cell] {
        var result: [Cell] = []
        for index in cells.indices where cells[index] != nil {
            result.append(Cell(index / Board.size, index % Board.size))
        }
        return result
    }

    func count(of item: GoalItem) -> Int {
        cells.filter { $0?.item == item }.count
    }
}
