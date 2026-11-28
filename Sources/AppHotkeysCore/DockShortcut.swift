import Carbon.HIToolbox
import Foundation

public struct DockShortcut: Equatable, Identifiable {
    public let position: Int
    public let keyCode: UInt32
    public var id: Int { position }
    public var display: String { "⌥\(position)" }

    public static let all: [DockShortcut] = [
        DockShortcut(position: 1, keyCode: UInt32(kVK_ANSI_1)),
        DockShortcut(position: 2, keyCode: UInt32(kVK_ANSI_2)),
        DockShortcut(position: 3, keyCode: UInt32(kVK_ANSI_3)),
        DockShortcut(position: 4, keyCode: UInt32(kVK_ANSI_4)),
    ]

    public func app(in apps: [URL]) -> URL? {
        let index = position - 1
        return apps.indices.contains(index) ? apps[index] : nil
    }
}
