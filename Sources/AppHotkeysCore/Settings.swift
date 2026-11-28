import Foundation

public struct Settings: Equatable, Codable {
    public private(set) var schemaVersion = 1
    public var isPaused: Bool
    public var minimizesWindows: Bool
    public var areShortcutsInstalled: Bool

    private enum CodingKeys: String, CodingKey {
        case schemaVersion, isPaused, minimizesWindows, areShortcutsInstalled
    }

    public init(isPaused: Bool = false, minimizesWindows: Bool = false, areShortcutsInstalled: Bool = true) {
        self.isPaused = isPaused
        self.minimizesWindows = minimizesWindows
        self.areShortcutsInstalled = areShortcutsInstalled
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try values.decode(Int.self, forKey: .schemaVersion)
        isPaused = try values.decode(Bool.self, forKey: .isPaused)
        minimizesWindows = try values.decode(Bool.self, forKey: .minimizesWindows)
        areShortcutsInstalled = values.contains(.areShortcutsInstalled)
            ? try values.decode(Bool.self, forKey: .areShortcutsInstalled)
            : true
    }

    fileprivate func validate() throws {
        guard schemaVersion == 1 else { throw SettingsError.unsupportedSchema(schemaVersion) }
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
        let settings = try JSONDecoder().decode(Settings.self, from: data)
        try settings.validate()
        return settings
    }

    public func save(_ settings: Settings) throws {
        try settings.validate()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        var data = try encoder.encode(settings)
        data.append(0x0A)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: file, options: .atomic)
    }
}
