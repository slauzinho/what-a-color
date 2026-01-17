import Foundation
import ServiceManagement

/// Manages launch at login functionality using macOS ServiceManagement framework
@MainActor
final class LaunchAtLoginManager {
    static let shared = LaunchAtLoginManager()

    private let service = SMAppService.mainApp

    private init() {}

    /// Whether the app is set to launch at login
    var isEnabled: Bool {
        service.status == .enabled
    }

    /// Enables or disables launch at login
    /// - Parameter enabled: Whether to enable launch at login
    /// - Throws: An error if the operation fails
    func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try service.register()
        } else {
            try service.unregister()
        }
    }

    /// The current status of the launch at login service
    var status: SMAppService.Status {
        service.status
    }
}
