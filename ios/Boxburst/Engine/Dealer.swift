import Foundation

/// A small seeded generator (SplitMix64), so a level deals the same trays every time.
struct SeededRandom: Sendable {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state = state &+ 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    mutating func index(below count: Int) -> Int {
        Int(next() % UInt64(count))
    }
}

/// Deals trays of three pieces that can always all be placed.
struct Dealer: Sendable {
    private var random: SeededRandom

    init(seed: UInt64) {
        random = SeededRandom(seed: seed)
    }

    mutating func deal(for board: Board) -> [Piece] {
        for _ in 0..<60 {
            let tray = [randomPiece(), randomPiece(), randomPiece()]
            if Engine.solve(board, tray, anyPlan: true) != nil { return tray }
        }
        // Single cells always fit: filling the last gap of a line clears it.
        let colors: [BlockColor] = [.teal, .orange, .purple]
        return colors.map { Piece(Pieces.single, $0) }
    }

    private mutating func randomPiece() -> Piece {
        let shape = Pieces.all[random.index(below: Pieces.all.count)]
        let color = BlockColor.allCases[random.index(below: BlockColor.allCases.count)]
        return Piece(shape, color)
    }
}
