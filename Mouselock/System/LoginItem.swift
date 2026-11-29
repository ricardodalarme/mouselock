import Observation
import ServiceManagement
import os

/// Whether Mouselock opens at login.
@Observable
final class LoginItem {
    private(set) var status = SMAppService.mainApp.status

    var isEnabled: Bool {
        get { status == .enabled || status == .requiresApproval }
        set {
            do {
                if newValue {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                Logger(subsystem: "mxrlkn.mouselock", category: "login-item")
                    .error("Could not update the login item: \(error, privacy: .public)")
            }
            refresh()
        }
    }

    /// The user can change this in System Settings at any time.
    func refresh() {
        status = SMAppService.mainApp.status
    }

    func openSystemSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
