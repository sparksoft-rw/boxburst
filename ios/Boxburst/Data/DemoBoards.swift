import Foundation

/// A frozen moment of a game: used by HOOK MODE and the filming shortcuts.
struct DemoState {
    let board: Board
    let tray: [Piece]
    let score: Int
    let best: Int
    let streak: Streak
}

enum DemoBoards {
    /// The best score the app starts with, and returns to when the score is long-pressed.
    static let launchBest = 3602

    /// The score shown by the filming shortcut on the gear.
    static let filmedHighScore = 3640

    /// The board HOOK MODE plays: three drops, 8 lines, an empty board.
    static let hook = DemoState(
        board: Board(rows: [
            ".....GG.",
            "BBPPPGC.",
            "BBOPRRC.",
            "OOOYRRC.",
            "GGCC...P",
            "GGCC...P",
            "YYYRR.OP",
            ".....OO."
        ]),
        tray: [
            Piece(Pieces.rect2x3, .yellow),
            Piece(Pieces.square3, .red),
            Piece(Pieces.ell, .teal)
        ],
        score: 2140,
        best: launchBest,
        streak: Streak(count: 1, misses: 0)
    )

    /// The tray that pops in after the Clean Sweep.
    static let hookNextTray = [
        Piece(Pieces.bar4h, .blue),
        Piece(Pieces.square2, .orange),
        Piece(Pieces.tUp, .green)
    ]
}
