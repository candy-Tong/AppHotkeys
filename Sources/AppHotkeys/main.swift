import AppKit

// An isolated profile allows maintainers to test the UI without using their own bindings.
var supportDirectory: URL?
if let option = CommandLine.arguments.firstIndex(of: "--settings-directory") {
    guard let path = CommandLine.arguments.dropFirst(option + 1).first, path.hasPrefix("/") else {
        FileHandle.standardError.write(Data("--settings-directory requires an absolute path.\n".utf8))
        exit(2)
    }
    supportDirectory = URL(fileURLWithPath: path, isDirectory: true)
}

let app = NSApplication.shared
let coordinator = AppCoordinator(supportDirectory: supportDirectory)
app.setActivationPolicy(.accessory)
app.delegate = coordinator
app.run()
