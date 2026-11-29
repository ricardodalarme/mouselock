/// Everything the user can configure. Persisted by ``SettingsStore``.
public struct LockSettings: Codable, Equatable, Sendable {
    /// Lock regardless of which app is in front.
    public var locksEverywhere: Bool
    /// Apps that lock the cursor while they are in front.
    public var apps: [LockedApp]
    public var areaMode: AreaMode
    /// The size used when `areaMode` is ``AreaMode/centered``.
    public var customSize: AreaSize
    /// UUID of the display to lock to, or `nil` to follow the app in front.
    public var displayUUID: String?

    public init(
        locksEverywhere: Bool = false,
        apps: [LockedApp] = [.leagueOfLegends],
        areaMode: AreaMode = .wholeDisplay,
        customSize: AreaSize = .fullHD,
        displayUUID: String? = nil
    ) {
        self.locksEverywhere = locksEverywhere
        self.apps = apps
        self.areaMode = areaMode
        self.customSize = customSize
        self.displayUUID = displayUUID
    }

    /// Adds an app, or re-enables it if it is already listed.
    public mutating func add(_ app: LockedApp) {
        if let index = apps.firstIndex(where: { $0.id == app.id }) {
            apps[index].isEnabled = true
        } else {
            apps.append(app)
        }
    }

    public mutating func removeApp(id: LockedApp.ID) {
        apps.removeAll { $0.id == id }
    }
}

/// How large the locked area is.
public enum AreaMode: String, Codable, CaseIterable, Sendable {
    case wholeDisplay
    /// A custom size centered on the display, for games that don't fill it.
    case centered
}

/// A size in points.
public struct AreaSize: Codable, Equatable, Sendable {
    public var width: Int
    public var height: Int

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }

    public static let fullHD = AreaSize(width: 1920, height: 1080)
}
