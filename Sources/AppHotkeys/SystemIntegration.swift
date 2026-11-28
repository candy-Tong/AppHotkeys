import AppHotkeysCore
import AppKit
import ApplicationServices
import Carbon.HIToolbox
import ServiceManagement

enum BindingStatus: Equatable {
    case active
    case paused
    case uninstalled
    case conflict
    case error(Int32)
}

/// All registration and event delivery take place on the main thread.
final class GlobalHotkeys {
    private static let signature: OSType = 0x4150_5048 // APPH
    private let onPress: (Int) -> Void
    private var handler: EventHandlerRef?
    private var registrations: [Int: EventHotKeyRef] = [:]
    private var positionsByEventID: [UInt32: Int] = [:]
    private var pressed: Set<UInt32> = []
    private var nextEventID: UInt32 = 1

    init(onPress: @escaping (Int) -> Void) {
        self.onPress = onPress
    }

    deinit {
        stop()
    }

    func apply(paused: Bool) -> [Int: BindingStatus] {
        if paused {
            unregisterAll()
            return Dictionary(uniqueKeysWithValues: DockShortcut.all.map { ($0.id, .paused) })
        }
        let handlerStatus = installHandlerIfNeeded()
        var statuses: [Int: BindingStatus] = [:]
        for shortcut in DockShortcut.all {
            if handlerStatus != noErr {
                statuses[shortcut.id] = .error(handlerStatus)
            } else if registrations[shortcut.id] != nil {
                statuses[shortcut.id] = .active
            } else {
                statuses[shortcut.id] = register(shortcut)
            }
        }
        return statuses
    }

    func stop() {
        unregisterAll()
        if let handler {
            RemoveEventHandler(handler)
            self.handler = nil
        }
    }

    private func register(_ shortcut: DockShortcut) -> BindingStatus {
        let eventID = nextEventID
        nextEventID &+= 1
        var reference: EventHotKeyRef?
        let status = RegisterEventHotKey(
            shortcut.keyCode, UInt32(optionKey), EventHotKeyID(signature: Self.signature, id: eventID),
            GetApplicationEventTarget(), UInt32(kEventHotKeyExclusive), &reference
        )
        guard status == noErr else {
            return status == eventHotKeyExistsErr ? .conflict : .error(status)
        }
        guard let reference else { return .error(Int32(eventInternalErr)) }
        registrations[shortcut.id] = reference
        positionsByEventID[eventID] = shortcut.position
        return .active
    }

    private func unregisterAll() {
        for reference in registrations.values {
            UnregisterEventHotKey(reference)
        }
        registrations.removeAll()
        positionsByEventID.removeAll()
        pressed.removeAll()
    }

    private func installHandlerIfNeeded() -> OSStatus {
        guard handler == nil else { return noErr }
        let events = [
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)),
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyReleased)),
        ]
        let context = Unmanaged.passUnretained(self).toOpaque()
        return InstallEventHandler(GetApplicationEventTarget(), { _, event, context in
            guard let event, let context else { return OSStatus(eventNotHandledErr) }
            return Unmanaged<GlobalHotkeys>.fromOpaque(context).takeUnretainedValue().handle(event)
        }, events.count, events, context, &handler)
    }

    private func handle(_ event: EventRef) -> OSStatus {
        var hotkeyID = EventHotKeyID()
        let status = GetEventParameter(
            event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil,
            MemoryLayout<EventHotKeyID>.size, nil, &hotkeyID
        )
        guard status == noErr, hotkeyID.signature == Self.signature, let position = positionsByEventID[hotkeyID.id] else {
            return OSStatus(eventNotHandledErr)
        }

        if GetEventKind(event) == kEventHotKeyReleased {
            pressed.remove(hotkeyID.id)
        } else if pressed.insert(hotkeyID.id).inserted {
            onPress(position)
        }
        return noErr
    }
}

enum LoginStatus {
    case enabled
    case disabled
    case requiresApproval
    case manual
}

enum LoginIntegration {
    static var status: LoginStatus {
        guard #available(macOS 13, *) else { return .manual }
        switch SMAppService.mainApp.status {
        case .enabled: return .enabled
        case .requiresApproval: return .requiresApproval
        case .notRegistered, .notFound: return .disabled
        @unknown default: return .manual
        }
    }

    static func setEnabled(_ enabled: Bool) throws {
        guard #available(macOS 13, *) else { throw SystemIntegrationError.manualLoginItem }
        let service = SMAppService.mainApp
        if enabled, service.status == .notRegistered || service.status == .notFound {
            try service.register()
        } else if !enabled, service.status == .enabled || service.status == .requiresApproval {
            try service.unregister()
        }
    }

    static func openSettings() {
        if #available(macOS 13, *) {
            SMAppService.openSystemSettingsLoginItems()
        } else if let url = URL(string: "x-apple.systempreferences:com.apple.preference.users") {
            NSWorkspace.shared.open(url)
        }
    }
}

enum ApplicationIntegration {
    private struct WindowState {
        var visible: [AXUIElement] = []
        var minimized: [AXUIElement] = []
    }

    private static let accessibilityQueue = DispatchQueue(label: "AppHotkeys.accessibility", qos: .userInitiated)

