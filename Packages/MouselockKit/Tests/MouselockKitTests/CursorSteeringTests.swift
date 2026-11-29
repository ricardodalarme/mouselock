import CoreGraphics
import Testing

@testable import MouselockKit

struct CursorSteeringTests {
    let rect = CGRect(x: 0, y: 0, width: 100, height: 100)

    private func move(
        _ steering: inout CursorSteering, from location: CGPoint, by delta: CGVector,
        at time: Double
    ) -> CGPoint? {
        steering.target(location: location, delta: delta, timestamp: time, in: rect)
    }

    @Test func `the cursor is steered one step ahead`() {
        var steering = CursorSteering()

        let target = move(
            &steering, from: CGPoint(x: 50, y: 50), by: CGVector(dx: 5, dy: -3), at: 1)

        #expect(target == CGPoint(x: 55, y: 47))
    }

    @Test func `the step never leaves the area`() {
        var steering = CursorSteering()

        let target = move(
            &steering, from: CGPoint(x: 98, y: 1), by: CGVector(dx: 10, dy: -10), at: 1)

        #expect(target == CGPoint(x: 100, y: 0))
    }

    @Test func `the previous warp is taken out of the next delta`() {
        var steering = CursorSteering()
        _ = move(&steering, from: CGPoint(x: 50, y: 50), by: CGVector(dx: 5, dy: 0), at: 1)
        steering.didWarp(at: 1.5)

        // The mouse moved 2 further, and macOS adds the 5 of the warp.
        let target = move(&steering, from: CGPoint(x: 57, y: 50), by: CGVector(dx: 7, dy: 0), at: 2)

        #expect(target == CGPoint(x: 59, y: 50))
    }

    @Test func `moving away from an edge is immediate`() {
        var steering = CursorSteering()
        _ = move(&steering, from: CGPoint(x: 95, y: 50), by: CGVector(dx: 20, dy: 0), at: 1)
        steering.didWarp(at: 1.5)

        // Pulled back by 4; the delta also carries the warp of 5 to the edge.
        let target = move(&steering, from: CGPoint(x: 96, y: 50), by: CGVector(dx: 1, dy: 0), at: 2)

        #expect(target == CGPoint(x: 92, y: 50))
    }

    @Test func `events older than the last warp are skipped and reset the correction`() {
        var steering = CursorSteering()
        _ = move(&steering, from: CGPoint(x: 50, y: 50), by: CGVector(dx: 5, dy: 0), at: 1)
        steering.didWarp(at: 3)

        let stale = move(&steering, from: CGPoint(x: 60, y: 50), by: CGVector(dx: 1, dy: 0), at: 2)
        let next = move(&steering, from: CGPoint(x: 60, y: 50), by: CGVector(dx: 1, dy: 0), at: 4)

        #expect(stale == nil)
        #expect(next == CGPoint(x: 61, y: 50))
    }
}
