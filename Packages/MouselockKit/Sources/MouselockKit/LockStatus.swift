/// What Mouselock is doing right now, and why.
public enum LockStatus: Equatable, Sendable {
    /// Accessibility access is missing, so the cursor cannot be confined.
    case needsPermission
    case paused
    /// Ready, but nothing calls for a lock.
    case waiting
    case locked(LockReason)

    public var isLocked: Bool {
        if case .locked = self { true } else { false }
    }

    /// Decides the status from the current circumstances.
    ///
    /// - Parameters:
    ///   - frontmost: The app in front, or `nil` if there is none.
    ///   - isOwnAppFrontmost: Whether Mouselock itself is in front. The lock is
    ///     released then, so its settings are always reachable.
    public static func resolve(
        settings: LockSettings,
        isPaused: Bool,
        hasPermission: Bool,
        frontmost: AppIdentity?,
        isOwnAppFrontmost: Bool
    ) -> LockStatus {
        if !hasPermission { return .needsPermission }
        if isPaused { return .paused }
        if isOwnAppFrontmost { return .waiting }
        if let frontmost,
            let app = settings.apps.first(where: { $0.isEnabled && frontmost.matches($0) })
        {
            return .locked(.app(name: app.name))
        }
        return settings.locksEverywhere ? .locked(.everywhere) : .waiting
    }
}

public enum LockReason: Equatable, Sendable {
    case everywhere
    case app(name: String)
}