    static var dockApps: [URL] {
        let domain = "com.apple.dock" as CFString
        // Dock writes its preferences in another process, so refresh this process's cached domain.
        CFPreferencesAppSynchronize(domain)
        guard let tiles = CFPreferencesCopyAppValue("persistent-apps" as CFString, domain) as? [[String: Any]] else {
            return []
        }
        return tiles.compactMap { tile in
            guard let data = tile["tile-data"] as? [String: Any],
                  let file = data["file-data"] as? [String: Any],
                  let path = file["_CFURLString"] as? String else { return nil }
            let url = path.hasPrefix("/") ? URL(fileURLWithPath: path) : URL(string: path)
            guard let url, url.isFileURL, url.pathExtension.lowercased() == "app",
                  url.path != "/System/Library/CoreServices/Finder.app",
                  Bundle(url: url)?.bundleIdentifier != "com.apple.finder" else { return nil }
            return url
        }
    }

    static func resolve(_ shortcut: DockShortcut, dockApps: [URL]) -> URL? {
        shortcut.app(in: dockApps).flatMap { installedApplication(at: $0) }
    }

    static var isAccessibilityTrusted: Bool {
        AXIsProcessTrusted()
    }

    static func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    /// Call on the main thread. Asynchronous workspace and accessibility results return to that thread.
    static func activate(_ url: URL, minimizesWindows: Bool, completion: @escaping (Result<Void, Error>) -> Void) {
        let workspace = NSWorkspace.shared
        let path = url.resolvingSymlinksInPath().path
        guard let app = workspace.runningApplications.first(where: {
            $0.bundleURL?.resolvingSymlinksInPath().path == path
        }) else {
            open(url, completion: completion)
            return
        }

        guard minimizesWindows else {
            focus(app, url: url, completion: completion)
            return
        }

        let isFrontmost = workspace.frontmostApplication?.processIdentifier == app.processIdentifier
        let shouldToggle = isFrontmost && !app.isHidden
        if !isAccessibilityTrusted {
            if shouldToggle {
                completion(app.hide() ? .success(()) : .failure(SystemIntegrationError.cannotHide))
            } else {
                focus(app, url: url, completion: completion)
            }
            return
        }

        let pid = app.processIdentifier
        accessibilityQueue.async {
            do {
                let state = try windowState(of: pid)
                if shouldToggle, !state.visible.isEmpty {
                    try setMinimized(state.visible, to: true)
                    DispatchQueue.main.async { completion(.success(())) }
                    return
                }
                if state.visible.isEmpty, !state.minimized.isEmpty {
                    try setMinimized(state.minimized, to: false)
                }
                DispatchQueue.main.async {
                    if !shouldToggle || !state.minimized.isEmpty {
                        focus(app, url: url, completion: completion)
                    } else {
                        completion(.success(()))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    if shouldToggle {
                        completion(.failure(error))
                    } else {
                        // Accessibility failures must not prevent ordinary activation.
                        focus(app, url: url, completion: completion)
                    }
                }
            }
        }
    }

    private static func installedApplication(at url: URL) -> URL? {
        guard url.isFileURL, url.pathExtension.lowercased() == "app", let bundle = Bundle(url: url),
              bundle.executableURL != nil else { return nil }
        return url
    }

    private static func focus(_ app: NSRunningApplication, url: URL, completion: @escaping (Result<Void, Error>) -> Void) {
        if app.isHidden { app.unhide() }
        if #available(macOS 14, *) {
            // NSWorkspace handles cooperative activation when a different application is frontmost.
            if app.isActive, app.activate(options: [.activateAllWindows]) {
                completion(.success(()))
            } else {
                open(url, completion: completion)
            }
        } else if app.activate(options: [.activateAllWindows, .activateIgnoringOtherApps]) {
            completion(.success(()))
        } else {
            open(url, completion: completion)
        }
    }

    private static func open(_ url: URL, completion: @escaping (Result<Void, Error>) -> Void) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        configuration.promptsUserIfNeeded = false
        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { app, error in
            DispatchQueue.main.async {
                if let error {
                    completion(.failure(error))
                } else if app != nil {
                    completion(.success(()))
                } else {
                    completion(.failure(SystemIntegrationError.cannotOpen))
                }
            }
        }
    }

    private static func windowState(of pid: pid_t) throws -> WindowState {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.5)
        var value: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value)
        if status == .noValue || status == .attributeUnsupported { return WindowState() }
        guard status == .success, let windows = value as? [AXUIElement] else {
            throw SystemIntegrationError.cannotReadWindows(status.rawValue)
        }
        var state = WindowState()
        for window in windows {
            AXUIElementSetMessagingTimeout(window, 0.5)
            var value: CFTypeRef?
            if AXUIElementCopyAttributeValue(window, kAXMinimizedAttribute as CFString, &value) == .success,
               let minimized = value as? Bool {
                if minimized {
                    state.minimized.append(window)
                } else {
                    state.visible.append(window)
                }
            }
        }
        return state
    }

    private static func setMinimized(_ windows: [AXUIElement], to minimized: Bool) throws {
        let value = NSNumber(value: minimized)
        var changed = 0
        for window in windows {
            if AXUIElementSetAttributeValue(window, kAXMinimizedAttribute as CFString, value) == .success {
                changed += 1
            }
        }
        if changed == 0 { throw SystemIntegrationError.cannotChangeWindowState }
    }
}

private enum SystemIntegrationError: LocalizedError {
    case manualLoginItem
    case cannotOpen
    case cannotHide
    case cannotReadWindows(Int32)
    case cannotChangeWindowState

    var errorDescription: String? {
        switch self {
        case .manualLoginItem: return "Add AppHotkeys manually in System Preferences → Users & Groups → Login Items."
        case .cannotOpen: return "macOS could not open the selected application."
        case .cannotHide: return "The selected application could not be hidden."
        case let .cannotReadWindows(code): return "The selected application’s windows could not be read (\(code))."
        case .cannotChangeWindowState: return "The selected application did not allow its windows to be minimized or restored."
        }
    }
}
