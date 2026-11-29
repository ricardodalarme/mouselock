import ApplicationServices
import CoreGraphics
import Foundation
import Synchronization

/// Keeps the cursor inside a rectangle using an active event tap.
///
/// The tap sees every mouse event before apps do, so a click can never land
/// outside the area. It runs on its own thread, because a slow callback delays
/// mouse input for the whole system. While nothing is locked the tap is disabled
/// and costs nothing.
///
/// Creating one requires Accessibility access. Call ``invalidate()`` when done,
/// and as soon as that access is revoked.
public final class CursorConfiner {
    private let handler: ConfinementHandler
    private let tap: EventTap

    /// Returns `nil` if the system refuses to create the event tap.
    public init?() {
        let handler = ConfinementHandler(warp: Self.warp)
        guard let tap = EventTap(handler: handler) else { return nil }
        self.handler = handler
        self.tap = tap
    }

    /// Confines the cursor to `rect`, edges included, or releases it when `nil`.
    public func confine(to rect: CGRect?) {
        let previous = handler.bounds.withLock { bounds in
            defer { bounds = rect }
            return bounds
        }
        guard previous != rect else { return }

        tap.setEnabled(rect != nil)

        // Pull the cursor in now rather than on its next movement.
        if let rect, let location = CGEvent(source: nil)?.location {
            let target = LockGeometry.clamp(location, to: rect)
            if target != location { Self.warp(to: target) }
        }
    }

    public func invalidate() {
        handler.bounds.withLock { $0 = nil }
        tap.invalidate()
    }

    deinit {
        tap.invalidate()
    }

    @Sendable private static func warp(to point: CGPoint) {
        CGWarpMouseCursorPosition(point)
        // A warp makes macOS ignore the mouse for a quarter of a second, which
        // shows up as stutter. Re-associating cancels that pause.
        CGAssociateMouseAndMouseCursorPosition(1)
    }
}

/// The work done for each event, separate from the tap so it can be tested.
final class ConfinementHandler: Sendable {
    let bounds = Mutex<CGRect?>(nil)
    private let warp: @Sendable (CGPoint) -> Void

    init(warp: @escaping @Sendable (CGPoint) -> Void) {
        self.warp = warp
    }

    /// Moves `event` inside the bounds if needed. Events already inside are left
    /// untouched, which keeps high polling rate mice smooth.
    func confine(_ event: CGEvent) {
        guard let rect = bounds.withLock({ $0 }) else { return }
        let location = event.location
        let target = LockGeometry.clamp(location, to: rect)
        guard target != location else { return }
        event.location = target
        warp(target)
    }
}

/// An event tap and the thread that services it.
///
/// `@unchecked Sendable`: both stored properties are immutable, and the Core
/// Foundation functions used on `port` are thread safe.
private final class EventTap: @unchecked Sendable {
    private static let eventTypes: [CGEventType] = [
        .mouseMoved,
        .leftMouseDown, .leftMouseUp, .leftMouseDragged,
        .rightMouseDown, .rightMouseUp, .rightMouseDragged,
        .otherMouseDown, .otherMouseUp, .otherMouseDragged,
        .scrollWheel,
    ]

    /// Passed to the C callback. Owned by the tap's thread, so it outlives every
    /// callback.
    private final class Context: @unchecked Sendable {
        let handler: ConfinementHandler
        /// Written once, before the thread that reads it starts.
        var port: CFMachPort?

        init(handler: ConfinementHandler) {
            self.handler = handler
        }
    }

    private let port: CFMachPort

    init?(handler: ConfinementHandler) {
        let context = Context(handler: handler)
        let mask = Self.eventTypes.reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }

        guard
            let port = CGEvent.tapCreate(
                tap: .cghidEventTap,
                place: .headInsertEventTap,
                options: .defaultTap,
                eventsOfInterest: mask,
                callback: { _, type, event, userInfo in
                    guard let userInfo else { return Unmanaged.passUnretained(event) }
                    let context = Unmanaged<Context>.fromOpaque(userInfo).takeUnretainedValue()
                    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                        // Never revive a tap without permission: that can freeze
                        // all mouse input.
                        if let port = context.port,
                            context.handler.bounds.withLock({ $0 != nil }),
                            AXIsProcessTrusted()
                        {
                            CGEvent.tapEnable(tap: port, enable: true)
                        }
                    } else {
                        context.handler.confine(event)
                    }
                    return Unmanaged.passUnretained(event)
                },
                userInfo: Unmanaged.passUnretained(context).toOpaque()
            )
        else { return nil }

        CGEvent.tapEnable(tap: port, enable: false)
        context.port = port
        self.port = port

        let thread = Thread { [self, context] in
            // `nil` if the port was invalidated before this thread got going.
            guard let source = CFMachPortCreateRunLoopSource(nil, self.port, 0) else { return }
            CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
            // Wake once a second to notice invalidation.
            while CFMachPortIsValid(self.port) {
                CFRunLoopRunInMode(.defaultMode, 1, false)
            }
            withExtendedLifetime(context) {}
        }
        thread.name = "Mouselock event tap"
        thread.qualityOfService = .userInteractive
        thread.start()
    }

    func setEnabled(_ enabled: Bool) {
        CGEvent.tapEnable(tap: port, enable: enabled)
    }

    func invalidate() {
        CGEvent.tapEnable(tap: port, enable: false)
        CFMachPortInvalidate(port)
    }
}
