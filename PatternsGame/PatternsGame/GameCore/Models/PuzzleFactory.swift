import Foundation

struct PuzzleFactory {
    func puzzleMade(config: LevelConfig, mode: GameMode) -> PuzzleBoard {
        let profile = profileMade(level: config.level, mode: mode, seed: config.puzzleSeed)
        let answer = answerMade(rule: profile.rule, specialRule: profile.specialRule, length: config.targetLength, level: config.puzzleSeed)
        let pool = poolMade(answer: answer, rule: profile.rule, count: config.distractorCount, level: config.puzzleSeed, mode: mode)
        return PuzzleBoard(
            level: config.level,
            rule: profile.rule,
            chapterTitle: profile.chapterTitle,
            clue: profile.clue,
            prompt: profile.prompt,
            explanation: profile.explanation,
            specialRule: profile.specialRule,
            answer: answer,
            pool: pool
        )
    }

    private func profileMade(level: Int, mode: GameMode, seed: Int) -> PatternProfile {
        let chapter = JourneyChapter.chapterMade(level: level)
        let rule = ruleSelected(level: level, mode: mode, chapter: chapter, seed: seed)
        let specialRule = specialRuleMade(level: level, mode: mode)
        let pressure = mode == .chaos ? "Decoys are part of the puzzle." : mode == .challenge ? "Fast read, clean placement." : chapter.subtitle
        return PatternProfile(
            rule: rule,
            specialRule: specialRule,
            chapterTitle: chapter.title,
            clue: clueMade(rule: rule, level: seed, specialRule: specialRule),
            prompt: "\(pressure) \(clueMade(rule: rule, level: seed, specialRule: specialRule))",
            explanation: explanationMade(rule: rule, level: seed, specialRule: specialRule)
        )
    }

    private func specialRuleMade(level: Int, mode: GameMode) -> SpecialRule {
        if mode == .chaos && level >= 24 && level.isMultiple(of: 4) { return .dualSequence }
        if mode == .challenge && level >= 10 && level.isMultiple(of: 5) { return .rotating }
        if level >= 24 && level.isMultiple(of: 6) { return .dualSequence }
        if level >= 21 && level.isMultiple(of: 5) { return .rotating }
        if level >= 16 && level.isMultiple(of: 4) { return .reverse }
        return .none
    }

    private func ruleSelected(level: Int, mode: GameMode, chapter: JourneyChapter, seed: Int) -> PatternRule {
        switch mode {
        case .story:
            return chapter.rules[(level - chapter.firstLevel) % chapter.rules.count]
        case .challenge:
            let rules = PatternRule.allCases
            return rules[positiveModulo((seed &* 3) &+ 1, rules.count)]
        case .chaos:
            let rules: [PatternRule] = [.brokenSet, .mirror, .hiddenIncrement, .suitRotation, .dragonCycle, .dualRule]
            return rules[positiveModulo(seed &+ 2, rules.count)]
        }
    }

    private func answerMade(rule: PatternRule, specialRule: SpecialRule, length: Int, level: Int) -> [MahjongTile] {
        if specialRule == .dualSequence {
            return dualSequenceMade(length: length, level: level)
        }
        let answer: [MahjongTile]
        switch rule {
        case .consecutive:
            answer = runMade(length: length, level: level, step: 1)
        case .suitRotation:
            let value = 1 + positiveModulo(level, 9)
            let suits = rotatedSuits(seed: level)
            answer = (0..<length).map { tileMade(suit: suits[$0 % suits.count], value: value) }
        case .mirror:
            answer = mirrorMade(length: length, level: level)
        case .odd:
            answer = parityMade(length: length, level: level, values: [1, 3, 5, 7, 9])
        case .even:
            answer = parityMade(length: length, level: level, values: [2, 4, 6, 8])
        case .dragonCycle:
            let dragons: [DragonKind] = [.red, .green, .white]
            let offset = positiveModulo(level, dragons.count)
            answer = (0..<length).map { MahjongTile(kind: .dragon(dragons[($0 + offset) % dragons.count])) }
        case .windCompass:
            answer = windMade(length: length, level: level)
        case .arithmetic:
            answer = arithmeticMade(length: length, level: level)
        case .hiddenIncrement:
            answer = hiddenIncrementMade(length: length, level: level)
        case .brokenSet:
            answer = runMade(length: length, level: level &+ 2, step: 2)
        case .dualRule:
            answer = dualRuleMade(length: length, level: level)
        }
        return specialRule == .reverse ? answer.reversed() : answer
    }

