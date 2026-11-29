import AppKit

/// Keeps the cursor inside a rectangle by watching mouse movement and warping the
/// cursor. Input itself is never intercepted or altered, and no special access is
/// needed.
@MainActor
public final class CursorConfiner {
    private var rect: CGRect?
    private var steering = CursorSteering()
    private var monitor: Any?

    public init() {}

    /// Confines the cursor to `rect`, edges included, or releases it when `nil`.
    /// `rect` is in Quartz global coordinates.
    public func confine(to rect: CGRect?) {
        guard rect != self.rect else { return }
        self.rect = rect

        if rect == nil {
            stopMonitoring()
        } else if monitor == nil {
            monitor = NSEvent.addGlobalMonitorForEvents(
                matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
            ) { [weak self] event in
                self?.steer(event)
            }
        }
    }

    private func steer(_ event: NSEvent) {
        guard let rect else { return }
        // A global monitor reports AppKit screen coordinates, whose y axis starts
        // at the bottom of the main display.
        let mainDisplayHeight = CGDisplayBounds(CGMainDisplayID()).height
        let location = CGPoint(
            x: event.locationInWindow.x,
            y: mainDisplayHeight - event.locationInWindow.y
        )
        guard
            let target = steering.target(
                location: location,
                delta: CGVector(dx: event.deltaX, dy: event.deltaY),
                timestamp: event.timestamp,
                in: rect
            )
        else { return }

        CGWarpMouseCursorPosition(target)
        steering.didWarp(at: ProcessInfo.processInfo.systemUptime)
    }

    private func stopMonitoring() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        steering = CursorSteering()
    }

    isolated deinit {
        stopMonitoring()
    }
}
