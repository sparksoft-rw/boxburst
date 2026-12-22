import Foundation

/// Every shape in the game. Add one line here to add a piece.
enum Pieces {
    static let single = PieceShape("1x1", "X")

    static let bar2h = PieceShape("1x2", "XX")
    static let bar2v = PieceShape("2x1", "X/X")
    static let bar3h = PieceShape("1x3", "XXX")
    static let bar3v = PieceShape("3x1", "X/X/X")
    static let bar4h = PieceShape("1x4", "XXXX")
    static let bar4v = PieceShape("4x1", "X/X/X/X")
    static let bar5h = PieceShape("1x5", "XXXXX")
    static let bar5v = PieceShape("5x1", "X/X/X/X/X")

    static let square2 = PieceShape("2x2", "XX/XX")
    static let square3 = PieceShape("3x3", "XXX/XXX/XXX")
    static let rect2x3 = PieceShape("2x3", "XXX/XXX")
    static let rect3x2 = PieceShape("3x2", "XX/XX/XX")

    static let corners3 = [
        PieceShape("corner tl", "XX/X."),
        PieceShape("corner tr", "XX/.X"),
        PieceShape("corner bl", "X./XX"),
        PieceShape("corner br", ".X/XX")
    ]

    static let corners5 = [
        PieceShape("big corner tl", "XXX/X../X.."),
        PieceShape("big corner tr", "XXX/..X/..X"),
        PieceShape("big corner bl", "X../X../XXX"),
        PieceShape("big corner br", "..X/..X/XXX")
    ]

    static let tUp = PieceShape("T up", ".X./XXX")
    static let tees = [
        tUp,
        PieceShape("T down", "XXX/.X."),
        PieceShape("T right", "X./XX/X."),
        PieceShape("T left", ".X/XX/.X")
    ]

    static let snakes = [
        PieceShape("S flat", ".XX/XX."),
        PieceShape("S tall", "X./XX/.X"),
        PieceShape("Z flat", "XX./.XX"),
        PieceShape("Z tall", ".X/XX/X.")
    ]

    static let ell = PieceShape("L", "X./X./XX")
    static let ells = [
        ell,
        PieceShape("L right", "XXX/X.."),
        PieceShape("L down", "XX/.X/.X"),
        PieceShape("L left", "..X/XXX"),
        PieceShape("J", ".X/.X/XX"),
        PieceShape("J right", "X../XXX"),
        PieceShape("J down", "XX/X./X."),
        PieceShape("J left", "XXX/..X")
    ]

    static let bars = [bar2h, bar2v, bar3h, bar3v, bar4h, bar4v, bar5h, bar5v]
    static let boxes = [square2, square3, rect2x3, rect3x2]

    static let all: [PieceShape] = [single] + bars + boxes + corners3 + corners5 + tees + snakes + ells
}
