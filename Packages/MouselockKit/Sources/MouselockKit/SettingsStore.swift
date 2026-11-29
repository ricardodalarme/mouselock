import Foundation

/// Loads and saves ``LockSettings``, importing preferences written by Mouselock
/// 0.x on first use.
public struct SettingsStore {
    static let key = "settings"

    private enum LegacyKey {
        static let width = "width"
        static let height = "height"
        static let always = "active"
        static let apps = "activegames"
        static let all = [width, height, always, apps]
    }

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func load() -> LockSettings {
        if let data = defaults.data(forKey: Self.key),
            let settings = try? JSONDecoder().decode(LockSettings.self, from: data)
        {
            return settings
        }
        return legacySettings() ?? LockSettings()
    }

    public func save(_ settings: LockSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: Self.key)
    }

    /// Mouselock 0.x always locked to a centered area, 1920×1080 unless changed,
    /// and only stored the values the user had touched.
    private func legacySettings() -> LockSettings? {
        guard LegacyKey.all.contains(where: { defaults.object(forKey: $0) != nil }) else {
            return nil
        }

        func side(_ key: String, default fallback: Int) -> Int {
            defaults.string(forKey: key).flatMap { Int($0) } ?? fallback
        }

        var league = LockedApp.leagueOfLegends
        let enabled = defaults.dictionary(forKey: LegacyKey.apps) as? [String: Bool]
        league.isEnabled = enabled?[league.id] ?? false

        return LockSettings(
            locksEverywhere: defaults.bool(forKey: LegacyKey.always),
            apps: [league],
            areaMode: .centered,
            customSize: AreaSize(
                width: side(LegacyKey.width, default: AreaSize.fullHD.width),
                height: side(LegacyKey.height, default: AreaSize.fullHD.height)
            )
        )
    }
}
