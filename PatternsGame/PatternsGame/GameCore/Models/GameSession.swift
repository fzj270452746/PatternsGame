import Foundation

final class GameSession {
    var mode: GameMode = .story
    var board: PuzzleBoard?
    var progress: LevelProgress = .fresh()
    var selectedTileID: UUID?
    var currentLevel: Int = 1
    var score: Int = 0
    var hintsUsed: Int = 0
    var mistakes: Int = 0
    var secondsRemaining: TimeInterval = 0
    var message: String = "Find the pattern."
    var overlay: OverlayState?
    var lastSolvedRule: PatternRule?
    var challengeStreak: Int = 0

    var starCount: Int {
        if hintsUsed == 0 && mistakes == 0 { return 3 }
        if hintsUsed <= 1 && mistakes <= 1 { return 2 }
        return 1
    }
}

enum GameMode: String, Codable {
    case story
    case challenge
    case chaos
}

struct OverlayState: Equatable {
    let title: String
    let body: String
    let actionTitle: String
}
