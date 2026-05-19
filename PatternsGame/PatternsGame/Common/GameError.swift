import Foundation

enum GameError: LocalizedError {
    case serviceMissing(String)
    case metalUnavailable
    case shaderLibraryMissing
    case textureMissing(String)
    case storageReadFailed(String)
    case storageWriteFailed(String)
    case levelLocked(Int)
    case puzzleInvalid(String)

    var errorDescription: String? {
        switch self {
        case .serviceMissing(let name): "Missing service: \(name)."
        case .metalUnavailable: "Metal is not available on this device."
        case .shaderLibraryMissing: "Metal shader library could not be loaded."
        case .textureMissing(let name): "Texture not found: \(name)."
        case .storageReadFailed(let name): "Could not read file: \(name)."
        case .storageWriteFailed(let name): "Could not write file: \(name)."
        case .levelLocked(let level): "Level \(level) is locked."
        case .puzzleInvalid(let reason): "Puzzle is invalid: \(reason)."
        }
    }
}
