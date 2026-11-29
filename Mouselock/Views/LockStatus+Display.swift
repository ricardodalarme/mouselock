import MouselockKit
import SwiftUI

extension LockStatus {
    var title: LocalizedStringKey {
        switch self {
        case .needsPermission: "Accessibility access needed"
        case .paused: "Paused"
        case .waiting: "Cursor is free"
        case .locked(.everywhere): "Cursor locked"
        case .locked(.app(let name)): "Locked for \(name)"
        }
    }
}
