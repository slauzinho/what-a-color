import AppKit

@main
struct WhatAColorApp {
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var menu: NSMenu?
    private var historyManager: ColorHistoryManager!
    private var hotkeyManager: HotkeyManager!
    private var historyMenuItems: [NSMenuItem] = []
    private var emptyStateItem: NSMenuItem?
    private var separatorItem: NSMenuItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        historyManager = ColorHistoryManager()
        setupMenuBar()
        setupHotkey()
        NotificationManager.shared.requestAuthorization()

        // Check permissions on launch and show prompts if needed
        PermissionsManager.shared.checkPermissionsOnLaunch()
    }

    private func setupHotkey() {
        hotkeyManager = HotkeyManager()
        hotkeyManager.onHotkeyTriggered = { [weak self] in
            self?.triggerColorPicker()
        }
        hotkeyManager.registerHotkey()

        // Configure settings window with hotkey manager
        SettingsWindowController.shared.configure(hotkeyManager: hotkeyManager)
    }

    private func triggerColorPicker() {
        // Check if we have the required permissions before attempting to pick colors
        if !PermissionsManager.shared.canUseColorPicker {
            PermissionsManager.shared.showMissingPermissionError()
            return
        }

        let sampler = NSColorSampler()
        sampler.show { [weak self] selectedColor in
            MainActor.assumeIsolated {
                guard let self = self, let color = selectedColor else {
                    // User cancelled (pressed Escape) or picker was dismissed
                    return
                }

                // Convert NSColor to our Color model
                // Ensure we're in RGB color space
                guard let rgbColor = color.usingColorSpace(.sRGB) else {
                    return
                }

                let red = Int(round(rgbColor.redComponent * 255))
                let green = Int(round(rgbColor.greenComponent * 255))
                let blue = Int(round(rgbColor.blueComponent * 255))

                if let newColor = Color(red: red, green: green, blue: blue) {
                    self.historyManager.addColor(newColor)

                    // Copy to clipboard immediately
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    pasteboard.setString(newColor.hexCode, forType: .string)

                    // Show confirmation notification
                    NotificationManager.shared.showColorCopiedNotification(hexCode: newColor.hexCode)
                }
            }
        }
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "eyedropper", accessibilityDescription: "Color Picker")
        }

        menu = NSMenu()
        menu?.delegate = self
        setupMenuItems()
        statusItem?.menu = menu
    }

    private func setupMenuItems() {
        guard let menu = menu else { return }

        // Build color history section
        updateHistorySection()

        // Separator between sections
        separatorItem = NSMenuItem.separator()
        menu.addItem(separatorItem!)

        // Settings menu item
        let settingsItem = NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        // Quit option
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }

    private func updateHistorySection() {
        guard let menu = menu else { return }

        // Remove existing history items
        for item in historyMenuItems {
            menu.removeItem(item)
        }
        historyMenuItems.removeAll()

        if let emptyItem = emptyStateItem {
            menu.removeItem(emptyItem)
            emptyStateItem = nil
        }

        let colors = historyManager.colors

        if colors.isEmpty {
            // Show empty state
            let placeholder = NSMenuItem(title: "No colors yet", action: nil, keyEquivalent: "")
            placeholder.isEnabled = false
            emptyStateItem = placeholder

            // Insert at beginning of menu
            menu.insertItem(placeholder, at: 0)
        } else {
            // Show color history (most recent first, already sorted by ColorHistoryManager)
            for (index, color) in colors.enumerated() {
                let menuItem = createColorMenuItem(for: color)
                historyMenuItems.append(menuItem)
                menu.insertItem(menuItem, at: index)
            }
        }
    }

    private func createColorMenuItem(for color: Color) -> NSMenuItem {
        let menuItem = NSMenuItem(title: color.hexCode, action: #selector(colorItemClicked(_:)), keyEquivalent: "")
        menuItem.target = self
        menuItem.representedObject = color

        // Create color swatch image
        let swatchSize = NSSize(width: 16, height: 16)
        let swatchImage = NSImage(size: swatchSize)
        swatchImage.lockFocus()

        let nsColor = NSColor(
            red: CGFloat(color.red) / 255.0,
            green: CGFloat(color.green) / 255.0,
            blue: CGFloat(color.blue) / 255.0,
            alpha: 1.0
        )
        nsColor.setFill()

        let rect = NSRect(origin: .zero, size: swatchSize)
        let path = NSBezierPath(roundedRect: rect, xRadius: 3, yRadius: 3)
        path.fill()

        // Add subtle border
        NSColor.gray.withAlphaComponent(0.3).setStroke()
        path.lineWidth = 0.5
        path.stroke()

        swatchImage.unlockFocus()

        menuItem.image = swatchImage

        // Create submenu for right-click context actions
        let submenu = NSMenu()

        let copyHexItem = NSMenuItem(title: "Copy Hex", action: #selector(copyHexClicked(_:)), keyEquivalent: "")
        copyHexItem.target = self
        copyHexItem.representedObject = color
        submenu.addItem(copyHexItem)

        let copyRGBItem = NSMenuItem(title: "Copy RGB", action: #selector(copyRGBClicked(_:)), keyEquivalent: "")
        copyRGBItem.target = self
        copyRGBItem.representedObject = color
        submenu.addItem(copyRGBItem)

        submenu.addItem(NSMenuItem.separator())

        let deleteItem = NSMenuItem(title: "Delete from History", action: #selector(deleteColorClicked(_:)), keyEquivalent: "")
        deleteItem.target = self
        deleteItem.representedObject = color
        submenu.addItem(deleteItem)

        menuItem.submenu = submenu

        return menuItem
    }

    @objc private func colorItemClicked(_ sender: NSMenuItem) {
        guard let color = sender.representedObject as? Color else { return }
        copyToClipboard(color.hexCode)
    }

    @objc private func copyHexClicked(_ sender: NSMenuItem) {
        guard let color = sender.representedObject as? Color else { return }
        copyToClipboard(color.hexCode)
    }

    @objc private func copyRGBClicked(_ sender: NSMenuItem) {
        guard let color = sender.representedObject as? Color else { return }
        copyToClipboard(color.rgbString)
    }

    @objc private func deleteColorClicked(_ sender: NSMenuItem) {
        guard let color = sender.representedObject as? Color else { return }
        historyManager.removeColor(color)
        updateHistorySection()
    }

    private func copyToClipboard(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        NotificationManager.shared.showColorCopiedNotification(hexCode: text)
    }

    @objc private func openSettings() {
        SettingsWindowController.shared.showWindow()
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}

extension AppDelegate: NSMenuDelegate {
    func menuWillOpen(_ menu: NSMenu) {
        // Refresh history when menu opens to reflect any changes
        updateHistorySection()
    }
}
