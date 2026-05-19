import Foundation

protocol PuzzleSessionDelegate: AnyObject {
    func puzzleSessionChanged(_ controller: PuzzleSessionController)
    func puzzleSessionCompleted(_ controller: PuzzleSessionController, stars: Int)
    func puzzleSessionFailed(_ controller: PuzzleSessionController, message: String)
}

final class PuzzleSessionController {
    weak var delegate: PuzzleSessionDelegate?

    private let session: GameSession
    private let factory: PuzzleFactory
    private let progressStorage: FileStorage<LevelProgress>
    private var timerTask: Task<Void, Never>?

    init(session: GameSession, factory: PuzzleFactory, progressStorage: FileStorage<LevelProgress>) {
        self.session = session
        self.factory = factory
        self.progressStorage = progressStorage
    }

    func progressLoaded() throws {
        session.progress = try progressStorage.valueRead(defaultValue: .fresh())
    }

    func puzzleStarted(level: Int, mode: GameMode) throws {
        if mode == .story && level > session.progress.unlockedLevel {
            throw GameError.levelLocked(level)
        }
        let carriedSeconds = session.secondsRemaining
        let carriedScore = session.score
        timerTask?.cancel()
        session.mode = mode
        session.currentLevel = level
        session.hintsUsed = 0
        session.mistakes = 0
        session.score = mode == .challenge && session.challengeStreak > 0 ? carriedScore : 0
        session.lastSolvedRule = nil
        if mode != .challenge { session.challengeStreak = 0 }
        let difficulty: GameDifficulty = mode == .challenge ? .challenge() : mode == .chaos ? .chaos() : .story()
        let config = LevelConfig.make(level: level, difficulty: difficulty, puzzleSeed: puzzleSeedMade(mode: mode, level: level))
        session.secondsRemaining = mode == .challenge && session.challengeStreak > 0 ? carriedSeconds : config.timeLimit
        session.board = factory.puzzleMade(config: config, mode: mode)
        session.message = session.board?.prompt ?? "Find the pattern."
        if mode != .story { timerStarted() }
        delegate?.puzzleSessionChanged(self)
    }

    func tileSelected(tileID: UUID) {
        session.selectedTileID = tileID
        delegate?.puzzleSessionChanged(self)
    }

    func tilePlaced(slotIndex: Int) throws {
        guard let tileID = session.selectedTileID else { return }
        try session.board?.tilePlaced(tileID: tileID, slotIndex: slotIndex)
        session.selectedTileID = nil
        delegate?.puzzleSessionChanged(self)
    }

    func tileReturned(tileID: UUID) throws {
        try session.board?.tileReturned(tileID: tileID)
        delegate?.puzzleSessionChanged(self)
    }

    func tileInspected(tileID: UUID) {
        guard let board = session.board else { return }
        let tiles = board.pool + board.slots.compactMap { $0 }
        guard let tile = tiles.first(where: { $0.id == tileID }) else { return }
        session.message = "\(tile.title): \(tile.kind.inspectText). Clue: \(board.clue)"
        delegate?.puzzleSessionChanged(self)
    }

    func answerSubmitted() async throws {
        guard var board = session.board else { throw GameError.puzzleInvalid("Missing board") }
        if board.answerChecked() {
            session.board = board
            session.score += session.starCount * 100
            if session.mode == .challenge {
                session.challengeStreak += 1
                session.secondsRemaining += LevelConfig.make(level: session.currentLevel, difficulty: .challenge()).rewardTime
                session.progress.challengeCompleted(streak: session.challengeStreak, rule: board.rule)
            } else {
                session.progress.levelCompleted(level: session.currentLevel, stars: session.starCount, rule: board.rule)
            }
            session.lastSolvedRule = board.rule
            try await progressStorage.valueWritten(session.progress)
            let streakLine = session.mode == .challenge ? "\nStreak \(session.challengeStreak). Best \(session.progress.bestChallengeStreak)." : ""
            session.overlay = OverlayState(title: "Pattern Solved", body: "\(session.starCount) stars earned.\(streakLine)\n\n\(board.explanation)", actionTitle: session.mode == .challenge ? "Next Puzzle" : "Continue")
            delegate?.puzzleSessionCompleted(self, stars: session.starCount)
        } else {
            session.board = board
            session.mistakes += 1
            session.message = feedbackMade(board: board)
            delegate?.puzzleSessionFailed(self, message: session.message)
        }
        delegate?.puzzleSessionChanged(self)
    }

    func hintRequested() {
        guard var board = session.board else { return }
        session.hintsUsed += 1
        if session.hintsUsed >= 3 {
            board.correctTileLocked()
            session.message = "Relation path: \(board.explanation)"
        } else if session.hintsUsed == 2 {
            _ = board.answerChecked()
            session.message = "Anchor mark: start from \(board.answer.first?.title ?? "the first tile")."
        } else {
            _ = board.answerChecked()
            session.message = "Rule family: \(board.rule.title). \(board.rule.codexText)"
        }
        session.board = board
        delegate?.puzzleSessionChanged(self)
    }

    func overlayDismissed() {
        session.overlay = nil
        delegate?.puzzleSessionChanged(self)
    }

    private func timerStarted() {
        timerTask = Task { [weak self] in
            while Task.isCancelled == false {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                await self?.secondsTicked()
                await Task.yield()
            }
        }
    }

    private func puzzleSeedMade(mode: GameMode, level: Int) -> Int {
        mode == .story ? level : Int.random(in: 0..<Int.max)
    }

    @MainActor
    private func secondsTicked() {
        guard session.secondsRemaining > 0 else { return }
        session.secondsRemaining -= 1
        if let board = session.board, board.specialRule == .rotating, Int(session.secondsRemaining).isMultiple(of: 10) {
            session.message = "Rotation pulse: re-check the clue before placing the next tile."
        }
        delegate?.puzzleSessionChanged(self)
        if session.secondsRemaining <= 0 {
            session.overlay = OverlayState(title: "Time Up", body: "Study the rule and try again.", actionTitle: "Retry")
            delegate?.puzzleSessionChanged(self)
        }
    }

    private func feedbackMade(board: PuzzleBoard) -> String {
        let wrongCount = board.wrongIndexes.count
        if board.slots.contains(where: { $0 == nil }) {
            return "The table is incomplete. Fill every carved slot before reading the rule."
        }
        if wrongCount == board.slots.count {
            return "Wrong family. Re-read the clue: \(board.clue)"
        }
        return "\(wrongCount) relation\(wrongCount == 1 ? "" : "s") break the pattern. Check the amber slots."
    }
}
