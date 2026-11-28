import Carbon.HIToolbox
import Foundation

public struct DockShortcut: Equatable, Identifiable {
    public let position: Int
    public let keyCode: UInt32
    public var id: Int { position }
    public var digit: Int { position % 10 }
    public var display: String { "⌥\(digit)" }

    public static let all: [DockShortcut] = [
        DockShortcut(position: 1, keyCode: UInt32(kVK_ANSI_1)),
        DockShortcut(position: 2, keyCode: UInt32(kVK_ANSI_2)),
        DockShortcut(position: 3, keyCode: UInt32(kVK_ANSI_3)),
        DockShortcut(position: 4, keyCode: UInt32(kVK_ANSI_4)),
        DockShortcut(position: 5, keyCode: UInt32(kVK_ANSI_5)),
        DockShortcut(position: 6, keyCode: UInt32(kVK_ANSI_6)),
        DockShortcut(position: 7, keyCode: UInt32(kVK_ANSI_7)),
        DockShortcut(position: 8, keyCode: UInt32(kVK_ANSI_8)),
        DockShortcut(position: 9, keyCode: UInt32(kVK_ANSI_9)),
        DockShortcut(position: 10, keyCode: UInt32(kVK_ANSI_0)),
    ]

    public func app(in apps: [URL]) -> URL? {
        let index = position - 1
        return apps.indices.contains(index) ? apps[index] : nil
    }
}
