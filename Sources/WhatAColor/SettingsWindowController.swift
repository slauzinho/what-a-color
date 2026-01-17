import AppKit

@MainActor
final class SettingsWindowController: NSWindowController {
    static let shared = SettingsWindowController()

    private var hotkeyRecorderView: HotkeyRecorderView?
    private var hotkeyManager: HotkeyManager?
    private var launchAtLoginCheckbox: NSButton?

    private init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 200),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Settings"
        window.center()
        window.isReleasedWhenClosed = false

        super.init(window: window)

        setupContent()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Configures the settings window with a hotkey manager
    func configure(hotkeyManager: HotkeyManager) {
        self.hotkeyManager = hotkeyManager
        hotkeyRecorderView?.setHotkey(keyCode: hotkeyManager.keyCode, modifiers: hotkeyManager.modifiers)
    }

    private func setupContent() {
        guard let window = window else { return }

        let contentView = NSView(frame: window.contentView?.bounds ?? .zero)
        contentView.autoresizingMask = [.width, .height]

        // Section title
        let sectionTitle = NSTextField(labelWithString: "Keyboard Shortcut")
        sectionTitle.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        sectionTitle.textColor = .labelColor
        sectionTitle.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(sectionTitle)

        // Hotkey label
        let hotkeyLabel = NSTextField(labelWithString: "Color Picker Hotkey:")
        hotkeyLabel.font = NSFont.systemFont(ofSize: 13)
        hotkeyLabel.textColor = .labelColor
        hotkeyLabel.alignment = .right
        hotkeyLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(hotkeyLabel)

        // Hotkey recorder view
        let recorder = HotkeyRecorderView(frame: .zero)
        recorder.translatesAutoresizingMaskIntoConstraints = false
        recorder.onHotkeyRecorded = { [weak self] keyCode, modifiers in
            self?.hotkeyManager?.updateHotkey(keyCode: keyCode, modifiers: modifiers)
        }
        recorder.onRecordingStateChanged = { [weak self] isRecording in
            // Temporarily unregister hotkey while recording to prevent conflicts
            if isRecording {
                self?.hotkeyManager?.unregisterHotkey()
            } else {
                self?.hotkeyManager?.registerHotkey()
            }
        }
        hotkeyRecorderView = recorder
        contentView.addSubview(recorder)

        // Help text
        let helpText = NSTextField(labelWithString: "Click 'Record' and press your desired shortcut. Must include a modifier key (⌘, ⌥, ⌃, or ⇧).")
        helpText.font = NSFont.systemFont(ofSize: 11)
        helpText.textColor = .secondaryLabelColor
        helpText.lineBreakMode = .byWordWrapping
        helpText.preferredMaxLayoutWidth = 340
        helpText.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(helpText)

        // General section title
        let generalSectionTitle = NSTextField(labelWithString: "General")
        generalSectionTitle.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        generalSectionTitle.textColor = .labelColor
        generalSectionTitle.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(generalSectionTitle)

        // Launch at Login checkbox
        let launchCheckbox = NSButton(checkboxWithTitle: "Launch at Login", target: self, action: #selector(launchAtLoginToggled(_:)))
        launchCheckbox.translatesAutoresizingMaskIntoConstraints = false
        launchCheckbox.state = LaunchAtLoginManager.shared.isEnabled ? .on : .off
        launchAtLoginCheckbox = launchCheckbox
        contentView.addSubview(launchCheckbox)

        NSLayoutConstraint.activate([
            // Section title
            sectionTitle.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            sectionTitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            // Hotkey label
            hotkeyLabel.topAnchor.constraint(equalTo: sectionTitle.bottomAnchor, constant: 16),
            hotkeyLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            hotkeyLabel.widthAnchor.constraint(equalToConstant: 130),

            // Hotkey recorder
            recorder.centerYAnchor.constraint(equalTo: hotkeyLabel.centerYAnchor),
            recorder.leadingAnchor.constraint(equalTo: hotkeyLabel.trailingAnchor, constant: 8),
            recorder.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            recorder.heightAnchor.constraint(equalToConstant: 28),

            // Help text
            helpText.topAnchor.constraint(equalTo: recorder.bottomAnchor, constant: 12),
            helpText.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            helpText.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            // General section title
            generalSectionTitle.topAnchor.constraint(equalTo: helpText.bottomAnchor, constant: 20),
            generalSectionTitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            // Launch at Login checkbox
            launchCheckbox.topAnchor.constraint(equalTo: generalSectionTitle.bottomAnchor, constant: 12),
            launchCheckbox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
        ])

        window.contentView = contentView
    }

    func showWindow() {
        // Update display with current hotkey when showing
        if let manager = hotkeyManager {
            hotkeyRecorderView?.setHotkey(keyCode: manager.keyCode, modifiers: manager.modifiers)
        }
        // Update launch at login checkbox state
        launchAtLoginCheckbox?.state = LaunchAtLoginManager.shared.isEnabled ? .on : .off
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func launchAtLoginToggled(_ sender: NSButton) {
        let shouldEnable = sender.state == .on
        do {
            try LaunchAtLoginManager.shared.setEnabled(shouldEnable)
        } catch {
            // Revert checkbox state on failure
            sender.state = shouldEnable ? .off : .on
            // Show error alert
            let alert = NSAlert()
            alert.messageText = "Failed to Update Setting"
            alert.informativeText = "Could not \(shouldEnable ? "enable" : "disable") launch at login: \(error.localizedDescription)"
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
}
