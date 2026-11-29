import CoreGraphics

/// Pure geometry in Quartz global coordinates: the origin is the top-left corner
/// of the main display and y grows downward.
public enum LockGeometry {
    /// Distance kept from the edge, so the cursor stays strictly inside the area.
    public static let edgeInset: CGFloat = 1

    /// Smallest custom side length that is honoured.
    public static let minimumSide = 100

    /// The rectangle the cursor may occupy, edges included.
    public static func lockRect(
        in display: CGRect,
        mode: AreaMode,
        customSize: AreaSize
    ) -> CGRect {
        let size =
            switch mode {
            case .wholeDisplay:
                display.size
            case .centered:
                CGSize(
                    width: min(CGFloat(max(customSize.width, minimumSide)), display.width),
                    height: min(CGFloat(max(customSize.height, minimumSide)), display.height)
                )
            }
        let area = CGRect(
            x: display.midX - size.width / 2,
            y: display.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
        return area.insetBy(dx: edgeInset, dy: edgeInset)
    }

    /// The point in `rect`, edges included, that is closest to `point`.
    public static func clamp(_ point: CGPoint, to rect: CGRect) -> CGPoint {
        CGPoint(
            x: min(max(point.x, rect.minX), rect.maxX),
            y: min(max(point.y, rect.minY), rect.maxY)
        )
    }
}
