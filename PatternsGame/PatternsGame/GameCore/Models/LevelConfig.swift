import Foundation

struct LevelConfig: Codable, Equatable {
    let level: Int
    let difficulty: GameDifficulty
    let targetLength: Int
    let distractorCount: Int
    let timeLimit: TimeInterval
    let rewardTime: TimeInterval
    let hintLimit: Int
    let mistakeLimit: Int
    let puzzleSeed: Int

    static func make(level: Int, difficulty: GameDifficulty, puzzleSeed: Int? = nil) -> LevelConfig {
        let baseLength = difficulty.baseLength + min(level / difficulty.lengthStep, difficulty.lengthCap)
        let distractors = difficulty.baseDistractors + max(0, level - difficulty.distractorStart) / difficulty.distractorStep
        let time = max(difficulty.minimumTime, difficulty.baseTime - TimeInterval(level) * difficulty.timeDrain)
        return LevelConfig(
            level: level,
            difficulty: difficulty,
            targetLength: baseLength,
            distractorCount: min(distractors, difficulty.distractorCap),
            timeLimit: time,
            rewardTime: difficulty.rewardTime,
            hintLimit: difficulty.hintLimit,
            mistakeLimit: difficulty.mistakeLimit,
            puzzleSeed: puzzleSeed ?? level
        )
    }
}

struct GameDifficulty: Codable, Equatable {
    let name: String
    let baseLength: Int
    let lengthStep: Int
    let lengthCap: Int
    let baseDistractors: Int
    let distractorStart: Int
    let distractorStep: Int
    let distractorCap: Int
    let baseTime: TimeInterval
    let minimumTime: TimeInterval
    let timeDrain: TimeInterval
    let rewardTime: TimeInterval
    let hintLimit: Int
    let mistakeLimit: Int

    static func story() -> GameDifficulty {
        GameDifficulty(name: "Story", baseLength: 3, lengthStep: 6, lengthCap: 3, baseDistractors: 1, distractorStart: 8, distractorStep: 6, distractorCap: 4, baseTime: 180, minimumTime: 90, timeDrain: 1, rewardTime: 5, hintLimit: 3, mistakeLimit: 5)
    }

    static func challenge() -> GameDifficulty {
        GameDifficulty(name: "Challenge", baseLength: 4, lengthStep: 4, lengthCap: 4, baseDistractors: 2, distractorStart: 1, distractorStep: 4, distractorCap: 5, baseTime: 180, minimumTime: 60, timeDrain: 2, rewardTime: 5, hintLimit: 2, mistakeLimit: 3)
    }

    static func chaos() -> GameDifficulty {
        GameDifficulty(name: "Chaos", baseLength: 4, lengthStep: 5, lengthCap: 3, baseDistractors: 3, distractorStart: 1, distractorStep: 3, distractorCap: 6, baseTime: 150, minimumTime: 75, timeDrain: 1.5, rewardTime: 4, hintLimit: 2, mistakeLimit: 4)
    }
}
