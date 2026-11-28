import AppHotkeysCore
import Carbon.HIToolbox
import Foundation
import Testing

struct DockShortcutTests {
    @Test func numberRowKeysMatchDockPositionsWithZeroLast() {
        let digitOrder = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]
        let keyCodes = [
            kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
            kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9, kVK_ANSI_0,
        ]
        #expect(DockShortcut.all.map(\.position) == Array(1...10))
        #expect(DockShortcut.all.map(\.digit) == digitOrder)
        #expect(DockShortcut.all.map(\.display) == digitOrder.map { "⌥\($0)" })
        #expect(DockShortcut.all.map(\.keyCode) == keyCodes.map(UInt32.init))
    }

    @Test func shortcutsFollowReorderedAppsWithoutAnySettingsChanges() {
        let safari = URL(fileURLWithPath: "/Applications/Safari.app")
        let notes = URL(fileURLWithPath: "/System/Applications/Notes.app")
        #expect(DockShortcut.all.compactMap { $0.app(in: [safari, notes]) } == [safari, notes])
        #expect(DockShortcut.all.compactMap { $0.app(in: [notes, safari]) } == [notes, safari])
        #expect(DockShortcut.all.allSatisfy { $0.app(in: []) == nil })
    }

    @Test func zeroTracksTheTenthPinnedApp() throws {
        let zero = try #require(DockShortcut.all.first { $0.digit == 0 })
        let pinnedApps = (1...11).map { URL(fileURLWithPath: "/Applications/App\($0).app") }
        #expect(zero.app(in: Array(pinnedApps.prefix(9))) == nil)
        #expect(zero.app(in: pinnedApps) == pinnedApps[9])

        var reordered = pinnedApps
        reordered.swapAt(9, 10)
        #expect(zero.app(in: reordered) == pinnedApps[10])
    }
}

struct SettingsTests {
    @Test func defaultSettingsEnableShortcutsWithoutMinimizingWindows() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let settings = try SettingsStore(file: file).load()
        #expect(settings.areShortcutsInstalled)
        #expect(!settings.isPaused)
        #expect(!settings.minimizesWindows)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }

    @Test func existingSettingsKeepShortcutsInstalledAndPreservePriorOptions() throws {
        let data = Data(#"{"schemaVersion":1,"minimizesWindows":true,"isPaused":true}"#.utf8)
        let settings = try JSONDecoder().decode(Settings.self, from: data)
        #expect(settings.schemaVersion == 1)
        #expect(settings.areShortcutsInstalled)
        #expect(settings.isPaused)
        #expect(settings.minimizesWindows)
    }

    @Test func storeCreatesDirectoriesAndRoundTripsGlobalPreferences() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("preferences", isDirectory: true).appendingPathComponent("settings.json")
        let store = SettingsStore(file: file)
        let removed = Settings(isPaused: true, minimizesWindows: true, areShortcutsInstalled: false)
        try store.save(removed)
        #expect(try store.load() == removed)

        var reinstalled = removed
        reinstalled.areShortcutsInstalled = true
        try store.save(reinstalled)
        #expect(try store.load() == reinstalled)
    }

    @Test func storeRejectsMalformedAndFutureSettingsWithoutChangingTheFile() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("settings.json")
        let store = SettingsStore(file: file)
        let invalidContents = [
            #"{"schemaVersion":2,"minimizesWindows":false,"isPaused":false}"#,
            #"{"schemaVersion":1,"minimizesWindows":false,"isPaused":false,"areShortcutsInstalled":null}"#,
            "not valid JSON",
        ]
        for content in invalidContents {
            let original = Data(content.utf8)
            try original.write(to: file)
            #expect(throws: (any Error).self) { try store.load() }
            #expect(try Data(contentsOf: file) == original)
        }
    }
}
