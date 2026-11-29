import CoreGraphics

/// A connected display.
public struct Display: Equatable, Identifiable, Sendable {
    /// A UUID that stays stable across reconnects and restarts.
    public let id: String
    public var name: String
    /// Bounds in Quartz global coordinates.
    public var bounds: CGRect

    public init(id: String, name: String, bounds: CGRect) {
        self.id = id
        self.name = name
        self.bounds = bounds
    }

    /// Chooses the display to lock to. In order of preference:
    ///
    /// 1. the display the user picked, if connected;
    /// 2. the display showing most of `window`;
    /// 3. the display already locked to;
    /// 4. the display under the cursor;
    /// 5. the first display.
    ///
    /// - Parameters:
    ///   - displays: Connected displays, main display first.
    ///   - window: Frame of the locked app's window, if the lock is for an app.
    public static func target(
        among displays: [Display],
        preferred: Display.ID?,
        window: CGRect?,
        current: Display.ID?,
        cursor: CGPoint?
    ) -> Display? {
        func display(_ id: Display.ID?) -> Display? {
            displays.first { $0.id == id }
        }

        func visibleArea(of window: CGRect, on display: Display) -> CGFloat {
            let overlap = display.bounds.intersection(window)
            return overlap.isNull ? 0 : overlap.width * overlap.height
        }

        if let chosen = display(preferred) { return chosen }
        if let window,
            let best = displays.max(by: {
                visibleArea(of: window, on: $0) < visibleArea(of: window, on: $1)
            }),
            visibleArea(of: window, on: best) > 0
        {
            return best
        }
        if let kept = display(current) { return kept }
        if let cursor, let hovered = displays.first(where: { $0.bounds.contains(cursor) }) {
            return hovered
        }
        return displays.first
    }
}
