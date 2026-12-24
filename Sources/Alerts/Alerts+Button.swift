import SwiftUI

extension Alerts {
    
    enum ButtonTitle: Sendable, Equatable {
        case ok, cancel, dismiss
        case custom(String)

        var id: String {
            switch self {
            case .ok: "ok"
            case .cancel: "cancel"
            case .dismiss: "dismiss"
            case .custom(let title): title
            }
        }

        @MainActor
        func localized(in locale: Locale) -> String {
            func localized(_ key: String.LocalizationValue) -> String {
                String(localized: LocalizedStringResource(key, locale: locale, bundle: .atURL(Bundle.module.bundleURL)))
            }
            switch self {
            case .ok: return Alerts.okTitleOverride ?? localized("OK")
            case .cancel: return Alerts.cancelTitleOverride ?? localized("Cancel")
            case .dismiss: return Alerts.dismissTitleOverride ?? localized("Dismiss")
            case .custom(let title): return title
            }
        }
    }

    public struct ButtonInfo: Sendable, Equatable {
        
        let title: ButtonTitle
        let role: ButtonRole?
        
        public init(
            title: String,
            role: ButtonRole? = nil
        ) {
            self.init(title: .custom(title), role: role)
        }

        init(title: ButtonTitle, role: ButtonRole?) {
            self.title = title
            self.role = role
        }
        
        func button(action: @escaping @Sendable () -> Void) -> Button {
            Button(title: title, role: role, action: action)
        }
    }
    
    public struct Button: Identifiable, Sendable {
        
        public var id: String { title.id }
        
        let title: ButtonTitle
        let role: ButtonRole?
        let action: (@MainActor () -> Void)?
        
        public init(
            title: String,
            role: ButtonRole? = nil,
            action: (@MainActor () -> Void)? = nil
        ) {
            self.init(title: .custom(title), role: role, action: action)
        }

        init(title: ButtonTitle, role: ButtonRole?, action: (@MainActor () -> Void)? = nil) {
            self.title = title
            self.role = role
            self.action = action
        }
    }
}

// MARK: - Standard Buttons

@MainActor
extension Alerts.Button {
    
    public static func ok(role: ButtonRole?) -> Alerts.Button {
        Alerts.Button(title: .ok, role: role)
    }

    public static let ok = Alerts.Button(title: .ok, role: nil)
    public static let cancel = Alerts.Button(title: .cancel, role: .cancel)
    public static let dismiss = Alerts.Button(title: .dismiss, role: .cancel)
}

// MARK: - Standard Button Info

@MainActor
extension Alerts.ButtonInfo {
    
    public static let ok = Alerts.ButtonInfo(title: .ok, role: nil)
    public static let cancel = Alerts.ButtonInfo(title: .cancel, role: .cancel)
    public static let dismiss = Alerts.ButtonInfo(title: .dismiss, role: .cancel)
}
