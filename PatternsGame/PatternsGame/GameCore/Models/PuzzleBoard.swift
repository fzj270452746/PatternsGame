import Foundation

struct PuzzleBoard: Codable, Equatable {
    let id: UUID
    let level: Int
    let rule: PatternRule
    let chapterTitle: String
    let clue: String
    let prompt: String
    let explanation: String
    let specialRule: SpecialRule
    let answer: [MahjongTile]
    var slots: [MahjongTile?]
    var pool: [MahjongTile]
    var lockedIndexes: Set<Int>
    var wrongIndexes: Set<Int>

    var complete: Bool { slots.allSatisfy { $0 != nil } }

    init(level: Int, rule: PatternRule, chapterTitle: String, clue: String, prompt: String, explanation: String, specialRule: SpecialRule, answer: [MahjongTile], pool: [MahjongTile]) {
        self.id = UUID()
        self.level = level
        self.rule = rule
        self.chapterTitle = chapterTitle
        self.clue = clue
        self.prompt = prompt
        self.explanation = explanation
        self.specialRule = specialRule
        self.answer = answer
        self.slots = Array(repeating: nil, count: answer.count)
        self.pool = pool
        self.lockedIndexes = []
        self.wrongIndexes = []
    }

    mutating func tilePlaced(tileID: UUID, slotIndex: Int) throws {
        guard slots.indices.contains(slotIndex) else { throw GameError.puzzleInvalid("Slot out of range") }
        guard lockedIndexes.contains(slotIndex) == false else { return }
        if let poolIndex = pool.firstIndex(where: { $0.id == tileID }) {
            let tile = pool.remove(at: poolIndex)
            if let current = slots[slotIndex] {
                pool.append(current)
            }
            slots[slotIndex] = tile
            wrongIndexes.remove(slotIndex)
            return
        }
        if let sourceIndex = slots.firstIndex(where: { $0?.id == tileID }) {
            guard lockedIndexes.contains(sourceIndex) == false else { return }
            let source = slots[sourceIndex]
            slots[sourceIndex] = slots[slotIndex]
            slots[slotIndex] = source
            wrongIndexes.remove(sourceIndex)
            wrongIndexes.remove(slotIndex)
            return
        }
        throw GameError.puzzleInvalid("Tile not found")
    }

    mutating func tileReturned(tileID: UUID) throws {
        guard let slotIndex = slots.firstIndex(where: { $0?.id == tileID }) else { return }
        guard lockedIndexes.contains(slotIndex) == false else { return }
        if let tile = slots[slotIndex] {
            slots[slotIndex] = nil
            pool.append(tile)
            wrongIndexes.remove(slotIndex)
        }
    }

    mutating func answerChecked() -> Bool {
        wrongIndexes.removeAll()
        for index in answer.indices where slots[index]?.kind != answer[index].kind {
            wrongIndexes.insert(index)
        }
        return wrongIndexes.isEmpty
    }

    mutating func correctTileLocked() {
        for index in answer.indices where lockedIndexes.contains(index) == false {
            if slots[index]?.kind == answer[index].kind {
                lockedIndexes.insert(index)
                return
            }
        }
        if let index = answer.indices.first(where: { lockedIndexes.contains($0) == false }) {
            if let current = slots[index] {
                pool.append(current)
            }
            if let poolIndex = pool.firstIndex(where: { $0.kind == answer[index].kind }) {
                slots[index] = pool.remove(at: poolIndex)
            } else {
                slots[index] = answer[index]
            }
            lockedIndexes.insert(index)
            wrongIndexes.remove(index)
        }
    }
}

enum SpecialRule: String, Codable, Equatable {
    case none
    case reverse
    case rotating
    case dualSequence

    var title: String {
        switch self {
        case .none: "Standard"
        case .reverse: "Reverse Order"
        case .rotating: "Rotating Rule"
        case .dualSequence: "Dual Sequence"
        }
    }
}

enum PatternRule: String, Codable, CaseIterable {
    case consecutive
    case suitRotation
    case mirror
    case odd
    case even
    case dragonCycle
    case windCompass
    case arithmetic
    case hiddenIncrement
    case brokenSet
    case dualRule

    var title: String {
        switch self {
        case .consecutive: "Consecutive Run"
        case .suitRotation: "Suit Rotation"
        case .mirror: "Mirror Pattern"
        case .odd: "Odd Steps"
        case .even: "Even Steps"
        case .dragonCycle: "Dragon Cycle"
        case .windCompass: "Wind Compass"
        case .arithmetic: "Growing Sum"
        case .hiddenIncrement: "Hidden Increment"
        case .brokenSet: "Broken Set"
        case .dualRule: "Dual Rule"
        }
    }

    var codexText: String {
        switch self {
        case .consecutive: "Values move by a steady step inside one suit. Find the anchor, then count forward."
        case .suitRotation: "The value stays still while the suit rotates through characters, circles, and bamboo."
        case .mirror: "The answer reflects around a center or seam. The right side echoes the left side."
        case .odd: "Only odd values belong to the thread. Distractors usually break parity."
        case .even: "Only even values belong to the thread. Order still matters."
        case .dragonCycle: "Dragons cycle by color: red, green, white, then repeat."
        case .windCompass: "Winds rotate around the compass. Direction can be forward or reversed."
        case .arithmetic: "The gap grows as the sequence advances. Count the distance, not only the tile."
        case .hiddenIncrement: "One relation is implied. The visible tiles hide a growing step pattern."
        case .brokenSet: "Some tiles are noise. First identify the valid family, then order only that set."
        case .dualRule: "Two simple rules run together, usually value movement plus suit movement."
        }
    }
}

struct PatternProfile: Equatable {
    let rule: PatternRule
    let specialRule: SpecialRule
    let chapterTitle: String
    let clue: String
    let prompt: String
    let explanation: String
}
