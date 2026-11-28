// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AppHotkeys",
    platforms: [.macOS(.v11)],
    products: [.executable(name: "AppHotkeys", targets: ["AppHotkeys"])],
    targets: [
        .target(name: "AppHotkeysCore"),
        .executableTarget(name: "AppHotkeys", dependencies: ["AppHotkeysCore"]),
        .testTarget(name: "AppHotkeysCoreTests", dependencies: ["AppHotkeysCore"]),
    ]
)
