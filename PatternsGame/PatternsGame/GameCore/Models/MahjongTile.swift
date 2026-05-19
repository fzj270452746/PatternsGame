import Foundation

struct MahjongTile: Codable, Hashable, Identifiable {
    let id: UUID
    let kind: TileKind

    init(id: UUID = UUID(), kind: TileKind) {
        self.id = id
        self.kind = kind
    }

    var assetName: String { kind.assetName }
    var title: String { kind.title }
}

enum TileKind: Codable, Hashable {
    case circle(Int)
    case chars(Int)
    case bamboo(Int)
    case wind(Int)
    case dragon(DragonKind)

    var value: Int? {
        switch self {
        case .circle(let value), .chars(let value), .bamboo(let value): value
        case .wind(let value): value
        case .dragon: nil
        }
    }

    var suitIndex: Int {
        switch self {
        case .chars: 0
        case .circle: 1
        case .bamboo: 2
        case .wind: 3
        case .dragon: 4
        }
    }

    var assetName: String {
        switch self {
        case .circle(let value): "PatternsCircle\(value)"
        case .chars(let value): "PatternsChars\(value)"
        case .bamboo(let value): "PatternsBamboo\(value)"
        case .wind(let value): "PatternsWind\(value)"
        case .dragon(.red): "PatternsZhong"
        case .dragon(.green): "PatternsFacai"
        case .dragon(.white): "PatternsBaiban"
        }
    }

    var title: String {
        switch self {
        case .circle(let value): "\(value) Circle"
        case .chars(let value): "\(value) Char"
        case .bamboo(let value): "\(value) Bamboo"
        case .wind(let value): ["East", "South", "West", "North"][max(0, min(value - 1, 3))]
        case .dragon(.red): "Red"
        case .dragon(.green): "Green"
        case .dragon(.white): "White"
        }
    }

    var inspectText: String {
        switch self {
        case .circle(let value): "circle suit, value \(value), numeric family"
        case .chars(let value): "character suit, value \(value), numeric family"
        case .bamboo(let value): "bamboo suit, value \(value), numeric family"
        case .wind(let value): "wind family, compass position \(value)"
        case .dragon(.red): "dragon family, red color anchor"
        case .dragon(.green): "dragon family, green color anchor"
        case .dragon(.white): "dragon family, white color anchor"
        }
    }
}

enum DragonKind: String, Codable, Hashable {
    case red
    case green
    case white
}
