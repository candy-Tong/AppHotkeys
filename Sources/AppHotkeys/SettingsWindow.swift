import AppKit
import AppHotkeysCore

final class SettingsWindow: NSWindowController, NSWindowDelegate {
    private weak var coordinator: AppCoordinator?
    private let slots = DockShortcut.all.map(DockSlotRow.init(shortcut:))
    private let summary = NSTextField(labelWithString: "")
    private let feedback = NSTextField(wrappingLabelWithString: "")
    private let installationButton = NSButton()
    private let pauseSwitch = NSSwitch()
    private let minimizeSwitch = NSSwitch()
    private let accessibilityStatus = NSTextField(wrappingLabelWithString: "")
    private let accessibilityButton = NSButton()
    private let loginStatus = NSTextField(wrappingLabelWithString: "")
    private let loginSwitch = NSSwitch()
    private let loginSettingsButton = NSButton()

    init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 790, height: 688),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        super.init(window: window)
        window.title = "AppHotkeys"
        window.contentMinSize = NSSize(width: 744, height: 480)
        window.delegate = self
        window.center()
        window.setFrameAutosaveName("AppHotkeysDockWindow")
        buildLayout(in: window)
        refresh()
    }

    required init?(coder: NSCoder) { nil }

    func windowDidBecomeKey(_ notification: Notification) {
        coordinator?.refreshEnvironment()
    }

    func refresh() {
        guard let coordinator else { return }
        let installed = coordinator.areShortcutsInstalled
        var readyCount = 0
        var registrationIssue: String?
        for (slot, binding) in zip(slots, coordinator.bindings) {
            let application = coordinator.resolvedApp(for: binding)
            let status = SlotStatus(
                registration: coordinator.status(for: binding.id),
                hasApplication: application != nil
            )
            slot.update(application: application, status: status)
            readyCount += status.ready ? 1 : 0
            registrationIssue = registrationIssue ?? (status.attention ? status.help : nil)
        }
        if !installed {
            summary.stringValue = "Uninstalled"
        } else if coordinator.isPaused {
            summary.stringValue = "Paused"
        } else {
            summary.stringValue = "\(readyCount) of \(slots.count) ready"
        }
        pauseSwitch.isEnabled = installed
        pauseSwitch.state = installed && coordinator.isPaused ? .on : .off
        installationButton.title = installed ? "Uninstall Shortcuts" : "Install Shortcuts"
        installationButton.setAccessibilityHelp(installed
            ? "Release all ten global shortcuts until you install them again."
            : "Register all ten global shortcuts and turn them on.")
        minimizeSwitch.state = coordinator.minimizesWindows ? .on : .off

        let trusted = coordinator.isAccessibilityTrusted
        if !coordinator.minimizesWindows {
            accessibilityStatus.stringValue = "Allow a second press to minimize or restore app windows."
        } else if trusted {
            accessibilityStatus.stringValue = "Accessibility granted. Press again to minimize or restore app windows."
        } else {
            accessibilityStatus.stringValue = "Repeat presses hide the app until you grant Accessibility access for minimizing and restoring windows."
        }
        accessibilityButton.isHidden = !coordinator.minimizesWindows || trusted

        let status = coordinator.loginStatus
        switch status {
        case .enabled:
            loginStatus.stringValue = "AppHotkeys starts when you log in."
        case .disabled:
            loginStatus.stringValue = "Start AppHotkeys when you log in."
        case .requiresApproval:
            loginStatus.stringValue = "Approve AppHotkeys in Login Items to start it automatically."
        case .manual:
            loginStatus.stringValue = "Add AppHotkeys in Users & Groups → Login Items."
        }
        loginSwitch.state = status == .enabled || status == .requiresApproval ? .on : .off
        loginSwitch.isHidden = status == .manual
        loginSettingsButton.isHidden = status != .manual && status != .requiresApproval

        let issue = coordinator.configurationError ?? registrationIssue
        let shortcutNote = installed
            ? "While active, ⌥1–⌥9 and ⌥0 are reserved globally."
            : "AppHotkeys has released all ten combinations."
        feedback.stringValue = issue ?? shortcutNote
        feedback.toolTip = feedback.stringValue
        feedback.textColor = issue == nil ? .secondaryLabelColor : .labelColor
    }

    private func buildLayout(in window: NSWindow) {
        let root = NSView()
        window.contentView = root
        let header = makeHeader()
        let dock = makeDockPanel()
        let options = makeOptionsPanel()
        let body = NSStackView(views: [dock, options])
        body.alignment = .height
        body.spacing = 16
        [header, body].forEach { view in
            view.translatesAutoresizingMaskIntoConstraints = false
            root.addSubview(view)
        }
        NSLayoutConstraint.activate([
            options.widthAnchor.constraint(equalToConstant: 239),
            dock.widthAnchor.constraint(equalTo: body.widthAnchor, constant: -255),
            header.topAnchor.constraint(equalTo: root.topAnchor, constant: 22),
            header.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 24),
            header.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),
            body.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 20),
            body.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            body.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            body.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -24)
        ])
    }

    private func makeHeader() -> NSView {
        let icon = SettingsPanel(accent: true)
        let artwork = symbol("keyboard", size: 24, color: .controlAccentColor)
        artwork.translatesAutoresizingMaskIntoConstraints = false
        icon.addSubview(artwork)
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 52),
            icon.heightAnchor.constraint(equalToConstant: 52),
            artwork.centerXAnchor.constraint(equalTo: icon.centerXAnchor),
            artwork.centerYAnchor.constraint(equalTo: icon.centerYAnchor)
        ])

        let title = label("Dock shortcuts", size: 24, weight: .semibold)
        let subtitle = label("Press ⌥1–⌥9 or ⌥0 to open the first ten pinned apps.", color: .secondaryLabelColor)
        let titles = verticalStack([title, subtitle], spacing: 4)

        pauseSwitch.target = self
        pauseSwitch.action = #selector(togglePause(_:))
        pauseSwitch.setAccessibilityLabel("Pause shortcuts")
        let pauseLabel = label("Pause shortcuts", weight: .medium)
        pauseLabel.setAccessibilityElement(false)
        let pause = NSStackView(views: [pauseLabel, pauseSwitch])
        pause.spacing = 8
        pause.alignment = .centerY

        let header = NSStackView(views: [icon, titles, flexibleSpace(), pause])
        header.alignment = .centerY
        header.spacing = 12
        return header
    }

    private func makeDockPanel() -> NSView {
        let panel = SettingsPanel()
        let title = label("Dock order", size: 17, weight: .semibold)
        summary.font = .systemFont(ofSize: 12)
        summary.textColor = .secondaryLabelColor
        let header = NSStackView(views: [title, flexibleSpace(), summary])
        header.alignment = .centerY
        let subtitle = label("Updates when you rearrange pinned apps in the Dock.", size: 12, color: .secondaryLabelColor)

        let rows = makeDockList()

        feedback.font = .systemFont(ofSize: 12)
        feedback.preferredMaxLayoutWidth = 382
        feedback.maximumNumberOfLines = 3
        feedback.lineBreakMode = .byTruncatingTail
        feedback.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        configure(installationButton, title: "Uninstall Shortcuts", action: #selector(toggleShortcutInstallation(_:)))
        let footer = NSStackView(views: [feedback, flexibleSpace(), installationButton])
        footer.alignment = .centerY
        footer.spacing = 8
        let content = verticalStack([], spacing: 8)
        [header, subtitle, separator(), rows, separator(), footer].forEach { addFullWidth($0, to: content) }
        content.setCustomSpacing(11, after: subtitle)
        content.setCustomSpacing(3, after: rows)
        pinTop(content, in: panel, fillsHeight: true)
        return panel
    }

    private func makeDockList() -> NSScrollView {
        let rows = verticalStack([], spacing: 0)
        for slot in slots {
            if !rows.arrangedSubviews.isEmpty { addFullWidth(separator(), to: rows) }
            addFullWidth(slot, to: rows)
            slot.heightAnchor.constraint(equalToConstant: 42).isActive = true
        }

        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.setAccessibilityLabel("Dock positions")
        scroll.setContentHuggingPriority(.defaultLow, for: .vertical)
        scroll.setContentCompressionResistancePriority(.defaultLow, for: .vertical)

        let document = DockListDocument()
        scroll.documentView = document
        document.translatesAutoresizingMaskIntoConstraints = false
        rows.translatesAutoresizingMaskIntoConstraints = false
        document.addSubview(rows)
        NSLayoutConstraint.activate([
            document.leadingAnchor.constraint(equalTo: scroll.contentView.leadingAnchor),
            document.widthAnchor.constraint(equalTo: scroll.contentView.widthAnchor),
            rows.topAnchor.constraint(equalTo: document.topAnchor),
            rows.leadingAnchor.constraint(equalTo: document.leadingAnchor),
            rows.trailingAnchor.constraint(equalTo: document.trailingAnchor, constant: -8),
            rows.bottomAnchor.constraint(equalTo: document.bottomAnchor)
        ])
        return scroll
    }

    private func makeOptionsPanel() -> NSView {
        let panel = SettingsPanel()
        let title = label("Settings", size: 17, weight: .semibold)
        let wrapper = verticalStack([title], spacing: 12)
        pinTop(wrapper, in: panel)

        accessibilityStatus.textColor = .secondaryLabelColor
        accessibilityStatus.font = .systemFont(ofSize: 12)
        configure(accessibilityButton, title: "Open Accessibility Settings…", action: #selector(openAccessibilitySettings(_:)))
        minimizeSwitch.target = self
        minimizeSwitch.action = #selector(toggleMinimize(_:))
        minimizeSwitch.setAccessibilityLabel("Minimize on repeat")
        let permission = optionsSection(
            title: "Minimize on repeat",
            symbolName: "macwindow",
            body: accessibilityStatus,
            button: accessibilityButton,
            control: minimizeSwitch
        )

        loginStatus.textColor = .secondaryLabelColor
        loginStatus.font = .systemFont(ofSize: 12)
        configure(loginSettingsButton, title: "Open Login Items…", action: #selector(openLoginSettings(_:)))
        loginSwitch.target = self
        loginSwitch.action = #selector(toggleLaunchAtLogin(_:))
        loginSwitch.setAccessibilityLabel("Open at login")
        let startup = optionsSection(
            title: "Open at login",
            symbolName: "power",
            body: loginStatus,
            button: loginSettingsButton,
            control: loginSwitch
        )

        [separator(), permission, separator(), startup].forEach { addFullWidth($0, to: wrapper) }
        return panel
    }

    private func optionsSection(title: String, symbolName: String, body: NSTextField, button: NSButton, control: NSView) -> NSView {
        let caption = label(title, weight: .semibold)
        let header = NSStackView(views: [symbol(symbolName, size: 13, color: .controlAccentColor), caption, flexibleSpace(), control])
        header.spacing = 5
        header.alignment = .centerY
        body.preferredMaxLayoutWidth = 211
        let section = verticalStack([], spacing: 7)
        addFullWidth(header, to: section)
        addFullWidth(body, to: section)
        section.addArrangedSubview(button)
        return section
    }

    @objc private func togglePause(_ sender: NSSwitch) {
        coordinator?.setPaused(sender.state == .on)
        refresh()
    }

    @objc private func toggleMinimize(_ sender: NSSwitch) {
        do {
            try coordinator?.setMinimizesWindows(sender.state == .on)
        } catch {
            showSettingsError(error)
        }
        refresh()
    }

    @objc private func toggleLaunchAtLogin(_ sender: NSSwitch) {
        do {
            try coordinator?.setLaunchAtLogin(sender.state == .on)
        } catch {
            showSettingsError(error)
        }
        refresh()
    }

    @objc private func openAccessibilitySettings(_ sender: Any?) { coordinator?.openAccessibilitySettings() }
    @objc private func openLoginSettings(_ sender: Any?) { coordinator?.openLoginSettings() }

    @objc private func toggleShortcutInstallation(_ sender: Any?) {
        guard let coordinator else { return }
        do {
            try coordinator.setShortcutsInstalled(!coordinator.areShortcutsInstalled)
        } catch {
            showSettingsError(error)
        }
        refresh()
    }

    private func configure(_ button: NSButton, title: String, action: Selector) {
        button.title = title
        button.bezelStyle = .rounded
        button.target = self
        button.action = action
    }

    private func showSettingsError(_ error: Error) {
        guard let window else { return }
        NSAlert(error: error).beginSheetModal(for: window)
    }
}

private struct SlotStatus: Equatable {
    let title: String
    let help: String
    let symbol: String
    var attention = false
    var ready = false

    init(registration: BindingStatus, hasApplication: Bool) {
        switch registration {
        case .active where hasApplication:
            self.init("Ready", "The shortcut is registered and its Dock position has an app.", "checkmark.circle.fill", ready: true)
        case .active:
            self.init("Empty slot", "Pin more apps in the Dock to use this shortcut.", "circle.dashed")
        case .uninstalled:
            self.init("Uninstalled", "Install shortcuts to register this combination.", "circle.dashed")
        case .paused:
            self.init("Paused", "Resume shortcuts to use this combination.", "pause.circle")
        case .conflict:
            self.init("In use", "Another app is using a fixed shortcut. Change its shortcut or quit that app.", "exclamationmark.circle", attention: true)
        case .error(-9868):
            self.init("Unavailable", "This version of macOS may block Option-only shortcuts. On macOS 15.0 or 15.1, install the latest available update.", "exclamationmark.circle", attention: true)
        case .error(let code):
            self.init("Unavailable", "macOS could not register a shortcut (error \(code)). Try reopening AppHotkeys.", "exclamationmark.circle", attention: true)
        }
    }

    private init(_ title: String, _ help: String, _ symbol: String, attention: Bool = false, ready: Bool = false) {
        self.title = title
        self.help = help
        self.symbol = symbol
        self.attention = attention
        self.ready = ready
    }
}

private final class DockListDocument: NSView {
    override var isFlipped: Bool { true }
}

private final class DockSlotRow: NSView {
    private let icon = NSImageView()
    private let appName = NSTextField(labelWithString: "No pinned app")
    private let statusLabel = NSTextField(labelWithString: "")
    private let statusIcon = NSImageView()
    private var displayedApplication: URL?
    private var displayedStatus: SlotStatus?

    init(shortcut: DockShortcut) {
        super.init(frame: .zero)
        setAccessibilityElement(true)
        setAccessibilityRole(.group)
        setAccessibilityLabel("Option \(shortcut.digit), Dock position \(shortcut.position)")
        let key = label(shortcut.display, size: 16, weight: .semibold)
        key.font = .monospacedSystemFont(ofSize: 16, weight: .semibold)
        key.setAccessibilityElement(false)
        let keycap = SettingsPanel(accent: true)
        key.translatesAutoresizingMaskIntoConstraints = false
        keycap.addSubview(key)
        NSLayoutConstraint.activate([
            keycap.widthAnchor.constraint(equalToConstant: 49),
            keycap.heightAnchor.constraint(equalToConstant: 31),
            key.centerXAnchor.constraint(equalTo: keycap.centerXAnchor),
            key.centerYAnchor.constraint(equalTo: keycap.centerYAnchor)
        ])

        icon.image = symbolImage("app.dashed", size: 24)
        icon.contentTintColor = .secondaryLabelColor
        icon.setAccessibilityElement(false)
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.widthAnchor.constraint(equalToConstant: 30).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 30).isActive = true

        appName.font = .systemFont(ofSize: 13, weight: .semibold)
        appName.lineBreakMode = .byTruncatingTail
        appName.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let positionLabel = label("Dock position \(shortcut.position)", size: 11, color: .secondaryLabelColor)
        positionLabel.setAccessibilityElement(false)
        let appLabels = verticalStack([appName, positionLabel], spacing: 2)
        let target = NSStackView(views: [icon, appLabels])
        target.spacing = 8
        target.alignment = .centerY

        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusIcon.setAccessibilityElement(false)
        statusIcon.widthAnchor.constraint(equalToConstant: 16).isActive = true
        statusIcon.heightAnchor.constraint(equalToConstant: 16).isActive = true
        let state = NSStackView(views: [statusIcon, statusLabel])
        state.spacing = 5
        state.alignment = .centerY
        state.widthAnchor.constraint(equalToConstant: 93).isActive = true

        let row = NSStackView(views: [keycap, target, flexibleSpace(), state])
        row.spacing = 13
        row.alignment = .centerY
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { nil }

    func update(application: URL?, status: SlotStatus) {
        if application != displayedApplication {
            displayedApplication = application
            if let application {
                let displayName = FileManager.default.displayName(atPath: application.path)
                let filename = displayName as NSString
                let name = filename.pathExtension.lowercased() == "app" ? filename.deletingPathExtension : displayName
                appName.stringValue = name
                appName.toolTip = name
                icon.image = NSWorkspace.shared.icon(forFile: application.path)
                icon.contentTintColor = nil
            } else {
                appName.stringValue = "No pinned app"
                appName.toolTip = nil
                icon.image = symbolImage("app.dashed", size: 24)
                icon.contentTintColor = .secondaryLabelColor
            }
        }
        if status != displayedStatus {
            displayedStatus = status
            statusLabel.stringValue = status.title
            statusLabel.toolTip = status.help
            statusLabel.setAccessibilityHelp(status.help)
            statusLabel.textColor = status.attention ? .labelColor : .secondaryLabelColor
            statusIcon.image = symbolImage(status.symbol, size: 13)
            statusIcon.contentTintColor = status.attention ? .systemOrange : status.ready ? .systemGreen : .secondaryLabelColor
        }
    }
}

private final class SettingsPanel: NSView {
    private let accent: Bool

    init(accent: Bool = false) {
        self.accent = accent
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let radius: CGFloat = accent ? 9 : 11
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: radius, yRadius: radius)
        (accent ? NSColor.controlAccentColor.withAlphaComponent(0.12) : .controlBackgroundColor).setFill()
        path.fill()
        (accent ? NSColor.controlAccentColor.withAlphaComponent(0.22) : .separatorColor).setStroke()
        path.lineWidth = 1
        path.stroke()
    }
}

private func label(_ string: String, size: CGFloat = 13, weight: NSFont.Weight = .regular, color: NSColor = .labelColor) -> NSTextField {
    let label = NSTextField(labelWithString: string)
    label.font = .systemFont(ofSize: size, weight: weight)
    label.textColor = color
    return label
}

private func symbolImage(_ name: String, size: CGFloat) -> NSImage? {
    let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)
        ?? NSImage(systemSymbolName: "app", accessibilityDescription: nil)
    return image?.withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: size, weight: .medium))
}

