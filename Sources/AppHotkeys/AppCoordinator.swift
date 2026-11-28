import AppHotkeysCore
import AppKit

final class AppCoordinator: NSObject, NSApplicationDelegate {
    private static let loginDefaultKey = "configuredDefaultLoginItem"
    private let store: SettingsStore
    private let isIsolatedProfile: Bool
    private var settings = Settings()
    private var statuses: [Int: BindingStatus] = [:]
    private var statusItem: NSStatusItem?
    private var settingsWindow: SettingsWindow?
    private var dockTimer: Timer?
    private var didOfferAccessibility = false
    private lazy var hotkeys = GlobalHotkeys { [weak self] position in
        self?.openDockPosition(position)
    }

    private(set) var configurationError: String?
    private(set) var loginRegistrationError = false
    private(set) var dockApps: [URL] = []
    let bindings = DockShortcut.all
    var areShortcutsInstalled: Bool { settings.areShortcutsInstalled }
    var isAccessibilityTrusted: Bool { ApplicationIntegration.isAccessibilityTrusted }
    var loginStatus: LoginStatus { LoginIntegration.status }

    init(supportDirectory: URL? = nil) {
        let support = supportDirectory ?? FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/AppHotkeys", isDirectory: true)
        self.store = SettingsStore(file: support.appendingPathComponent("settings.json"))
        self.isIsolatedProfile = supportDirectory != nil
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureMenuBar()
        loadSettings()
        updateRegistrations()
        enableDefaultLoginItemIfNeeded()
        let defaults = UserDefaults.standard
        if CommandLine.arguments.contains("--show-settings") {
            showControlPanel()
        } else if !defaults.bool(forKey: "completedFirstLaunch") {
            defaults.set(true, forKey: "completedFirstLaunch")
            showControlPanel()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showControlPanel()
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

    func status(for id: Int) -> BindingStatus {
        areShortcutsInstalled ? statuses[id] ?? .unavailable : .uninstalled
    }

    func resolvedApp(for binding: DockShortcut) -> URL? {
        ApplicationIntegration.resolve(binding, dockApps: dockApps)
    }

    private func openDockPosition(_ position: Int) {
        guard let shortcut = bindings.first(where: { $0.position == position }),
              let app = ApplicationIntegration.resolve(shortcut, dockApps: ApplicationIntegration.dockApps) else { return }
        ApplicationIntegration.activate(app, onAccessibilityNeeded: { [weak self] in
            self?.offerAccessibilityIfNeeded()
        }) { _ in }
    }

    func setShortcutsInstalled(_ installed: Bool) throws {
        var next = settings
        next.areShortcutsInstalled = installed
        try commit(next)
    }

    func requestLoginStartup() throws {
        guard !isIsolatedProfile else {
            throw SettingsUnavailable(reason: "Login startup is unavailable for an isolated profile.")
        }
        switch loginStatus {
        case .enabled:
            return
        case .requiresApproval, .manual:
            LoginIntegration.openSettings()
        case .disabled where loginRegistrationError:
            LoginIntegration.openSettings()
        case .disabled:
            do {
                try LoginIntegration.enable()
                UserDefaults.standard.set(true, forKey: Self.loginDefaultKey)
                if loginStatus == .requiresApproval { LoginIntegration.openSettings() }
            } catch {
                loginRegistrationError = true
                LoginIntegration.openSettings()
            }
            settingsWindow?.refresh()
        }
    }

    private func enableDefaultLoginItemIfNeeded() {
        let defaults = UserDefaults.standard
        guard !isIsolatedProfile, !defaults.bool(forKey: Self.loginDefaultKey) else { return }
        do {
            if try LoginIntegration.enableByDefault() {
                defaults.set(true, forKey: Self.loginDefaultKey)
            }
        } catch {
            loginRegistrationError = true
        }
    }

    func requestAccessibility() {
        guard !isIsolatedProfile, !isAccessibilityTrusted else { return }
        if didOfferAccessibility {
            ApplicationIntegration.openAccessibilitySettings()
        } else {
            didOfferAccessibility = true
            ApplicationIntegration.requestAccessibilityPrompt()
        }
    }

    private func offerAccessibilityIfNeeded() {
        if !didOfferAccessibility { requestAccessibility() }
    }

    func refreshEnvironment() {
        if configurationError != nil { loadSettings() }
        dockApps = Array(ApplicationIntegration.dockApps.prefix(bindings.count))
        updateRegistrations()
        settingsWindow?.refresh()
    }

    @objc private func showControlPanel() {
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
        guard settingsWindow?.window?.isVisible == true else { return }
        let latest = Array(ApplicationIntegration.dockApps.prefix(bindings.count))
        guard dockApps != latest else { return }
        dockApps = latest
        settingsWindow?.refresh()
    }

    @objc private func settingsClosed(_ notification: Notification) { stopDockMonitoring() }

    @objc private func hideControlPanel(_ sender: Any?) {
        guard let window = settingsWindow?.window, window.isVisible else { return }
        window.performClose(sender)
    }

    private func stopDockMonitoring() {
        dockTimer?.invalidate()
        dockTimer = nil
    }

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
        if areShortcutsInstalled, configurationError == nil {
            statuses = hotkeys.registerAll()
        } else {
            hotkeys.stop()
            statuses.removeAll()
        }
        updateMenuBar()
    }

    private func configureMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menuBar = NSMenu()
        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Control Panel…", action: #selector(showControlPanel), keyEquivalent: "").target = self
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Quit AppHotkeys", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        menuBar.addItem(appItem)

        let windowItem = NSMenuItem()
        let windowMenu = NSMenu(title: "Window")
        windowMenu.addItem(withTitle: "Minimize", action: #selector(hideControlPanel(_:)), keyEquivalent: "m").target = self
        windowMenu.addItem(withTitle: "Close", action: #selector(hideControlPanel(_:)), keyEquivalent: "w").target = self
        windowItem.submenu = windowMenu
        menuBar.addItem(windowItem)
        NSApp.windowsMenu = windowMenu
        NSApp.mainMenu = menuBar
    }

    private func updateMenuBar() {
        guard let item = statusItem else { return }
        let inactive = !areShortcutsInstalled || configurationError != nil
        let label = inactive ? "AppHotkeys, shortcuts inactive" : "AppHotkeys"
        let symbol = inactive ? "minus.circle" : "option"
        if let image = NSImage(systemSymbolName: symbol, accessibilityDescription: label) {
            image.isTemplate = true
            item.button?.image = image
            item.button?.title = ""
        } else {
            item.button?.title = inactive ? "⊖" : "⌥"
        }
        item.button?.toolTip = label
        item.button?.setAccessibilityLabel(label)
        let menu = NSMenu()
        menu.addItem(withTitle: "Control Panel…", action: #selector(showControlPanel), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit AppHotkeys", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "").target = NSApp
        item.menu = menu
    }
}

private struct SettingsUnavailable: LocalizedError {
    let reason: String
    var errorDescription: String? { reason }
}
