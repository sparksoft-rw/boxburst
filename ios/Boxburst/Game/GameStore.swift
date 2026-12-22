import Foundation
import Observation

/// What the store needs from whatever draws the board. `GameScene` is the real one.
@MainActor
protocol GameStage: AnyObject {
    /// Redraws everything from the store and cancels every running effect.
    func reload()
    func play(_ move: Move)
    func popInTray()
    func fly(_ placement: Placement, duration: Double)
    func greyOut()
}

/// The whole game state. One `place(_:)` for the finger, HOOK MODE and autoplay.
@MainActor
@Observable
final class GameStore {
    enum Mode: Equatable {
        case endless
        case journey(level: Int)
    }

    enum EndCard: Equatable {
        case gameOver
        case newHighScore
        case levelComplete
        case levelFailed
    }

    /// Waits, in seconds after a drop, for normal play. HOOK MODE never uses these.
    enum Wait {
        static let deal = 0.35
        static let dealAfterClear = 0.65
        static let beforeGrey = 0.7
        static let grey = 0.75
        static let levelDone = 1.25
    }

    private(set) var board = Board()
    private(set) var tray: [Piece?] = [nil, nil, nil]
    private(set) var score = 0
    private(set) var best: Int
    private(set) var streak = Streak()
    private(set) var mode: Mode = .endless
    private(set) var goals: [Goal] = []
    private(set) var endCard: EndCard?
    private(set) var completedLevels = Levels.doneAtLaunch
    /// True while a script, autoplay or an ending is running: the finger is ignored.
    private(set) var isInputLocked = false

    @ObservationIgnored weak var stage: GameStage?
    @ObservationIgnored private let records: BestScore
    @ObservationIgnored private var dealer = Dealer(seed: 1)
    @ObservationIgnored private var bestAtStart = 0
    @ObservationIgnored private var isScripted = false
    @ObservationIgnored private var isEnding = false
    /// Changes on every new game, so waits left over from the old one do nothing.
    @ObservationIgnored private var session = 0

    init(records: BestScore = BestScore()) {
        self.records = records
        best = records.value
    }

    var isJourney: Bool { mode != .endless }

    // MARK: Starting games

    func startEndless(seed: UInt64 = UInt64.random(in: 1...UInt64.max)) {
        begin(.endless, board: Board(), seed: seed)
        dealNow()
    }

    func startLevel(_ id: Int) {
        guard let level = Levels.level(id) else { return }
        begin(.journey(level: id), board: level.board, seed: level.seed)
        goals = level.goals
        dealNow()
    }

    func playAgain() {
        if case .journey(let id) = mode {
            startLevel(id)
        } else {
            startEndless()
        }
    }

    /// Fills the store with a frozen state and waits for a script to play it.
    func load(_ demo: DemoState) {
        begin(.endless, board: demo.board, seed: 1)
        tray = demo.tray
        score = demo.score
        best = demo.best
        bestAtStart = demo.best
        streak = demo.streak
        isScripted = true
        isInputLocked = true
        stage?.reload()
    }

    private func begin(_ newMode: Mode, board newBoard: Board, seed: UInt64) {
        session += 1
        mode = newMode
        board = newBoard
        tray = [nil, nil, nil]
        score = 0
        best = records.value
        bestAtStart = best
        streak = Streak()
        goals = []
        endCard = nil
        isInputLocked = false
        isScripted = false
        isEnding = false
        dealer = Dealer(seed: seed)
        stage?.reload()
    }

    // MARK: Playing

    /// The only way a piece ever lands on the board.
    @discardableResult
    func place(_ placement: Placement) -> Bool {
        guard endCard == nil, tray.indices.contains(placement.trayIndex) else { return false }
        guard let piece = tray[placement.trayIndex] else { return false }
        guard Engine.canPlace(piece, on: board, row: placement.row, col: placement.col) else { return false }

        let move = Engine.place(piece, at: placement, on: board, streak: streak)
        board = move.board
        tray[placement.trayIndex] = nil
        streak = move.streak
        score += move.points
        stage?.play(move)
        if !isScripted {
            recordBest()
            continueGame(after: move)
        }
        return true
    }

    /// Puts three new pieces in the tray.
    func deal(_ pieces: [Piece]) {
        tray = pieces.map { Optional($0) }
        stage?.popInTray()
    }