    private func dualSequenceMade(length: Int, level: Int) -> [MahjongTile] {
        let first = runMade(length: max(2, length / 2), level: level, step: 1)
        let second = parityMade(length: max(2, length - first.count), level: level &+ 1, values: [1, 3, 5, 7, 9])
        return first + second
    }

    private func poolMade(answer: [MahjongTile], rule: PatternRule, count: Int, level: Int, mode: GameMode) -> [MahjongTile] {
        let targetCount = mode == .chaos ? 8 : answer.count + count
        let distractorCount = max(0, targetCount - answer.count)
        let distractors = distractorsMade(count: distractorCount, avoiding: answer, rule: rule, level: level)
        return (answer + distractors).stableShuffled(seed: (level &* 97) &+ (count &* 11))
    }

    private func runMade(length: Int, level: Int, step: Int) -> [MahjongTile] {
        let suit = numberedSuit(level)
        let maxStart = max(1, 10 - step * max(1, length - 1))
        let start = 1 + positiveModulo(level, maxStart)
        return (0..<length).map { tileMade(suit: suit, value: min(9, start + $0 * step)) }
    }

    private func mirrorMade(length: Int, level: Int) -> [MahjongTile] {
        let suit = numberedSuit(level)
        let half = (length + 1) / 2
        let start = 1 + positiveModulo(level, max(1, 10 - half))
        let left = (0..<half).map { start + $0 * 2 }.map { min(9, $0) }
        let right = length.isMultiple(of: 2) ? left.reversed() : left.dropLast().reversed()
        return (left + right).prefix(length).map { tileMade(suit: suit, value: $0) }
    }

    private func parityMade(length: Int, level: Int, values: [Int]) -> [MahjongTile] {
        let suit = numberedSuit(level)
        let offset = positiveModulo(level, values.count)
        return (0..<length).map { tileMade(suit: suit, value: values[($0 + offset) % values.count]) }
    }

    private func windMade(length: Int, level: Int) -> [MahjongTile] {
        let reversed = level.isMultiple(of: 2)
        let winds = reversed ? [4, 3, 2, 1] : [1, 2, 3, 4]
        let offset = positiveModulo(level, winds.count)
        return (0..<length).map { MahjongTile(kind: .wind(winds[($0 + offset) % winds.count])) }
    }

    private func arithmeticMade(length: Int, level: Int) -> [MahjongTile] {
        let suit = numberedSuit(level)
        var value = 1 + positiveModulo(level, 2)
        return (0..<length).map { index in
            let tile = tileMade(suit: suit, value: min(9, value))
            value += index + 2
            return tile
        }
    }

    private func hiddenIncrementMade(length: Int, level: Int) -> [MahjongTile] {
        let suit = numberedSuit(level)
        var value = 1 + positiveModulo(level, 3)
        let step = 1 + positiveModulo(level, 2)
        return (0..<length).map { index in
            let tile = tileMade(suit: suit, value: min(9, value))
            value += step + index
            return tile
        }
    }

    private func dualRuleMade(length: Int, level: Int) -> [MahjongTile] {
        let suits = rotatedSuits(seed: level)
        let start = 1 + positiveModulo(level, max(1, 10 - length))
        return (0..<length).map { tileMade(suit: suits[$0 % suits.count], value: min(9, start + $0)) }
    }

    private func distractorsMade(count: Int, avoiding answer: [MahjongTile], rule: PatternRule, level: Int) -> [MahjongTile] {
        var result: [MahjongTile] = []
        var cursor = level &+ rule.rawValue.count
        while result.count < count {
            let tile = distractorMade(cursor: cursor, rule: rule)
            if answer.contains(where: { $0.kind == tile.kind }) == false,
               result.contains(where: { $0.kind == tile.kind }) == false {
                result.append(tile)
            }
            cursor = cursor &+ 1
        }
        return result
    }

