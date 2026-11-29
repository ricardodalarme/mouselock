import AppKit
import MouselockKit

/// The app icon's mouse, drawn as a template image so the menu bar can tint it.
/// Filled while locked, outlined while free and faded while paused.
enum MenuBarIcon {
    static func image(for status: LockStatus) -> NSImage? {
        switch status {
        case .needsPermission:
            NSImage(systemSymbolName: "exclamationmark.triangle", accessibilityDescription: nil)
        case .paused:
            mouse(filled: false, opacity: 0.4)
        case .waiting:
            mouse(filled: false)
        case .locked:
            mouse(filled: true)
        }
    }

    private static func mouse(filled: Bool, opacity: CGFloat = 1) -> NSImage {
        let image = NSImage(size: NSSize(width: 14, height: 18), flipped: true) { canvas in
            let line: CGFloat = 1.5
            let body = canvas.insetBy(dx: 1.5, dy: 1)
            let color = NSColor.black.withAlphaComponent(opacity)
            color.set()

            // Inset by half the line, so both styles have the same outer size.
            let outline = body.insetBy(dx: line / 2, dy: line / 2)
            let shape = NSBezierPath(
                roundedRect: outline, xRadius: outline.width / 2, yRadius: outline.width / 2)
            shape.lineWidth = line
            if filled { shape.fill() }
            shape.stroke()

            let wheel = NSBezierPath()
            wheel.move(to: NSPoint(x: body.midX, y: body.minY + 4))
            wheel.line(to: NSPoint(x: body.midX, y: body.minY + 6.5))
            wheel.lineWidth = line
            wheel.lineCapStyle = .round
            // On the filled mouse the wheel is a hole.
            if filled { NSGraphicsContext.current?.compositingOperation = .destinationOut }
            wheel.stroke()
            return true
        }
        image.isTemplate = true
        return image
    }
}
