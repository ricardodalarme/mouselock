import SwiftUI

struct SettingsView: View {
    let model: AppModel

    var body: some View {
        Form {
            AppsSection(model: model)
            AreaSection(model: model)
            GeneralSection(model: model)
        }
        .formStyle(.grouped)
        // As tall as the content, until a long app list makes it scroll.
        .frame(width: 440)
        .frame(maxHeight: 640)
        .fixedSize(horizontal: false, vertical: true)
    }
}
