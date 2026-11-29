import MouselockKit
import SwiftUI

/// The part of the screen the cursor is held in.
struct AreaSection: View {
    @Bindable var model: AppModel

    var body: some View {
        Section("Locked Area") {
            Picker("Size", selection: $model.settings.areaMode) {
                Text("Whole display").tag(AreaMode.wholeDisplay)
                Text("Custom, centered").tag(AreaMode.centered)
            }
            if model.settings.areaMode == .centered {
                LabeledContent("Resolution") {
                    sideField("Width", value: $model.settings.customSize.width)
                    Text(verbatim: "×")
                    sideField("Height", value: $model.settings.customSize.height)
                }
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
    }

    /// Resolutions are written without digit grouping.
    private func sideField(_ title: LocalizedStringKey, value: Binding<Int>) -> some View {
        TextField(title, value: value, format: .number.grouping(.never))
            .labelsHidden()
            .multilineTextAlignment(.trailing)
            .frame(width: 44)
    }
}
