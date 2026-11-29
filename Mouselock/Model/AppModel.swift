import AppKit
import MouselockKit
import Observation
import os

/// Connects the settings and the state of the system to the cursor confiner.
@Observable
final class AppModel {
    var settings: LockSettings {
        didSet {
            guard settings != oldValue else { return }
            store.save(settings)
            refresh()
        }
    }

    var isPaused = false {
        didSet { refresh() }
    }

    private(set) var status = LockStatus.waiting
    private(set) var displays: [Display] = []
    /// Apps that are running now, as candidates for the app list.
    private(set) var runningApps: [LockedApp] = []
    private(set) var isHotKeyAvailable = true

    /// Set by the menu bar label, the only view that exists from launch and so
    /// the only one that can hand over SwiftUI's `openSettings` action.
    @ObservationIgnored var openSettingsAction: (() -> Void)? {
        didSet { showPendingSettings() }
    }

    @ObservationIgnored private let store = SettingsStore()
    @ObservationIgnored private var confiner: CursorConfiner?
    @ObservationIgnored private var lockedDisplayID: Display.ID?
    @ObservationIgnored private var hotKey: GlobalHotKey?
    @ObservationIgnored private var activationObserver: (any NSObjectProtocol)?
    @ObservationIgnored private var monitoring: Task<Void, Never>?
    @ObservationIgnored private var isSettingsRequestPending = false

    private let logger = Logger(subsystem: "mxrlkn.mouselock", category: "lock")

    init() {
        settings = store.load()
    }

    func start() {
        // Persist right away, so imported preferences are only imported once.
        store.save(settings)

        hotKey = GlobalHotKey { [weak self] in self?.isPaused.toggle() }
        isHotKeyAvailable = hotKey != nil

        // React to app switches immediately.
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }

        // Everything else has no reliable notification: Accessibility access,
        // moved windows and rearranged displays.
        monitoring = Task { [weak self] in
            while !Task.isCancelled {
                self?.refresh()
                try? await Task.sleep(for: .milliseconds(500))
            }
        }

        if !AccessibilityPermission.isGranted {
            AccessibilityPermission.request()
            showSettings()
        }
    }

    func stop() {
        monitoring?.cancel()
        if let activationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activationObserver)
        }
        confiner?.invalidate()
        confiner = nil
    }

    func showSettings() {
        isSettingsRequestPending = true
        showPendingSettings()
    }

    private func showPendingSettings() {
        guard isSettingsRequestPending, let openSettingsAction else { return }
        isSettingsRequestPending = false
        NSApp.activate()
        openSettingsAction()
    }

    private func refresh() {
        let connected = DisplayCatalog.connected()
        if connected != displays { displays = connected }

        // Menus don't re-read AppKit state when they open, so publish it.
        let running = Self.currentRunningApps()
        if running != runningApps { runningApps = running }

        let application = NSWorkspace.shared.frontmostApplication
        var newStatus = LockStatus.resolve(
            settings: settings,
            isPaused: isPaused,
            hasPermission: updateConfiner(),
            frontmost: application.map(AppIdentity.init),
            isOwnAppFrontmost: application == .current
        )

        var area: CGRect?
        if case .locked(let reason) = newStatus {
            var window: CGRect?
            if case .app = reason, connected.count > 1, let application {
                window = WindowLocator.mainWindowFrame(of: application.processIdentifier)
            }
            let display = Display.target(
                among: connected,
                preferred: settings.displayUUID,
                window: window,
                current: lockedDisplayID,
                cursor: CGEvent(source: nil)?.location
            )
            if let display {
                lockedDisplayID = display.id
                area = LockGeometry.lockRect(
                    in: display.bounds, mode: settings.areaMode, customSize: settings.customSize)
            } else {
                newStatus = .waiting
            }
        } else {
            lockedDisplayID = nil
        }

        confiner?.confine(to: area)

        if newStatus != status {
            logger.info("Status: \(String(describing: newStatus), privacy: .public)")
            status = newStatus
        }
    }

    private static func currentRunningApps() -> [LockedApp] {
        var apps: [LockedApp.ID: LockedApp] = [:]
        for application in NSWorkspace.shared.runningApplications
        where application.activationPolicy == .regular && application != .current {
            guard let id = AppIdentity(application).preferredID else { continue }
            apps[id] = LockedApp(id: id, name: application.localizedName ?? id)
        }
        return apps.values.sorted {
            ($0.name.localizedLowercase, $0.id) < ($1.name.localizedLowercase, $1.id)
        }
    }

    /// Creates or discards the confiner as Accessibility access comes and goes.
    /// Returns whether the cursor can be confined.
    private func updateConfiner() -> Bool {
        guard AccessibilityPermission.isGranted else {
            confiner?.invalidate()
            confiner = nil
            return false
        }
        if confiner == nil { confiner = CursorConfiner() }
        return confiner != nil
    }
}

extension AppIdentity {
    init(_ application: NSRunningApplication) {
        self.init(
            bundleIdentifier: application.bundleIdentifier,
            executablePath: application.executableURL?.path
        )
    }
}
