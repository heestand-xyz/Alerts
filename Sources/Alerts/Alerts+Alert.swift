import SwiftUI

extension Alerts {
    
    public enum Alert: Sendable {
        case info(title: String, message: String?, buttons: [Button])
        @available(*, deprecated, renamed: "info")
        case warning(title: String, message: String?)
        case error(title: String, error: Error)
    }
}

@MainActor
extension Alerts.Alert {
    
    var title: String {
        switch self {
        case .info(let title, _, _):
            return title
        case .warning(let title, _):
            return title
        case .error(let title, _):
            return title
        }
    }
    
    func message(in locale: Locale) -> String? {
        switch self {
        case .info(_, let message, _):
            return message
        case .warning(_, let message):
            return message
        case .error(_, let error):
            if let override = Alerts.overrideFailureMessage {
                return override(error)
            }
            let nsError: NSError = error as NSError
            let description: String
            if let localizedError = error as? any CustomLocalizedStringResourceConvertible {
                var resource: LocalizedStringResource = localizedError.localizedStringResource
                resource.locale = locale
                description = String(localized: resource)
            } else {
                description = error.localizedDescription
            }
            let code = String(localized: LocalizedStringResource(
                "error.code",
                defaultValue: "Error code: \(String(nsError.code))",
                locale: locale,
                bundle: .atURL(Bundle.module.bundleURL)
            ))
            return [description, nsError.localizedFailureReason, code].compactMap { $0 }.joined(separator: "\n")
        }
    }
    
    var buttons: [Alerts.Button] {
        switch self {
        case .info(_, _, let buttons):
            return buttons
        case .warning:
            return [Alerts.warningButton]
        case .error:
            return [Alerts.errorButton]
        }
    }
}