private func symbol(_ name: String, size: CGFloat, color: NSColor) -> NSImageView {
    let view = NSImageView()
    view.image = symbolImage(name, size: size)
    view.contentTintColor = color
    view.setAccessibilityElement(false)
    view.widthAnchor.constraint(equalToConstant: size + 4).isActive = true
    view.heightAnchor.constraint(equalToConstant: size + 4).isActive = true
    return view
}

private func verticalStack(_ views: [NSView], spacing: CGFloat) -> NSStackView {
    let stack = NSStackView(views: views)
    stack.orientation = .vertical
    stack.alignment = .leading
    stack.spacing = spacing
    return stack
}

private func addFullWidth(_ view: NSView, to stack: NSStackView) {
    stack.addArrangedSubview(view)
    view.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
}

private func flexibleSpace() -> NSView {
    let space = NSView()
    space.setContentHuggingPriority(.defaultLow, for: .horizontal)
    space.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return space
}

private func separator() -> NSBox {
    let line = NSBox()
    line.boxType = .separator
    line.heightAnchor.constraint(equalToConstant: 1).isActive = true
    return line
}

private func pinTop(_ view: NSView, in container: NSView, fillsHeight: Bool = false) {
    view.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(view)
    NSLayoutConstraint.activate([
        view.topAnchor.constraint(equalTo: container.topAnchor, constant: 15),
        view.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
        view.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
        fillsHeight
            ? view.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -15)
            : view.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor, constant: -15)
    ])
}
