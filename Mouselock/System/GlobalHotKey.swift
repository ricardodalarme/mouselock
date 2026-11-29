import Carbon.HIToolbox

/// The system-wide ⌃⌥⌘L shortcut.
///
/// Carbon's hot key API remains the only way to register one without watching
/// every keystroke.
final class GlobalHotKey {
    static let symbols = "⌃⌥⌘L"

    private let action: () -> Void
    private var hotKey: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    /// Returns `nil` if the shortcut cannot be registered.
    init?(action: @escaping () -> Void) {
        self.action = action

        var pressed = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let installed = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, _, userData in
                guard let userData else { return OSStatus(eventNotHandledErr) }
                let address = Int(bitPattern: userData)
                // Carbon delivers application events on the main thread.
                MainActor.assumeIsolated {
                    guard let pointer = UnsafeRawPointer(bitPattern: address) else { return }
                    Unmanaged<GlobalHotKey>.fromOpaque(pointer).takeUnretainedValue().action()
                }
                return noErr
            },
            1,
            &pressed,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )
        guard installed == noErr else { return nil }

        let registered = RegisterEventHotKey(
            UInt32(kVK_ANSI_L),
            UInt32(controlKey | optionKey | cmdKey),
            EventHotKeyID(signature: OSType(0x4D4C_434B), id: 1),  // "MLCK"
            GetApplicationEventTarget(),
            0,
            &hotKey
        )
        guard registered == noErr else { return nil }
    }

    isolated deinit {
        if let hotKey { UnregisterEventHotKey(hotKey) }
        if let eventHandler { RemoveEventHandler(eventHandler) }
    }
}
