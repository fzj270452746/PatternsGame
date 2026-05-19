import Foundation

final class FileStorage<Value: Codable> {
    private let fileName: String
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(fileName: String) {
        self.fileName = fileName
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    func valueRead(defaultValue: Value) throws -> Value {
        let url = try fileURL()
        guard FileManager.default.fileExists(atPath: url.path) else { return defaultValue }
        do {
            let data = try Data(contentsOf: url)
            return try decoder.decode(Value.self, from: data)
        } catch {
            throw GameError.storageReadFailed(fileName)
        }
    }

    func valueWritten(_ value: Value) async throws {
        let fileName = self.fileName
        let encoder = self.encoder
        let url = try fileURL()
        try await Task.detached(priority: .utility) {
            do {
                let data = try encoder.encode(value)
                let temporaryURL = url.deletingLastPathComponent().appendingPathComponent("\(UUID().uuidString).tmp")
                try data.write(to: temporaryURL, options: [.atomic])
                if FileManager.default.fileExists(atPath: url.path) {
                    _ = try FileManager.default.replaceItemAt(url, withItemAt: temporaryURL)
                } else {
                    try FileManager.default.moveItem(at: temporaryURL, to: url)
                }
            } catch {
                throw GameError.storageWriteFailed(fileName)
            }
        }.value
    }

    private func fileURL() throws -> URL {
        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw GameError.storageWriteFailed(fileName)
        }
        return directory.appendingPathComponent(fileName).appendingPathExtension("json")
    }
}
