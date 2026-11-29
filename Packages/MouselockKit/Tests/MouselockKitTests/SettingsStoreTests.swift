import Foundation
import Testing

@testable import MouselockKit

final class SettingsStoreTests {
    private let suiteName = "MouselockKitTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let store: SettingsStore

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suiteName))
        store = SettingsStore(defaults: defaults)
    }

    deinit {
        defaults.removePersistentDomain(forName: suiteName)
    }

    @Test func `a fresh install gets the defaults`() {
        #expect(store.load() == LockSettings())
    }

    @Test func `settings survive a round trip`() {
        let settings = LockSettings(
            locksEverywhere: true,
            apps: [LockedApp(id: "a", name: "A", isEnabled: false)],
            areaMode: .centered,
            customSize: AreaSize(width: 800, height: 600),
            displayUUID: "uuid"
        )

        store.save(settings)

        #expect(store.load() == settings)
    }

    @Test func `version 0 preferences are imported`() {
        defaults.set("1280", forKey: "width")
        defaults.set(true, forKey: "active")
        defaults.set([LockedApp.leagueOfLegends.id: true], forKey: "activegames")

        let settings = store.load()

        #expect(settings.locksEverywhere)
        #expect(settings.apps == [.leagueOfLegends])
        #expect(settings.areaMode == .centered)
        #expect(settings.customSize == AreaSize(width: 1280, height: 1080))
    }

    @Test func `an app left unchecked in version 0 stays disabled`() {
        defaults.set("1920", forKey: "width")

        #expect(store.load().apps.map(\.isEnabled) == [false])
    }

    @Test func `saved settings take precedence over version 0 preferences`() {
        defaults.set("1280", forKey: "width")
        store.save(LockSettings())

        #expect(store.load() == LockSettings())
    }

    @Test func `corrupt data falls back to the defaults`() {
        defaults.set(Data("nonsense".utf8), forKey: SettingsStore.key)

        #expect(store.load() == LockSettings())
    }
}