    /// Plays a plan by itself: each piece flies from the tray and lands through `place(_:)`.
    func autoplay(_ plan: [Placement], flight: Double = 0.25, gap: Double = 0.35) async {
        guard endCard == nil, !isInputLocked else { return }
        let current = session
        isInputLocked = true
        for placement in plan {
            stage?.fly(placement, duration: flight)
            try? await Task.sleep(for: .seconds(flight))
            guard session == current else { return }
            guard place(placement) else { break }
            try? await Task.sleep(for: .seconds(gap))
            guard session == current else { return }
        }
        if endCard == nil && !isEnding { isInputLocked = false }
    }

    /// Hands the board back to the player when a script is over.
    func finishScript() {
        guard isScripted else { return }
        isScripted = false
        isInputLocked = false
    }

    /// An item reached its counter in the HUD.
    func collect(_ item: GoalItem) {
        guard let index = goals.firstIndex(where: { $0.item == item }) else { return }
        goals[index].left = max(0, goals[index].left - 1)
    }

    // MARK: What happens next

    private func continueGame(after move: Move) {
        let isLevelWon = isJourney && GoalItem.allCases.allSatisfy { board.count(of: $0) == 0 }
        if isLevelWon {
            end(after: Wait.levelDone) { $0.finishLevel() }
        } else if tray.allSatisfy({ $0 == nil }) {
            after(move.lines.isEmpty ? Wait.deal : Wait.dealAfterClear) { $0.dealNow() }
        } else if !hasMove {
            runOutOfMoves()
        }
    }

    var hasMove: Bool {
        tray.contains { piece in
            guard let piece else { return false }
            return Engine.fitsAnywhere(piece, on: board)
        }
    }

    private func dealNow() {
        deal(dealer.deal(for: board))
    }

    private func runOutOfMoves() {
        end(after: Wait.beforeGrey) { store in
            store.stage?.greyOut()
            store.after(Wait.grey) { $0.showGameOver() }
        }
    }

    private func showGameOver() {
        if isJourney {
            endCard = .levelFailed
        } else {
            endCard = score > bestAtStart ? .newHighScore : .gameOver
        }
    }

    private func finishLevel() {
        if case .journey(let id) = mode {
            completedLevels = max(completedLevels, id)
        }
        endCard = .levelComplete
    }

    private func end(after seconds: Double, _ action: @escaping (GameStore) -> Void) {
        isEnding = true
        isInputLocked = true
        after(seconds, action)
    }

    private func after(_ seconds: Double, _ action: @escaping (GameStore) -> Void) {
        let current = session
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard let self, self.session == current else { return }
            action(self)
        }
    }

    // MARK: Best score

    private func recordBest() {
        guard !isJourney, score > best else { return }
        best = score
        records.record(score)
    }

    func resetBest() {
        records.reset(to: 0)
        best = 0
        bestAtStart = 0
    }

    // MARK: Filming

    /// Back to the first launch: a fresh board, the launch best, no score.
    func resetToLaunch() {
        records.reset(to: DemoBoards.launchBest)
        completedLevels = Levels.doneAtLaunch
        startEndless(seed: 1)
    }

    /// Jumps to the end of a game that just beat the best score.
    func filmHighScore() {
        startEndless(seed: 1)
        session += 1
        board = DemoBoards.hook.board
        score = DemoBoards.filmedHighScore
        best = DemoBoards.filmedHighScore
        bestAtStart = DemoBoards.launchBest
        isInputLocked = true
        stage?.reload()
        stage?.greyOut()
        after(Wait.grey) { $0.endCard = .newHighScore }
    }
}

/// The best score, the only game state kept between launches.
struct BestScore {
    private let key = "boxburst.best"

    var value: Int {
        UserDefaults.standard.object(forKey: key) as? Int ?? DemoBoards.launchBest
    }

    /// Only ever raises the saved score.
    func record(_ score: Int) {
        let saved = UserDefaults.standard.object(forKey: key) as? Int ?? 0
        UserDefaults.standard.set(max(saved, score), forKey: key)
    }

    func reset(to score: Int) {
        UserDefaults.standard.set(score, forKey: key)
    }
}
