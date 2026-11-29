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

    var symbol: String {
        switch self {
        case .needsPermission: "exclamationmark.triangle"
        case .paused: "pause.circle"
        case .waiting: "lock.open"
        case .locked: "lock.fill"
        }
    }
}
