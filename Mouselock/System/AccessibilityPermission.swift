import AppKit
import ApplicationServices

/// Accessibility access, which macOS requires before an app may alter input.
enum AccessibilityPermission {
    static var isGranted: Bool {
        AXIsProcessTrusted()
    }

    /// Shows the system prompt and lists Mouselock in System Settings.
    static func request() {
        // The value of `kAXTrustedCheckOptionPrompt`, which is imported as a
        // mutable global and therefore unusable with strict concurrency.
        AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    static func openSystemSettings() {
        let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        guard let url = URL(string: pane) else { return }
        NSWorkspace.shared.open(url)
    }
}
