import AppKit
import LegacyLoginItems
import ServiceManagement

enum LoginStatus {
    case enabled
    case disabled
    case requiresApproval
    case manual
}

enum LoginIntegration {
    static var status: LoginStatus {
        guard let applicationURL else { return .manual }
        if #available(macOS 13, *) {
            switch SMAppService.mainApp.status {
            case .enabled: return .enabled
            case .requiresApproval: return .requiresApproval
            case .notRegistered, .notFound: return .disabled
            @unknown default: return .manual
            }
        }
        switch ReadLegacyLoginItem(applicationURL as CFURL) {
        case .enabled: return .enabled
        case .disabled: return .disabled
        default: return .manual
        }
    }

    static func enableByDefault() throws -> Bool {
        switch status {
        case .enabled, .requiresApproval:
            return true
        case .disabled:
            do {
                try enable()
                return true
            } catch {
                switch status {
                case .enabled, .requiresApproval: return true
                case .disabled, .manual: throw error
                }
            }
        case .manual:
            return false
        }
    }

    static func enable() throws {
        guard let applicationURL else { throw LoginIntegrationError.appBundleRequired }
        if #available(macOS 13, *) {
            let service = SMAppService.mainApp
            switch service.status {
            case .notRegistered, .notFound:
                try service.register()
            case .enabled, .requiresApproval:
                return
            @unknown default:
                throw LoginIntegrationError.loginItemUnavailable
            }
        } else if !EnableLegacyLoginItem(applicationURL as CFURL) {
            throw LoginIntegrationError.loginItemUnavailable
        }
    }

    static func openSettings() {
        if #available(macOS 13, *) {
            SMAppService.openSystemSettingsLoginItems()
        } else if let url = URL(string: "x-apple.systempreferences:com.apple.preference.users") {
            NSWorkspace.shared.open(url)
        }
    }

    private static var applicationURL: URL? {
        let bundle = Bundle.main
        guard bundle.bundleIdentifier != nil, bundle.bundleURL.pathExtension.lowercased() == "app" else { return nil }
        return bundle.bundleURL
    }
}

private enum LoginIntegrationError: LocalizedError {
    case appBundleRequired
    case loginItemUnavailable

    var errorDescription: String? {
        switch self {
        case .appBundleRequired:
            return "Open AppHotkeys.app to manage whether it starts at login."
        case .loginItemUnavailable:
            return "macOS could not add AppHotkeys to Login Items."
        }
    }
}
