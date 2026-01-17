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

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "eyedropper", accessibilityDescription: "Color Picker")
        }

        menu = NSMenu()
        setupMenuItems()
        statusItem?.menu = menu
    }

    private func setupMenuItems() {
        guard let menu = menu else { return }

        // Color history section placeholder
        let historyPlaceholder = NSMenuItem(title: "No colors yet", action: nil, keyEquivalent: "")
        historyPlaceholder.isEnabled = false
        menu.addItem(historyPlaceholder)

        // Separator between sections
        menu.addItem(NSMenuItem.separator())

        // Settings menu item
        let settingsItem = NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        // Quit option
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }

    @objc private func openSettings() {
        // Settings functionality will be implemented later
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
