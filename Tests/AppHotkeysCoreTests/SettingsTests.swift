import AppHotkeysCore
import Carbon.HIToolbox
import Foundation
import Testing

struct DockShortcutTests {
    @Test func firstFourNumberKeysMatchTheirDockPositions() {
        #expect(DockShortcut.all.map(\.position) == [1, 2, 3, 4])
        #expect(DockShortcut.all.map(\.display) == ["⌥1", "⌥2", "⌥3", "⌥4"])
        #expect(DockShortcut.all.map(\.keyCode) == [kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4].map(UInt32.init))
    }

    @Test func shortcutsFollowReorderedAppsWithoutAnySettingsChanges() {
        let safari = URL(fileURLWithPath: "/Applications/Safari.app")
        let notes = URL(fileURLWithPath: "/System/Applications/Notes.app")
        #expect(DockShortcut.all.map { $0.app(in: [safari, notes]) } == [safari, notes, nil, nil])
        #expect(DockShortcut.all.map { $0.app(in: [notes, safari]) } == [notes, safari, nil, nil])
        #expect(DockShortcut.all.allSatisfy { $0.app(in: []) == nil })
    }
}

struct SettingsTests {
    @Test func defaultSettingsEnableShortcutsWithoutMinimizingWindows() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let settings = try SettingsStore(file: file).load()
        #expect(!settings.isPaused)
        #expect(!settings.minimizesWindows)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }

    @Test func storeCreatesDirectoriesAndRoundTripsGlobalPreferences() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("preferences", isDirectory: true).appendingPathComponent("settings.json")
        let store = SettingsStore(file: file)
        let original = Settings(isPaused: true, minimizesWindows: true)
        try store.save(original)
        #expect(try store.load() == original)
    }

    @Test func storeRejectsMalformedAndFutureSettingsWithoutChangingTheFile() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("settings.json")
        let store = SettingsStore(file: file)
        for content in [#"{"schemaVersion":2,"minimizesWindows":false,"isPaused":false}"#, "not valid JSON"] {
            let original = Data(content.utf8)
            try original.write(to: file)
            #expect(throws: (any Error).self) { try store.load() }
            #expect(try Data(contentsOf: file) == original)
        }
    }
}
