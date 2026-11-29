import SwiftUI

struct GeneralSection: View {
    let model: AppModel
    @State private var loginItem = LoginItem()

    var body: some View {
        Section("General") {
            Toggle("Open at login", isOn: $loginItem.isEnabled)
            if loginItem.status == .requiresApproval {
                LabeledContent("Waiting for your approval") {
                    Button("Open Login Items…") { loginItem.openSystemSettings() }
                }
            }
            LabeledContent("Pause or resume") {
                if model.isHotKeyAvailable {
                    Text(GlobalHotKey.symbols)
                } else {
                    Text("Shortcut unavailable")
                }
            }
        }
        .onAppear { loginItem.refresh() }
    }
}
