import AppKit
import Carbon.HIToolbox
import HotKey

/// Manages global hotkey registration and persistence
@MainActor
final class HotkeyManager {
    private static let keyCodeKey = "hotkeyKeyCode"
    private static let modifiersKey = "hotkeyModifiers"

    /// Default hotkey: Cmd+Shift+C
    private static let defaultKeyCode: UInt32 = UInt32(kVK_ANSI_C)
    private static let defaultModifiers: NSEvent.ModifierFlags = [.command, .shift]

    private let userDefaults: UserDefaults
    private var hotKey: HotKey?

    /// Callback invoked when the hotkey is triggered
    var onHotkeyTriggered: (() -> Void)?

    /// The current key code for the hotkey
    private(set) var keyCode: UInt32

    /// The current modifier flags for the hotkey
    private(set) var modifiers: NSEvent.ModifierFlags

    /// Creates a HotkeyManager with the specified UserDefaults
    /// - Parameter userDefaults: The UserDefaults instance to use for persistence
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults

        // Load saved preferences or use defaults
        if userDefaults.object(forKey: Self.keyCodeKey) != nil {
            self.keyCode = UInt32(userDefaults.integer(forKey: Self.keyCodeKey))
            self.modifiers = NSEvent.ModifierFlags(rawValue: UInt(userDefaults.integer(forKey: Self.modifiersKey)))
        } else {
            self.keyCode = Self.defaultKeyCode
            self.modifiers = Self.defaultModifiers
        }
    }

    /// Registers the global hotkey with the current settings
    func registerHotkey() {
        // Unregister any existing hotkey
        unregisterHotkey()

        // Convert to HotKey's Key type
        guard let key = Key(carbonKeyCode: keyCode) else {
            return
        }

        // Convert NSEvent.ModifierFlags to HotKey's NSEventModifierFlags
        var hotKeyModifiers: NSEvent.ModifierFlags = []
        if modifiers.contains(.command) {
            hotKeyModifiers.insert(.command)
        }
        if modifiers.contains(.shift) {
            hotKeyModifiers.insert(.shift)
        }
        if modifiers.contains(.option) {
            hotKeyModifiers.insert(.option)
        }
        if modifiers.contains(.control) {
            hotKeyModifiers.insert(.control)
        }

        hotKey = HotKey(key: key, modifiers: hotKeyModifiers)
        hotKey?.keyDownHandler = { [weak self] in
            self?.onHotkeyTriggered?()
        }
    }

    /// Unregisters the current global hotkey
    func unregisterHotkey() {
        hotKey = nil
    }

    /// Updates the hotkey with new key code and modifiers
    /// - Parameters:
    ///   - keyCode: The new key code
    ///   - modifiers: The new modifier flags
    func updateHotkey(keyCode: UInt32, modifiers: NSEvent.ModifierFlags) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        savePreferences()
        registerHotkey()
    }

    /// Saves the current hotkey preferences to UserDefaults
    private func savePreferences() {
        userDefaults.set(Int(keyCode), forKey: Self.keyCodeKey)
        userDefaults.set(Int(modifiers.rawValue), forKey: Self.modifiersKey)
    }

    /// Resets the hotkey to default settings
    func resetToDefault() {
        updateHotkey(keyCode: Self.defaultKeyCode, modifiers: Self.defaultModifiers)
    }

    /// Returns a human-readable string for the current hotkey
    var hotkeyDisplayString: String {
        var parts: [String] = []

        if modifiers.contains(.control) {
            parts.append("⌃")
        }
        if modifiers.contains(.option) {
            parts.append("⌥")
        }
        if modifiers.contains(.shift) {
            parts.append("⇧")
        }
        if modifiers.contains(.command) {
            parts.append("⌘")
        }

        if let key = Key(carbonKeyCode: keyCode) {
            parts.append(key.description.uppercased())
        }

        return parts.joined()
    }
}
