import Foundation

enum SpeakBackup {
    private static let key = "speakProgress_v1"

    /// JSON file representing all SpeakUp'P! progress.
    /// Wraps the raw stored blob with a version + timestamp envelope.
    struct Envelope: Codable {
        let app: String
        let version: Int
        let exportedAt: Date
        let payload: Data
    }

    static func exportData() throws -> Data {
        let raw = UserDefaults.standard.data(forKey: key) ?? Data()
        let env = Envelope(app: "SpeakUp'P!", version: 1, exportedAt: .now, payload: raw)
        return try JSONEncoder().encode(env)
    }

    /// Returns the number of imported checkmarks + warmup days + finished days, or throws on bad data.
    @discardableResult
    static func importData(_ data: Data) throws -> Int {
        let env = try JSONDecoder().decode(Envelope.self, from: data)
        UserDefaults.standard.set(env.payload, forKey: key)
        // Quick decode to count items for the success toast
        struct Persisted: Codable {
            var checked: [String]
            var startDate: Date?
            var userName: String
            var hasOnboarded: Bool
            var warmupChecked: [String]?
            var warmupCheckedDate: Date?
            var finishedDays: [Int]?
        }
        let p = try JSONDecoder().decode(Persisted.self, from: env.payload)
        return p.checked.count + (p.finishedDays?.count ?? 0)
    }

    static func writeToTempFile() throws -> URL {
        let data = try exportData()
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withYear, .withMonth, .withDay]
        let stamp = formatter.string(from: .now)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("SpeakUpP-backup-\(stamp).json")
        try data.write(to: url, options: .atomic)
        return url
    }
}
