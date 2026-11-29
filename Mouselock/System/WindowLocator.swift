import CoreGraphics
import Foundation

enum WindowLocator {
    /// The frame of a process's largest on-screen window, in Quartz coordinates.
    /// Reading frames does not require Screen Recording access.
    static func mainWindowFrame(of processID: pid_t) -> CGRect? {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard
            let windows = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]]
        else { return nil }

        return
            windows
            .filter { $0[kCGWindowOwnerPID as String] as? pid_t == processID }
            .compactMap { window in
                (window[kCGWindowBounds as String] as? NSDictionary)
                    .flatMap { CGRect(dictionaryRepresentation: $0) }
            }
            .max { $0.width * $0.height < $1.width * $1.height }
    }
}