    private func distractorMade(cursor: Int, rule: PatternRule) -> MahjongTile {
        switch rule {
        case .dragonCycle:
            return MahjongTile(kind: .wind(1 + positiveModulo(cursor, 4)))
        case .windCompass:
            return MahjongTile(kind: .dragon([DragonKind.red, .green, .white][positiveModulo(cursor, 3)]))
        default:
            return tileMade(suit: numberedSuit(cursor &+ 1), value: 1 + positiveModulo(cursor &* 2, 9))
        }
    }

    private func clueMade(rule: PatternRule, level: Int, specialRule: SpecialRule) -> String {
        let base = switch rule {
        case .consecutive: "The line walks forward one value at a time."
        case .suitRotation: "The number is fixed; the suit keeps orbiting."
        case .mirror: "Read the center, then reflect the sides."
        case .odd: "Only the odd thread belongs on the tray."
        case .even: "Only the even thread belongs on the tray."
        case .dragonCycle: "Follow the dragon color cycle."
        case .windCompass: level.isMultiple(of: 2) ? "The compass turns backward." : "The compass turns forward."
        case .arithmetic: "Each gap grows larger than the last."
        case .hiddenIncrement: "One step is implied by the spacing."
        case .brokenSet: "Ignore the broken family before ordering."
        case .dualRule: "Value and suit both move together."
        }
        switch specialRule {
        case .none: return base
        case .reverse: return "Reverse table: solve the relation, then place it backward. \(base)"
        case .rotating: return "Rotating table: the clue pressure shifts every 10 seconds. \(base)"
        case .dualSequence: return "Two trays share one answer: finish the first relation, then the second."
        }
    }

    private func explanationMade(rule: PatternRule, level: Int, specialRule: SpecialRule) -> String {
        let base = switch rule {
        case .consecutive: "The answer uses one suit and increases by one each slot."
        case .suitRotation: "Every tile keeps the same value while the suit cycles across the three numbered suits."
        case .mirror: "The second half is a reflection of the first half around the middle."
        case .odd: "Every valid tile has an odd number; even-numbered tiles are decoys."
        case .even: "Every valid tile has an even number; odd-numbered tiles are decoys."
        case .dragonCycle: "Dragons repeat in color order, so the next tile is determined by the previous color."
        case .windCompass: level.isMultiple(of: 2) ? "The winds rotate counter to the usual compass order." : "The winds rotate around the compass in order."
        case .arithmetic: "The distance between values grows by one as the sequence advances."
        case .hiddenIncrement: "The visible spacing hides a growing increment; count the gaps to recover the order."
        case .brokenSet: "The valid tiles share one numeric thread; the rest only imitate the pattern."
        case .dualRule: "Each step changes both value and suit, so either relation alone is incomplete."
        }
        switch specialRule {
        case .none: return base
        case .reverse: return "Special: the final placement is reversed. \(base)"
        case .rotating: return "Special: the table warns you every ten seconds while the solved relation remains stable. \(base)"
        case .dualSequence: return "Special: the first half is a numeric run and the second half is an odd thread."
        }
    }

    private func rotatedSuits(seed: Int) -> [TileSuit] {
        let suits: [TileSuit] = [.chars, .circle, .bamboo]
        let offset = positiveModulo(seed, suits.count)
        return Array(suits[offset...] + suits[..<offset])
    }

    private func numberedSuit(_ seed: Int) -> TileSuit {
        [.chars, .circle, .bamboo][positiveModulo(seed, 3)]
    }

    private func positiveModulo(_ value: Int, _ divisor: Int) -> Int {
        let remainder = value % divisor
        return remainder >= 0 ? remainder : remainder + divisor
    }

    private func tileMade(suit: TileSuit, value: Int) -> MahjongTile {
        switch suit {
        case .chars: MahjongTile(kind: .chars(value))
        case .circle: MahjongTile(kind: .circle(value))
        case .bamboo: MahjongTile(kind: .bamboo(value))
        }
    }
}

enum TileSuit {
    case chars
    case circle
    case bamboo
}

private extension Array where Element == MahjongTile {
    func stableShuffled(seed: Int) -> [MahjongTile] {
        enumerated().sorted { left, right in
            let leftValue = (((left.offset + 1) &* 1103515245) &+ seed) & 0x7fffffff
            let rightValue = (((right.offset + 1) &* 1103515245) &+ seed) & 0x7fffffff
            return leftValue < rightValue
        }.map(\.element)
    }
}
