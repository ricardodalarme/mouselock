/// An app that locks the cursor while it is in front.
public struct LockedApp: Codable, Equatable, Identifiable, Sendable {
    /// The bundle identifier, or the executable path for processes without one
    /// (common with Wine and other unbundled games).
    public let id: String
    public var name: String
    public var isEnabled: Bool

    public init(id: String, name: String, isEnabled: Bool = true) {
        self.id = id
        self.name = name
        self.isEnabled = isEnabled
    }

    /// The in-match client, not the launcher or the lobby.
    public static let leagueOfLegends = LockedApp(
        id: "com.riotgames.LeagueofLegends.GameClient",
        name: "League of Legends"
    )
}

/// The identity of a running process, as far as locking is concerned.
public struct AppIdentity: Equatable, Sendable {
    public var bundleIdentifier: String?
    public var executablePath: String?

    public init(bundleIdentifier: String?, executablePath: String?) {
        self.bundleIdentifier = bundleIdentifier
        self.executablePath = executablePath
    }

    /// The value to store in ``LockedApp/id``.
    public var preferredID: String? {
        bundleIdentifier ?? executablePath
    }

    public func matches(_ app: LockedApp) -> Bool {
        app.id == bundleIdentifier || app.id == executablePath
    }
}
