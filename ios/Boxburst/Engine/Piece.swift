import Foundation

/// The seven block colours. Letters are used by the text boards in Data/.
enum BlockColor: String, CaseIterable, Hashable, Sendable {
    case red = "R"
    case orange = "O"
    case yellow = "Y"
    case green = "G"
    case teal = "C"
    case blue = "B"
    case purple = "P"
}

/// Something a block can carry in Journey levels.
enum GoalItem: String, CaseIterable, Hashable, Sendable {
    case star = "s"
    case diamond = "d"
}

struct Block: Hashable, Sendable {
    var color: BlockColor
    var item: GoalItem?

    init(_ color: BlockColor, item: GoalItem? = nil) {
        self.color = color
        self.item = item
    }
}

/// A zero-based cell. Row 0 is the top row, col 0 the left column.
struct Cell: Hashable, Sendable {
    var row: Int
    var col: Int

    init(_ row: Int, _ col: Int) {
        self.row = row
        self.col = col
    }
}

/// A shape: its cells, measured from its own top-left corner.
struct PieceShape: Hashable, Sendable {
    let name: String
    let cells: [Cell]
    let rows: Int
    let cols: Int
    /// The cells as bits (row * 8 + col) with the shape in the board's top-left corner.
    let mask: UInt64

    /// "X" marks a filled cell; rows are separated by "/". Example: "X./X./XX".
    init(_ name: String, _ drawing: String) {
        var cells: [Cell] = []
        let lines = drawing.split(separator: "/")
        for (row, line) in lines.enumerated() {
            for (col, mark) in line.enumerated() where mark == "X" {
                cells.append(Cell(row, col))
            }
        }
        var mask: UInt64 = 0
        for cell in cells {
            mask |= Engine.bit(cell.row, cell.col)
        }
        self.name = name
        self.cells = cells
        self.rows = lines.count
        self.cols = lines.map { $0.count }.max() ?? 0
        self.mask = mask
    }
}

/// A shape with a colour, as it sits in the tray.
struct Piece: Hashable, Sendable {
    let shape: PieceShape
    let color: BlockColor

    init(_ shape: PieceShape, _ color: BlockColor) {
        self.shape = shape
        self.color = color
    }

    var cells: [Cell] { shape.cells }
    var rows: Int { shape.rows }
    var cols: Int { shape.cols }
}

/// "Tray piece `trayIndex` with its top-left corner on (row, col)."
struct Placement: Hashable, Sendable {
    let trayIndex: Int
    let row: Int
    let col: Int
}
