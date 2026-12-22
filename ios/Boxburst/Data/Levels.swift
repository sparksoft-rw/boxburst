import Foundation

/// One Journey level. The goals are simply the items drawn on the board.
struct Level: Identifiable {
    let id: Int
    let board: Board
    /// The same seed always deals the same trays.
    let seed: UInt64

    init(id: Int, seed: UInt64, rows: [String], items: [String]) {
        self.id = id
        self.seed = seed
        self.board = Board(rows: rows, items: items)
    }

    /// Goals in HUD order, leaving out items this level doesn't use.
    var goals: [Goal] {
        GoalItem.allCases.compactMap { item in
            let count = board.count(of: item)
            return count > 0 ? Goal(item: item, left: count) : nil
        }
    }
}

struct Goal: Identifiable, Equatable {
    let item: GoalItem
    var left: Int

    var id: GoalItem { item }
}

/// `rows`: colour letters, "." empty. `items`: "s" puts a star on that block, "d" a diamond.
/// Add a level to `all` and it unlocks on the path.
enum Levels {
    /// How many nodes the path shows; the ones without a level stay locked.
    static let pathLength = 20

    /// Levels already finished at launch, so the path has something to show.
    static let doneAtLaunch = 2

    static let all: [Level] = [
        Level(
            id: 1,
            seed: 11,
            rows: [
                "........",
                "........",
                "........",
                "........",
                "........",
                "GG.GGG.G",
                "BBB..BBB",
                "Y.YYYY.Y"
            ],
            items: [
                "........",
                "........",
                "........",
                "........",
                "........",
                ".s..s...",
                "......s.",
                "........"
            ]
        ),
        Level(
            id: 2,
            seed: 22,
            rows: [
                "........",
                "........",
                "...PP...",
                "RR.PP.CC",
                "RR.PP.CC",
                "...PP...",
                "OOO..OOO",
                "OO.OO.OO"
            ],
            items: [
                "........",
                "........",
                "........",
                "s......s",
                ".......d",
                "...s....",
                ".d......",
                "...s...."
            ]
        ),
        Level(
            id: 3,
            seed: 33,
            rows: [
                "........",
                "..Y..Y..",
                ".YY..YY.",
                "BBB..BBB",
                "PP.PP.PP",
                "GGG..GGG",
                ".CC..CC.",
                "..R..R.."
            ],
            items: [
                "........",
                "..s.....",
                "......d.",
                "s......s",
                "...d....",
                ".s....d.",
                "..d.....",
                ".....s.."
            ]
        )
    ]

    static func level(_ id: Int) -> Level? {
        all.first { $0.id == id }
    }
}
