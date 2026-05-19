import Foundation

struct LevelProgress: Codable, Equatable {
    var unlockedLevel: Int
    var starsByLevel: [Int: Int]
    var bestChallengeStreak: Int
    var puzzlesSolved: Int
    var perfectRuns: Int
    var unlockedRules: Set<PatternRule>

    var playerLevel: Int {
        max(1, 1 + experience / 120)
    }

    var experience: Int {
        puzzlesSolved * 18 + totalStars * 12 + bestChallengeStreak * 8 + perfectRuns * 20
    }

    var totalStars: Int {
        starsByLevel.values.reduce(0, +)
    }

    var achievementStates: [AchievementState] {
        AchievementKind.allCases.map { AchievementState(kind: $0, unlocked: $0.unlocked(progress: self), progressText: $0.progressText(progress: self)) }
    }

    static func fresh() -> LevelProgress {
        LevelProgress(unlockedLevel: 1, starsByLevel: [:], bestChallengeStreak: 0, puzzlesSolved: 0, perfectRuns: 0, unlockedRules: [])
    }

    enum CodingKeys: String, CodingKey {
        case unlockedLevel
        case starsByLevel
        case bestChallengeStreak
        case puzzlesSolved
        case perfectRuns
        case unlockedRules
    }

    init(unlockedLevel: Int, starsByLevel: [Int: Int], bestChallengeStreak: Int, puzzlesSolved: Int, perfectRuns: Int, unlockedRules: Set<PatternRule>) {
        self.unlockedLevel = unlockedLevel
        self.starsByLevel = starsByLevel
        self.bestChallengeStreak = bestChallengeStreak
        self.puzzlesSolved = puzzlesSolved
        self.perfectRuns = perfectRuns
        self.unlockedRules = unlockedRules
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        unlockedLevel = try container.decode(Int.self, forKey: .unlockedLevel)
        starsByLevel = try container.decode([Int: Int].self, forKey: .starsByLevel)
        bestChallengeStreak = try container.decode(Int.self, forKey: .bestChallengeStreak)
        puzzlesSolved = try container.decode(Int.self, forKey: .puzzlesSolved)
        perfectRuns = try container.decode(Int.self, forKey: .perfectRuns)
        unlockedRules = try container.decodeIfPresent(Set<PatternRule>.self, forKey: .unlockedRules) ?? []
    }

    mutating func levelCompleted(level: Int, stars: Int, rule: PatternRule) {
        starsByLevel[level] = max(starsByLevel[level] ?? 0, stars)
        unlockedLevel = max(unlockedLevel, min(level + 1, 30))
        puzzlesSolved += 1
        unlockedRules.insert(rule)
        if stars == 3 { perfectRuns += 1 }
    }

    mutating func challengeCompleted(streak: Int, rule: PatternRule) {
        bestChallengeStreak = max(bestChallengeStreak, streak)
        puzzlesSolved += 1
        unlockedRules.insert(rule)
    }

    func ruleUnlocked(_ rule: PatternRule) -> Bool {
        unlockedRules.contains(rule)
    }
}

enum AchievementKind: String, Codable, CaseIterable {
    case firstPattern
    case tenPatterns
    case perfectFive
    case chapterOneClear
    case challengeTen
    case codexScholar

    var title: String {
        switch self {
        case .firstPattern: "First Read"
        case .tenPatterns: "Table Regular"
        case .perfectFive: "Clean Hands"
        case .chapterOneClear: "Basic Cabinet Clear"
        case .challengeTen: "Rush Chain"
        case .codexScholar: "Codex Scholar"
        }
    }

    var body: String {
        switch self {
        case .firstPattern: "Solve your first pattern."
        case .tenPatterns: "Solve ten puzzles across any mode."
        case .perfectFive: "Earn five perfect clears."
        case .chapterOneClear: "Clear the first ten journey levels."
        case .challengeTen: "Reach a challenge streak of ten."
        case .codexScholar: "Unlock eight rule cards."
        }
    }

    func unlocked(progress: LevelProgress) -> Bool {
        switch self {
        case .firstPattern: progress.puzzlesSolved >= 1
        case .tenPatterns: progress.puzzlesSolved >= 10
        case .perfectFive: progress.perfectRuns >= 5
        case .chapterOneClear: progress.unlockedLevel > 10
        case .challengeTen: progress.bestChallengeStreak >= 10
        case .codexScholar: progress.unlockedRules.count >= 8
        }
    }

    func progressText(progress: LevelProgress) -> String {
        switch self {
        case .firstPattern: "\(min(progress.puzzlesSolved, 1))/1"
        case .tenPatterns: "\(min(progress.puzzlesSolved, 10))/10"
        case .perfectFive: "\(min(progress.perfectRuns, 5))/5"
        case .chapterOneClear: "\(min(max(0, progress.unlockedLevel - 1), 10))/10"
        case .challengeTen: "\(min(progress.bestChallengeStreak, 10))/10"
        case .codexScholar: "\(min(progress.unlockedRules.count, 8))/8"
        }
    }
}

struct AchievementState: Equatable {
    let kind: AchievementKind
    let unlocked: Bool
    let progressText: String
}
