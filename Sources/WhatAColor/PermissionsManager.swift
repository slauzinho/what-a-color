import AppKit

@MainActor
final class PermissionsManager {
    static let shared = PermissionsManager()

    private init() {}

    // MARK: - Permission Status

    var hasAccessibilityPermission: Bool {
        AXIsProcessTrusted()
    }

    var hasScreenRecordingPermission: Bool {
        // Screen recording permission is checked by attempting to capture screen content
        // CGWindowListCreateImage returns nil if permission is denied
        let screenRect = CGRect(x: 0, y: 0, width: 1, height: 1)
        let imageRef = CGWindowListCreateImage(
            screenRect,
            .optionOnScreenOnly,
            kCGNullWindowID,
            .bestResolution
        )
        return imageRef != nil
    }

    // MARK: - Permission Checking

    func checkPermissionsOnLaunch() {
        // Check both permissions and show alerts for any that are missing
        var missingPermissions: [String] = []

        if !hasAccessibilityPermission {
            missingPermissions.append("Accessibility")
        }

        if !hasScreenRecordingPermission {
            missingPermissions.append("Screen Recording")
        }

        if !missingPermissions.isEmpty {
            showPermissionAlert(for: missingPermissions)
        }
    }

    // MARK: - Permission Alerts

    private func showPermissionAlert(for permissions: [String]) {
        let alert = NSAlert()
        alert.alertStyle = .warning

        let permissionList = permissions.joined(separator: " and ")
        alert.messageText = "\(permissionList) Permission Required"

        var informativeText = "What a Color needs the following permissions to work properly:\n\n"

        if permissions.contains("Accessibility") {
            informativeText += "• Accessibility: Required for the global keyboard shortcut to trigger the color picker from anywhere.\n\n"
        }

        if permissions.contains("Screen Recording") {
            informativeText += "• Screen Recording: Required to sample colors from any location on your screen.\n\n"
        }

        informativeText += "Please grant these permissions in System Settings > Privacy & Security."

        alert.informativeText = informativeText
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Later")

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            openSystemSettings(for: permissions)
        }
    }

    private func openSystemSettings(for permissions: [String]) {
        // Open the most relevant privacy settings pane
        // Prioritize Accessibility since it's more commonly needed first
        if permissions.contains("Accessibility") {
            openAccessibilitySettings()
        } else if permissions.contains("Screen Recording") {
            openScreenRecordingSettings()
        }
    }

    func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    func openScreenRecordingSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Request Accessibility Permission

    nonisolated func requestAccessibilityPermission() {
        // This will trigger the system permission dialog if not already trusted
        // Using the string value directly to avoid concurrency issues with the global constant
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    // MARK: - Feature Availability

    /// Returns true if all required permissions are granted
    var canUseColorPicker: Bool {
        hasAccessibilityPermission && hasScreenRecordingPermission
    }

    /// Shows an appropriate error message when trying to use the color picker without permissions
    func showMissingPermissionError() {
        var missing: [String] = []

        if !hasAccessibilityPermission {
            missing.append("Accessibility")
        }

        if !hasScreenRecordingPermission {
            missing.append("Screen Recording")
        }

        guard !missing.isEmpty else { return }

        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "Permission Required"

        let permissionList = missing.joined(separator: " and ")
        alert.informativeText = "Cannot pick colors without \(permissionList) permission. Would you like to open System Settings to grant access?"

        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Cancel")

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            openSystemSettings(for: missing)
        }
    }
}
