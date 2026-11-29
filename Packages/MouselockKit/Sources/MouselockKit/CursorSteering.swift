import CoreGraphics
import Foundation

/// Decides where to put the cursor after each movement, using the method of the
/// original Mouselock.
///
/// macOS moves the cursor as usual. For every movement the cursor is then warped
/// one step ahead, kept inside the area, so it is steered away from the edge
/// instead of being pulled back after crossing it. The next event's delta includes
/// the distance of that warp, which has to be taken out again.
struct CursorSteering {
    private var lastCorrection = CGVector.zero
    private var lastWarpTime: TimeInterval?

    /// - Parameters:
    ///   - location: The cursor position reported by the event.
    ///   - delta: The movement reported by the event.
    ///   - timestamp: When the event happened, in system uptime.
    ///   - rect: The area to stay in, edges included.
    /// - Returns: Where to warp to, or `nil` to leave the cursor alone.
    mutating func target(
        location: CGPoint, delta: CGVector, timestamp: TimeInterval, in rect: CGRect
    ) -> CGPoint? {
        // An event from before the last warp describes a position that is gone.
        if let lastWarpTime, timestamp <= lastWarpTime {
            lastCorrection = .zero
            return nil
        }
        let target = LockGeometry.clamp(
            CGPoint(
                x: location.x + delta.dx - lastCorrection.dx,
                y: location.y + delta.dy - lastCorrection.dy
            ),
            to: rect
        )
        lastCorrection = CGVector(dx: target.x - location.x, dy: target.y - location.y)
        return target
    }

    /// Records when the warp to the last target happened.
    mutating func didWarp(at time: TimeInterval) {
        lastWarpTime = time
    }
}
