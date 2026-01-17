import AppKit
import Carbon.HIToolbox

/// A custom view that records keyboard shortcuts for hotkey configuration
@MainActor
final class HotkeyRecorderView: NSView {
    /// Callback when a valid hotkey is recorded
    var onHotkeyRecorded: ((UInt32, NSEvent.ModifierFlags) -> Void)?

    /// Callback when recording state changes
    var onRecordingStateChanged: ((Bool) -> Void)?

    private var isRecording = false
    private var displayedKeyCode: UInt32?
    private var displayedModifiers: NSEvent.ModifierFlags = []

    private let textField: NSTextField
    private let recordButton: NSButton
    private let clearButton: NSButton

    /// System-reserved shortcuts that cannot be used
    private static let reservedShortcuts: Set<String> = [
        "⌘Q",      // Quit
        "⌘H",      // Hide
        "⌘M",      // Minimize
        "⌘W",      // Close Window
        "⌘Tab",    // App Switcher
        "⌘Space",  // Spotlight
        "⌃Space",  // Input Source Switch
        "⌘⌥Esc",   // Force Quit
        "⌃⌘Space", // Emoji Picker
    ]

    override init(frame frameRect: NSRect) {
        textField = NSTextField(frame: .zero)
        recordButton = NSButton(frame: .zero)
        clearButton = NSButton(frame: .zero)

        super.init(frame: frameRect)

        setupViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        // Text field to display current hotkey
        textField.isEditable = false
        textField.isSelectable = false
        textField.isBezeled = true
        textField.bezelStyle = .roundedBezel
        textField.alignment = .center
        textField.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .medium)
        textField.placeholderString = "No hotkey set"
        textField.translatesAutoresizingMaskIntoConstraints = false
        addSubview(textField)

        // Record button
        recordButton.title = "Record"
        recordButton.bezelStyle = .rounded
        recordButton.target = self
        recordButton.action = #selector(recordButtonClicked)
        recordButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(recordButton)

        // Clear button
        clearButton.title = "Reset"
        clearButton.bezelStyle = .rounded
        clearButton.target = self
        clearButton.action = #selector(clearButtonClicked)
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(clearButton)

