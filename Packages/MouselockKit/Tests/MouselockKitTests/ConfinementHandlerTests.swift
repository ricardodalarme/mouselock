import CoreGraphics
import Synchronization
import Testing

@testable import MouselockKit

struct ConfinementHandlerTests {
    private final class Warps: Sendable {
        let points = Mutex<[CGPoint]>([])
    }

    private let warps = Warps()
    private let handler: ConfinementHandler

    init() {
        let warps = warps
        handler = ConfinementHandler { point in
            warps.points.withLock { $0.append(point) }
        }
    }

    private func event(
        _ type: CGEventType, at point: CGPoint, button: CGMouseButton = .left
    ) throws -> CGEvent {
        try #require(
            CGEvent(
                mouseEventSource: nil, mouseType: type, mouseCursorPosition: point,
                mouseButton: button))
    }

    private var warpedTo: [CGPoint] {
        warps.points.withLock { $0 }
    }

    @Test(arguments: [
        CGEventType.mouseMoved, .leftMouseDown, .leftMouseUp, .leftMouseDragged,
        .rightMouseDown, .otherMouseDown, .otherMouseDragged,
    ])
    func `events outside the bounds are pulled inside`(type: CGEventType) throws {
        handler.bounds.withLock { $0 = CGRect(x: 0, y: 0, width: 100, height: 100) }
        let event = try event(type, at: CGPoint(x: 150, y: -20))

        handler.confine(event)

        #expect(event.location == CGPoint(x: 100, y: 0))
        #expect(warpedTo == [CGPoint(x: 100, y: 0)])
    }

    @Test func `events inside the bounds are left alone`() throws {
        handler.bounds.withLock { $0 = CGRect(x: 0, y: 0, width: 100, height: 100) }
        let event = try event(.mouseMoved, at: CGPoint(x: 40, y: 60))

        handler.confine(event)

        #expect(event.location == CGPoint(x: 40, y: 60))
        #expect(warpedTo.isEmpty)
    }

    @Test func `nothing happens while released`() throws {
        let event = try event(.mouseMoved, at: CGPoint(x: 5000, y: 5000))

        handler.confine(event)

        #expect(event.location == CGPoint(x: 5000, y: 5000))
        #expect(warpedTo.isEmpty)
    }
}
