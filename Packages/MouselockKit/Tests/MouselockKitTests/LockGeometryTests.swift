import CoreGraphics
import Testing

@testable import MouselockKit

struct LockGeometryTests {
    let display = CGRect(x: 0, y: 0, width: 2560, height: 1440)

    @Test func `whole display keeps the cursor one point from each edge`() {
        let rect = LockGeometry.lockRect(in: display, mode: .wholeDisplay, customSize: .fullHD)

        #expect(rect == CGRect(x: 1, y: 1, width: 2558, height: 1438))
    }

    @Test func `custom size is centered`() {
        let rect = LockGeometry.lockRect(in: display, mode: .centered, customSize: .fullHD)

        #expect(rect == CGRect(x: 321, y: 181, width: 1918, height: 1078))
    }

    @Test func `displays left of the main display keep their own origin`() {
        let secondary = CGRect(x: -1920, y: 200, width: 1920, height: 1080)

        let rect = LockGeometry.lockRect(in: secondary, mode: .wholeDisplay, customSize: .fullHD)

        #expect(rect == CGRect(x: -1919, y: 201, width: 1918, height: 1078))
    }

    @Test func `custom size never exceeds the display`() {
        let small = CGRect(x: 0, y: 0, width: 1512, height: 982)

        let rect = LockGeometry.lockRect(in: small, mode: .centered, customSize: .fullHD)

        #expect(rect == small.insetBy(dx: 1, dy: 1))
    }

    @Test(arguments: [0, -50, 20])
    func `tiny or invalid sizes fall back to the minimum`(side: Int) {
        let rect = LockGeometry.lockRect(
            in: display,
            mode: .centered,
            customSize: AreaSize(width: side, height: side)
        )

        #expect(rect.size == CGSize(width: 98, height: 98))
    }

    @Test(arguments: [
        (CGPoint(x: 50, y: 50), CGPoint(x: 50, y: 50)),
        (CGPoint(x: 0, y: 50), CGPoint(x: 10, y: 50)),
        (CGPoint(x: 500, y: 500), CGPoint(x: 110, y: 110)),
        (CGPoint(x: 110, y: 10), CGPoint(x: 110, y: 10)),
    ])
    func `clamping includes the edges`(point: CGPoint, expected: CGPoint) {
        let rect = CGRect(x: 10, y: 10, width: 100, height: 100)

        #expect(LockGeometry.clamp(point, to: rect) == expected)
    }
}
