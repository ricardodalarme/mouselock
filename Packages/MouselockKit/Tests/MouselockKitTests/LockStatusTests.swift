import Testing

@testable import MouselockKit

struct LockStatusTests {
    let game = AppIdentity(
        bundleIdentifier: LockedApp.leagueOfLegends.id,
        executablePath: "/Applications/Game.app/Contents/MacOS/Game"
    )
    let browser = AppIdentity(bundleIdentifier: "com.apple.Safari", executablePath: nil)

    private func status(
        _ settings: LockSettings = LockSettings(),
        paused: Bool = false,
        permission: Bool = true,
        frontmost: AppIdentity?,
        ownApp: Bool = false
    ) -> LockStatus {
        LockStatus.resolve(
            settings: settings,
            isPaused: paused,
            hasPermission: permission,
            frontmost: frontmost,
            isOwnAppFrontmost: ownApp
        )
    }

    @Test func `a listed app in front locks`() {
        #expect(status(frontmost: game) == .locked(.app(name: "League of Legends")))
    }

    @Test func `other apps do not lock`() {
        #expect(status(frontmost: browser) == .waiting)
        #expect(status(frontmost: nil) == .waiting)
    }

    @Test func `a disabled app does not lock`() {
        var settings = LockSettings()
        settings.apps[0].isEnabled = false

        #expect(status(settings, frontmost: game) == .waiting)
    }

    @Test func `locking everywhere covers other apps`() {
        let settings = LockSettings(locksEverywhere: true)

        #expect(status(settings, frontmost: browser) == .locked(.everywhere))
        #expect(status(settings, frontmost: nil) == .locked(.everywhere))
    }

    @Test func `a listed app is reported even when locking everywhere`() {
        let settings = LockSettings(locksEverywhere: true)

        #expect(status(settings, frontmost: game) == .locked(.app(name: "League of Legends")))
    }

    @Test func `unbundled apps match by executable path`() {
        let path = "/Users/me/Wine/game.exe"
        let settings = LockSettings(apps: [LockedApp(id: path, name: "Wine game")])
        let process = AppIdentity(bundleIdentifier: nil, executablePath: path)

        #expect(status(settings, frontmost: process) == .locked(.app(name: "Wine game")))
    }

    @Test func `missing permission outranks everything`() {
        #expect(status(paused: true, permission: false, frontmost: game) == .needsPermission)
    }

    @Test func `pausing releases the lock`() {
        #expect(status(paused: true, frontmost: game) == .paused)
    }

    @Test func `Mouselock itself is never locked`() {
        let settings = LockSettings(locksEverywhere: true)

        #expect(status(settings, frontmost: browser, ownApp: true) == .waiting)
    }

    @Test func `adding a listed app enables it instead of duplicating it`() {
        var settings = LockSettings()
        settings.apps[0].isEnabled = false

        settings.add(.leagueOfLegends)

        #expect(settings.apps == [.leagueOfLegends])
    }
}
