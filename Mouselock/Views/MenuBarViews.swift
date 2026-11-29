import MouselockKit
import SwiftUI

struct MenuBarLabel: View {
    let model: AppModel
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Image(nsImage: MenuBarIcon.image(for: model.status) ?? NSImage())
            .accessibilityLabel(Text("Mouselock: \(Text(model.status.title))"))
            .task {
                model.openSettingsAction = { openSettings() }
            }
    }
}

struct MenuContent: View {
    @Bindable var model: AppModel

    var body: some View {
        Text(model.status.title)

        if model.status == .needsPermission {
            Button("Grant Access…") { model.showSettings() }
        }

        Button(model.isPaused ? "Resume" : "Pause") { model.isPaused.toggle() }
            .keyboardShortcut(
                model.isHotKeyAvailable
                    ? KeyboardShortcut("l", modifiers: [.control, .option, .command])
                    : nil
            )

        Divider()

        Section("Lock Cursor In") {
            ForEach($model.settings.apps) { $app in
                Toggle(app.name, isOn: $app.isEnabled)
            }
            Toggle("All Apps", isOn: $model.settings.locksEverywhere)
        }

        AddAppMenu(model: model)

        Divider()

        Button("Settings…") { model.showSettings() }
            .keyboardShortcut(",")
        Button("Quit Mouselock") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
