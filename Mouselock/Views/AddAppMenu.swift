import MouselockKit
import SwiftUI

/// Adds one of the running apps. This is the easy way to add a game whose app is
/// buried inside a launcher's bundle: start it, then pick it here.
struct AddAppMenu: View {
    let model: AppModel

    var body: some View {
        Menu("Add Running App") {
            let candidates = unlistedApps
            if candidates.isEmpty {
                Text("No other apps are running")
            } else {
                ForEach(candidates) { app in
                    Button(app.name) { model.settings.add(app) }
                }
            }
        }
    }

    private var unlistedApps: [LockedApp] {
        let listed = Set(model.settings.apps.map(\.id))
        return model.runningApps.filter { !listed.contains($0.id) }
    }
}
