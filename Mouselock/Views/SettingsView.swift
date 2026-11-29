import SwiftUI

struct SettingsView: View {
    let model: AppModel

    var body: some View {
        TabView {
            Tab("General", systemImage: "gearshape") {
                GeneralSettingsView(model: model)
            }
            Tab("Apps", systemImage: "square.grid.2x2") {
                AppsSettingsView(model: model)
            }
        }
        .scenePadding()
        .frame(width: 480, height: 460)
    }
}
