import AppKit
import MouselockKit

enum DisplayCatalog {
    /// Connected displays, main display first.
    static func connected() -> [Display] {
        NSScreen.screens.compactMap { screen in
            let key = NSDeviceDescriptionKey("NSScreenNumber")
            guard let number = screen.deviceDescription[key] as? CGDirectDisplayID,
                let uuid = CGDisplayCreateUUIDFromDisplayID(number)?.takeRetainedValue(),
                let id = CFUUIDCreateString(nil, uuid) as String?
            else { return nil }
            return Display(id: id, name: screen.localizedName, bounds: CGDisplayBounds(number))
        }
    }
}
