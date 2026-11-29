import CoreGraphics
import Testing

@testable import MouselockKit

struct DisplayTests {
    let main = Display(
        id: "main", name: "Built-in", bounds: CGRect(x: 0, y: 0, width: 1512, height: 982))
    let external = Display(
        id: "external", name: "External", bounds: CGRect(x: -1920, y: 0, width: 1920, height: 1080))

    private func target(
        preferred: String? = nil,
        window: CGRect? = nil,
        current: String? = nil,
        cursor: CGPoint? = nil
    ) -> String? {
        Display.target(
            among: [main, external],
            preferred: preferred,
            window: window,
            current: current,
            cursor: cursor
        )?.id
    }

    @Test func `the chosen display wins`() {
        #expect(target(preferred: "external", window: main.bounds, current: "main") == "external")
    }

    @Test func `a disconnected choice falls back to the app window`() {
        #expect(target(preferred: "gone", window: external.bounds) == "external")
    }

    @Test func `the window's larger half decides`() {
        let straddling = CGRect(x: -300, y: 0, width: 1000, height: 500)

        #expect(target(window: straddling, current: "external") == "main")
    }

    @Test func `the current display is kept while the cursor is elsewhere`() {
        #expect(target(current: "external", cursor: CGPoint(x: 10, y: 10)) == "external")
    }

    @Test func `a new lock starts on the display under the cursor`() {
        #expect(target(cursor: CGPoint(x: -10, y: 10)) == "external")
    }

    @Test func `an off-screen window is ignored`() {
        let offScreen = CGRect(x: 9000, y: 9000, width: 10, height: 10)

        #expect(target(window: offScreen, cursor: CGPoint(x: -10, y: 10)) == "external")
    }

    @Test func `the first display is the last resort`() {
        #expect(target() == "main")
    }

    @Test func `no displays means no target`() {
        #expect(
            Display.target(among: [], preferred: nil, window: nil, current: nil, cursor: nil) == nil
        )
    }
}