        NSLayoutConstraint.activate([
            textField.leadingAnchor.constraint(equalTo: leadingAnchor),
            textField.centerYAnchor.constraint(equalTo: centerYAnchor),
            textField.widthAnchor.constraint(equalToConstant: 120),
            textField.heightAnchor.constraint(equalToConstant: 24),

            recordButton.leadingAnchor.constraint(equalTo: textField.trailingAnchor, constant: 8),
            recordButton.centerYAnchor.constraint(equalTo: centerYAnchor),

            clearButton.leadingAnchor.constraint(equalTo: recordButton.trailingAnchor, constant: 4),
            clearButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            clearButton.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor),
        ])
    }

    /// Sets the displayed hotkey
    func setHotkey(keyCode: UInt32, modifiers: NSEvent.ModifierFlags) {
        displayedKeyCode = keyCode
        displayedModifiers = modifiers
        updateDisplay()
    }

    private func updateDisplay() {
        if let keyCode = displayedKeyCode {
            textField.stringValue = formatHotkey(keyCode: keyCode, modifiers: displayedModifiers)
            textField.textColor = .labelColor
        } else {
            textField.stringValue = ""
            textField.textColor = .secondaryLabelColor
        }
    }

    private func formatHotkey(keyCode: UInt32, modifiers: NSEvent.ModifierFlags) -> String {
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

        parts.append(keyName(for: keyCode))

        return parts.joined()
    }

    private func keyName(for keyCode: UInt32) -> String {
        // Map common key codes to display names
        switch Int(keyCode) {
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_ANSI_0: return "0"
        case kVK_ANSI_1: return "1"
        case kVK_ANSI_2: return "2"
        case kVK_ANSI_3: return "3"
        case kVK_ANSI_4: return "4"
        case kVK_ANSI_5: return "5"
        case kVK_ANSI_6: return "6"
        case kVK_ANSI_7: return "7"
        case kVK_ANSI_8: return "8"
        case kVK_ANSI_9: return "9"
        case kVK_Return: return "↩"
        case kVK_Tab: return "Tab"
        case kVK_Space: return "Space"
        case kVK_Delete: return "⌫"
        case kVK_Escape: return "Esc"
        case kVK_F1: return "F1"
        case kVK_F2: return "F2"
        case kVK_F3: return "F3"
        case kVK_F4: return "F4"
        case kVK_F5: return "F5"
        case kVK_F6: return "F6"
        case kVK_F7: return "F7"
        case kVK_F8: return "F8"
        case kVK_F9: return "F9"
        case kVK_F10: return "F10"
        case kVK_F11: return "F11"
        case kVK_F12: return "F12"
        case kVK_LeftArrow: return "←"
        case kVK_RightArrow: return "→"
        case kVK_UpArrow: return "↑"
        case kVK_DownArrow: return "↓"
        case kVK_Home: return "Home"
        case kVK_End: return "End"
        case kVK_PageUp: return "PgUp"
        case kVK_PageDown: return "PgDn"
        case kVK_ANSI_Minus: return "-"
        case kVK_ANSI_Equal: return "="
        case kVK_ANSI_LeftBracket: return "["
        case kVK_ANSI_RightBracket: return "]"
        case kVK_ANSI_Backslash: return "\\"
        case kVK_ANSI_Semicolon: return ";"
        case kVK_ANSI_Quote: return "'"
        case kVK_ANSI_Comma: return ","
        case kVK_ANSI_Period: return "."
        case kVK_ANSI_Slash: return "/"
        case kVK_ANSI_Grave: return "`"
        default: return "?"
        }
    }

    @objc private func recordButtonClicked() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    @objc private func clearButtonClicked() {
        // Reset to default (Cmd+Shift+C)
        let defaultKeyCode = UInt32(kVK_ANSI_C)
        let defaultModifiers: NSEvent.ModifierFlags = [.command, .shift]

        displayedKeyCode = defaultKeyCode
        displayedModifiers = defaultModifiers
        updateDisplay()
        onHotkeyRecorded?(defaultKeyCode, defaultModifiers)
    }

    private func startRecording() {
        isRecording = true
        recordButton.title = "Cancel"
        textField.stringValue = "Press shortcut..."
        textField.textColor = .systemBlue
        window?.makeFirstResponder(self)
        onRecordingStateChanged?(true)
    }

    private func stopRecording() {
        isRecording = false
        recordButton.title = "Record"
        updateDisplay()
        onRecordingStateChanged?(false)
    }

    override var acceptsFirstResponder: Bool {
        return isRecording
    }

    override func keyDown(with event: NSEvent) {
        guard isRecording else {
            super.keyDown(with: event)
            return
        }

        // Escape cancels recording
        if event.keyCode == kVK_Escape {
            stopRecording()
            return
        }

        // Get modifier flags (only the relevant ones)
        let modifiers = event.modifierFlags.intersection([.command, .shift, .option, .control])

        // Require at least one modifier key
        if modifiers.isEmpty {
            showValidationError("Shortcut must include Command, Option, Control, or Shift")
            return
        }

        let keyCode = UInt32(event.keyCode)
        let hotkeyString = formatHotkey(keyCode: keyCode, modifiers: modifiers)

        // Check if this is a reserved system shortcut
        if Self.reservedShortcuts.contains(hotkeyString) {
            showValidationError("'\(hotkeyString)' is reserved by macOS")
            return
        }

        // Valid hotkey recorded
        displayedKeyCode = keyCode
        displayedModifiers = modifiers
        stopRecording()
        onHotkeyRecorded?(keyCode, modifiers)
    }

    override func flagsChanged(with event: NSEvent) {
        // Don't process modifier-only presses
        if !isRecording {
            super.flagsChanged(with: event)
        }
    }

    private func showValidationError(_ message: String) {
        // Brief visual feedback
        textField.stringValue = message
        textField.textColor = .systemRed

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self = self, self.isRecording else { return }
            self.textField.stringValue = "Press shortcut..."
            self.textField.textColor = .systemBlue
        }
    }
}
