import MouselockKit
import SwiftUI
import UniformTypeIdentifiers

/// Where the cursor locks.
struct AppsSection: View {
    @Bindable var model: AppModel
    @State private var isChoosingApp = false

    var body: some View {
        Section("Lock Cursor In") {
            ForEach($model.settings.apps) { $app in
                LabeledContent(app.name) {
                    Button("Remove \(app.name)", systemImage: "minus.circle") {
                        model.settings.removeApp(id: app.id)
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    Toggle(app.name, isOn: $app.isEnabled)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .controlSize(.mini)
                }
                .help(app.id)
            }
            Toggle("All apps", isOn: $model.settings.locksEverywhere)
            HStack {
                AddAppMenu(model: model)
                    .fixedSize()
                Spacer()
                Button("Choose App…") { isChoosingApp = true }
            }
        }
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
