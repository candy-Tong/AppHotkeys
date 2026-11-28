import Foundation

public struct Settings: Equatable, Codable {
    public let schemaVersion: Int
    public var areShortcutsInstalled: Bool

    private enum CodingKeys: String, CodingKey {
        case schemaVersion, areShortcutsInstalled
    }

    private enum SchemaOneKeys: String, CodingKey {
        case isPaused
    }

    public init(areShortcutsInstalled: Bool = true) {
        self.schemaVersion = 2
        self.areShortcutsInstalled = areShortcutsInstalled
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        let version = try values.decode(Int.self, forKey: .schemaVersion)
        switch version {
        case 1:
            let schemaOne = try decoder.container(keyedBy: SchemaOneKeys.self)
            let wasPaused = try schemaOne.decodeIfPresent(Bool.self, forKey: .isPaused) ?? false
            let wasInstalled = if values.contains(.areShortcutsInstalled) {
                try values.decode(Bool.self, forKey: .areShortcutsInstalled)
            } else {
                true
            }
            self.init(areShortcutsInstalled: wasInstalled && !wasPaused)
        case 2:
            try self.init(areShortcutsInstalled: values.decode(Bool.self, forKey: .areShortcutsInstalled))
        default:
            throw SettingsError.unsupportedSchema(version)
        }
    }
}

private enum SettingsError: LocalizedError {
    case unsupportedSchema(Int)

    var errorDescription: String? {
        switch self {
        case .unsupportedSchema(let version): return "This app cannot read settings version \(version)."
        }
    }
}

public struct SettingsStore {
    public let file: URL

    public init(file: URL) { self.file = file }

    public func load() throws -> Settings {
        let data: Data
        do {
            data = try Data(contentsOf: file)
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return Settings()
        }
        return try JSONDecoder().decode(Settings.self, from: data)
    }

    public func save(_ settings: Settings) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        var data = try encoder.encode(settings)
        data.append(0x0A)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: file, options: .atomic)
    }
}
