import MouselockKit
import SwiftUI

struct GeneralSettingsView: View {
    @Bindable var model: AppModel
    @State private var loginItem = LoginItem()

    var body: some View {
        Form {
            if model.status == .needsPermission {
                PermissionSection()
            }

            Section("Locked Area") {
                Picker("Size", selection: $model.settings.areaMode) {
                    Text("Whole display").tag(AreaMode.wholeDisplay)
                    Text("Custom, centered").tag(AreaMode.centered)
                }
                if model.settings.areaMode == .centered {
                    TextField("Width", value: $model.settings.customSize.width, format: .pixels)
                    TextField("Height", value: $model.settings.customSize.height, format: .pixels)
                }
                Picker("Display", selection: $model.settings.displayUUID) {
                    Text("Automatic").tag(String?.none)
                    ForEach(model.displays) { display in
                        Text(display.name).tag(String?.some(display.id))
                    }
                    if let chosen = model.settings.displayUUID,
                        !model.displays.contains(where: { $0.id == chosen })
                    {
                        Text("Disconnected display").tag(String?.some(chosen))
                    }
                }
            }

            Section {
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
        }
        .formStyle(.grouped)
        .onAppear { loginItem.refresh() }
    }
}

extension FormatStyle where Self == IntegerFormatStyle<Int> {
    /// Resolutions are written without digit grouping.
    fileprivate static var pixels: Self { .number.grouping(.never) }
}

private struct PermissionSection: View {
    var body: some View {
        Section {
            Label(
                "Mouselock needs Accessibility access to keep the cursor in place.",
                systemImage: "exclamationmark.triangle.fill"
            )
            Button("Open Accessibility Settings…") {
                AccessibilityPermission.request()
                AccessibilityPermission.openSystemSettings()
            }
        } footer: {
            Text(
                "If Mouselock is already switched on there, remove it from the list and add it again."
            )
        }
    }
}
