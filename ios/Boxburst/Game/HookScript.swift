import Foundation

/// HOOK MODE: a filmed run, written as timed steps. Edit the numbers to change the video.
enum HookStep {
    /// The touch dot glides to a tray slot (the first one makes it land there).
    case dotTo(slot: Int, seconds: Double)
    /// The dot lifts the piece it is on.
    case pickUp
    /// The dot drags the piece over a spot on the board.
    case dragTo(Placement, seconds: Double)
    /// The dot lets go.
    case drop
    /// The dot fades away.
    case hideDot
    case wait(seconds: Double)
    /// Three new pieces pop into the tray.
    case deal([Piece])

    var seconds: Double {
        switch self {
        case .dotTo(_, let seconds), .dragTo(_, let seconds), .wait(let seconds): seconds
        case .pickUp, .drop, .hideDot, .deal: 0
        }
    }
}

enum HookScript {
    static let demo = DemoBoards.hook

    // Zero-based rows and columns.
    private static let yellow = Placement(trayIndex: 0, row: 4, col: 4)
    private static let teal = Placement(trayIndex: 2, row: 4, col: 5)
    private static let red = Placement(trayIndex: 1, row: 1, col: 5)

    /// The comments are seconds from the tap.
    static let steps: [HookStep] = [
        .wait(seconds: 0.30),
        .dotTo(slot: 0, seconds: 0.10),         // 0.40 lands
        .wait(seconds: 0.10),
        .pickUp,                                // 0.50
        .dragTo(yellow, seconds: 0.65),
        .drop,                                  // 1.15 Sweet!, COMBO x2
        .wait(seconds: 0.25),
        .dotTo(slot: 2, seconds: 0.55),
        .pickUp,                                // 1.95
        .dragTo(teal, seconds: 0.50),
        .drop,                                  // 2.45 Nice!, COMBO x3
        .wait(seconds: 0.10),
        .dotTo(slot: 1, seconds: 0.40),
        .pickUp,                                // 2.95
        .dragTo(red, seconds: 0.55),
        .drop,                                  // 3.50 Clean Sweep!, COMBO x4
        .hideDot,
        .wait(seconds: 1.40),
        .deal(DemoBoards.hookNextTray)          // 4.90
    ]
}
