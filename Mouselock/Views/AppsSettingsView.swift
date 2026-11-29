import MouselockKit
import SwiftUI
import UniformTypeIdentifiers

struct AppsSettingsView: View {
    @Bindable var model: AppModel
    @State private var isChoosingApp = false

    var body: some View {
        Form {
            Section {
                Toggle("Lock in all apps", isOn: $model.settings.locksEverywhere)
            }

            Section("Lock when one of these is in front") {
                ForEach($model.settings.apps) { $app in
                    HStack {
                        Toggle(app.name, isOn: $app.isEnabled)
                        Button("Remove \(app.name)", systemImage: "minus.circle") {
                            model.settings.removeApp(id: app.id)
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                        .help(app.id)
                    }
                }
                HStack {
                    AddAppMenu(model: model)
                        .fixedSize()
                    Spacer()
                    Button("Choose App…") { isChoosingApp = true }
                }
            }
        }
        .formStyle(.grouped)
        .fileImporter(isPresented: $isChoosingApp, allowedContentTypes: [.application]) { result in
            if case .success(let url) = result, let app = LockedApp(bundleAt: url) {
                model.settings.add(app)
            }
        }
        .fileDialogDefaultDirectory(.applicationDirectory)
    }
}

extension LockedApp {
    fileprivate init?(bundleAt url: URL) {
        guard let bundle = Bundle(url: url),
            let id = bundle.bundleIdentifier ?? bundle.executableURL?.path
        else { return nil }
        self.init(id: id, name: FileManager.default.displayName(atPath: url.path))
    }
}
