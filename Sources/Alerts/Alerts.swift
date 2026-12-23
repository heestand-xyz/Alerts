import Foundation
import SwiftUI

@MainActor
@Observable
public final class Alerts: Sendable {
   
    public static var warningButton: Alerts.Button = .ok
    public static var errorButton: Alerts.Button = .ok
    
    static var okTitleOverride: String?
    public static var okButtonTitle: String {
        get { ButtonTitle.ok.localized(in: .current) }
        set { okTitleOverride = newValue }
    }

    static var cancelTitleOverride: String?
    public static var cancelButtonTitle: String {
        get { ButtonTitle.cancel.localized(in: .current) }
        set { cancelTitleOverride = newValue }
    }

    static var dismissTitleOverride: String?
    public static var dismissButtonTitle: String {
        get { ButtonTitle.dismiss.localized(in: .current) }
        set { dismissTitleOverride = newValue }
    }

    public static var overrideFailureMessage: ((Error) -> String)?
    
    var alert: Alert?
    @ObservationIgnored var presentationID: UUID?
    @ObservationIgnored var pendingCancellableAlert: PendingCancellableAlert?
    
    var title: String {
        alert?.title ?? ""
    }
    
    var isPresented: Binding<Bool> {
        let presentationID: UUID? = presentationID
        return Binding { [weak self] in
            self?.alert != nil
        } set: { [weak self] isPresented in
            guard !isPresented else { return }
            self?.dismissAlert(id: presentationID)
        }
    }
    
    let localeProvider: (@MainActor () -> Locale)?

    /// Without an override, alerts use the presenting view's locale.
    public init(locale: (@MainActor () -> Locale)? = nil) {
        localeProvider = locale
    }
}

extension Alerts {
    
    public func alert(_ alert: Alerts.Alert) {
        present(alert, id: UUID())
    }
    
    @discardableResult
    public func alert(title: String, message: String? = nil, buttons: [ButtonInfo] = [.ok]) async -> ButtonInfo {
        await withCheckedContinuation { continuation in
            var actionButtons: [Button] = []
            for button in buttons {
                let actionButton: Button = button.button {
                    continuation.resume(returning: button)
                }
                actionButtons.append(actionButton)
            }
            self.alert(.info(title: title, message: message, buttons: actionButtons))
        }
    }
}
