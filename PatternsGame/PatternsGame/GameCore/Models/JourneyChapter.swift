import Foundation

struct JourneyChapter: Codable, Equatable, Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let levelRange: ClosedRange<Int>
    let rules: [PatternRule]

    var firstLevel: Int { levelRange.lowerBound }


    static func chaptersMade() -> [JourneyChapter] {
        [
            JourneyChapter(id: 1, title: "Basic Patterns", subtitle: "Learn runs, suits, and simple ordering.", levelRange: 1...10, rules: [.consecutive, .suitRotation, .odd, .even]),
            JourneyChapter(id: 2, title: "Logic Patterns", subtitle: "Read parity, mirrors, cycles, colors, and compass turns.", levelRange: 11...20, rules: [.mirror, .odd, .even, .dragonCycle, .windCompass]),
            JourneyChapter(id: 3, title: "Advanced Puzzles", subtitle: "Solve layered rules with hidden steps, decoys, and pressure.", levelRange: 21...30, rules: [.arithmetic, .hiddenIncrement, .brokenSet, .dualRule, .mirror])
        ]
    }

    static func chapterMade(level: Int) -> JourneyChapter {
        chaptersMade().first { $0.levelRange.contains(level) } ?? chaptersMade().last!
    }
}
