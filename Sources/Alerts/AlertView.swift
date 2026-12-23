import SwiftUI

struct AlertView<Content: View>: View {
    
    @Environment(\.locale) private var locale

    let alerts: Alerts
    let content: () -> Content
    
    var body: some View {
        let presentationLocale: Locale = alerts.localeProvider?() ?? locale
        return content()
            .alert(
                alerts.title,
                isPresented: alerts.isPresented,
                presenting: alerts.alert
            ) { alert in
                ForEach(alert.buttons) { button in
                    Button(role: button.role) {
                        button.action?()
                    } label: {
                        Text(button.title.localized(in: presentationLocale))
                    }
                }
            } message: { alert in
                if let message = alert.message(in: presentationLocale) {
                    Text(message)
                }
            }
    }
}
