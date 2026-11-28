import AppHotkeysCore
import AppKit

final class AppCoordinator: NSObject, NSApplicationDelegate {
    private static let legacyBundleID = "com.candy.apphotkeys"
    private let store: SettingsStore
    private var settings = Settings()
    private var statuses: [Int: BindingStatus] = [:]
    private var statusItem: NSStatusItem?
    private var settingsWindow: SettingsWindow?
    private var dockTimer: Timer?
    private lazy var hotkeys = GlobalHotkeys { [weak self] position in
        self?.openDockPosition(position)
    }

    private(set) var configurationError: String?
    private(set) var dockApps: [URL] = []
    private(set) var legacyAgentRunning = false
    let bindings = DockShortcut.all
    var isPaused: Bool { settings.isPaused }
    var minimizesWindows: Bool { settings.minimizesWindows }
    var isAccessibilityTrusted: Bool { ApplicationIntegration.isAccessibilityTrusted }
    var loginStatus: LoginStatus { LoginIntegration.status }

    init(supportDirectory: URL? = nil) {
        let support = supportDirectory ?? FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/AppHotkeys", isDirectory: true)
        self.store = SettingsStore(file: support.appendingPathComponent("settings.json"))
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureMenuBar()
        let workspaceNotifications = NSWorkspace.shared.notificationCenter
        for event in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            workspaceNotifications.addObserver(self, selector: #selector(workspaceApplicationChanged(_:)),
                                               name: event, object: nil)
        }
        loadSettings()
        updateRegistrations()
        let defaults = UserDefaults.standard
        if CommandLine.arguments.contains("--show-settings") {
            showSettings()
        } else if !defaults.bool(forKey: "completedFirstLaunch") {
            defaults.set(true, forKey: "completedFirstLaunch")
            showSettings()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return true
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        if settingsWindow?.window?.isVisible == true {
            refreshEnvironment()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopDockMonitoring()
        hotkeys.stop()
    }

    func status(for id: Int) -> BindingStatus { statuses[id] ?? .paused }

    func resolvedApp(for binding: DockShortcut) -> URL? {
        ApplicationIntegration.resolve(binding, dockApps: dockApps)
    }

    private func openDockPosition(_ position: Int) {
        guard let shortcut = bindings.first(where: { $0.position == position }),
              let app = ApplicationIntegration.resolve(shortcut, dockApps: ApplicationIntegration.dockApps) else { return }
        ApplicationIntegration.activate(app, minimizesWindows: minimizesWindows) { _ in }
    }

    func setPaused(_ paused: Bool) {
        var next = settings
        next.isPaused = paused
        do {
            try commit(next)
        } catch {
            NSApp.presentError(error)
            settingsWindow?.refresh()
        }
    }

    func setMinimizesWindows(_ value: Bool) throws {
        var next = settings
        next.minimizesWindows = value
        try commit(next)
    }

    func setLaunchAtLogin(_ enabled: Bool) throws {
        try LoginIntegration.setEnabled(enabled)
        settingsWindow?.refresh()
    }

    func openLoginSettings() { LoginIntegration.openSettings() }
    func openAccessibilitySettings() { ApplicationIntegration.openAccessibilitySettings() }

    func refreshEnvironment() {
        if configurationError != nil { loadSettings() }
        dockApps = Array(ApplicationIntegration.dockApps.prefix(bindings.count))
        updateRegistrations()
        settingsWindow?.refresh()
    }

    @objc private func showSettings() {
        if settingsWindow == nil {
            let controller = SettingsWindow(coordinator: self)
            settingsWindow = controller
            if let window = controller.window {
                NotificationCenter.default.addObserver(self, selector: #selector(settingsClosed(_:)),
                                                       name: NSWindow.willCloseNotification, object: window)
            }
        }
        refreshEnvironment()
        settingsWindow?.showWindow(nil)
        if #available(macOS 14.0, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
        settingsWindow?.window?.makeKeyAndOrderFront(nil)
        startDockMonitoring()
    }

    private func startDockMonitoring() {
        guard dockTimer == nil else { return }
        // macOS does not publish a supported change event for pinned Dock tiles.
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.refreshDockPreview()
        }
        timer.tolerance = 0.2
        RunLoop.main.add(timer, forMode: .common)
        dockTimer = timer
    }

    private func refreshDockPreview() {
        guard settingsWindow?.window?.isMiniaturized == false else { return }
        let latest = Array(ApplicationIntegration.dockApps.prefix(bindings.count))
        guard dockApps != latest else { return }
        dockApps = latest
        settingsWindow?.refresh()
    }

    @objc private func settingsClosed(_ notification: Notification) { stopDockMonitoring() }

    @objc private func workspaceApplicationChanged(_ notification: Notification) {
        let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        if application?.bundleIdentifier == Self.legacyBundleID {
            refreshEnvironment()
        }
    }

    private func stopDockMonitoring() {
        dockTimer?.invalidate()
        dockTimer = nil
    }

    @objc private func togglePaused() { setPaused(!isPaused) }

    private func loadSettings() {
        do {
            settings = try store.load()
            configurationError = nil
        } catch {
            configurationError = "settings.json could not be read. Fix or back up the file, then reopen AppHotkeys. \(error.localizedDescription)"
        }
    }

    private func commit(_ next: Settings) throws {
        if let configurationError { throw SettingsUnavailable(reason: configurationError) }
        if next != settings {
            try store.save(next)
            settings = next
        }
        refreshEnvironment()
    }

    private func updateRegistrations() {
        legacyAgentRunning = !NSRunningApplication.runningApplications(withBundleIdentifier: Self.legacyBundleID).isEmpty
        statuses = hotkeys.apply(paused: isPaused || configurationError != nil || legacyAgentRunning)
        updateMenuBar()
    }

    private func configureMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menuBar = NSMenu()
        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "AppHotkeys Settings…", action: #selector(showSettings), keyEquivalent: ",").target = self
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Quit AppHotkeys", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        menuBar.addItem(appItem)
        NSApp.mainMenu = menuBar
    }

    private func updateMenuBar() {
        guard let item = statusItem else { return }
        let inactive = isPaused || configurationError != nil || legacyAgentRunning
        let label = inactive ? "AppHotkeys, shortcuts inactive" : "AppHotkeys"
        let symbol = inactive ? "pause.circle" : "option"
        if let image = NSImage(systemSymbolName: symbol, accessibilityDescription: label) {
            image.isTemplate = true
            item.button?.image = image
            item.button?.title = ""
        } else {
            item.button?.title = inactive ? "Ⅱ" : "⌥"
        }
        item.button?.toolTip = label
        item.button?.setAccessibilityLabel(label)
        let menu = NSMenu()
        menu.addItem(withTitle: "Settings…", action: #selector(showSettings), keyEquivalent: "").target = self
        menu.addItem(withTitle: isPaused ? "Resume Shortcuts" : "Pause Shortcuts", action: #selector(togglePaused), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit AppHotkeys", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "").target = NSApp
        item.menu = menu
    }
}

private struct SettingsUnavailable: LocalizedError {
    let reason: String
    var errorDescription: String? { reason }
}
