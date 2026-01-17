import Foundation

/// Manages color history with persistence to UserDefaults
final class ColorHistoryManager {
    private static let userDefaultsKey = "colorHistory"
    private static let maxHistoryCount = 20

    private let userDefaults: UserDefaults

    /// The current list of colors in history (most recent first)
    private(set) var colors: [Color] = []

    /// Creates a ColorHistoryManager with the specified UserDefaults
    /// - Parameter userDefaults: The UserDefaults instance to use for persistence
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        loadHistory()
    }

    /// Adds a color to the history
    /// - Parameter color: The color to add
    /// If the color already exists, it will be moved to the front
    func addColor(_ color: Color) {
        // Remove if already exists (to move to front)
        colors.removeAll { $0 == color }

        // Insert at the beginning (most recent first)
        colors.insert(color, at: 0)

        // Trim to max count
        if colors.count > Self.maxHistoryCount {
            colors = Array(colors.prefix(Self.maxHistoryCount))
        }

        saveHistory()
    }

    /// Removes a color from the history
    /// - Parameter color: The color to remove
    func removeColor(_ color: Color) {
        colors.removeAll { $0 == color }
        saveHistory()
    }

    /// Clears all color history
    func clearHistory() {
        colors = []
        saveHistory()
    }

    /// Loads history from UserDefaults
    /// If data is corrupted, resets to empty array
    private func loadHistory() {
        guard let data = userDefaults.data(forKey: Self.userDefaultsKey) else {
            colors = []
            return
        }

        do {
            colors = try JSONDecoder().decode([Color].self, from: data)
        } catch {
            // Handle corrupted data gracefully - reset to empty
            colors = []
            userDefaults.removeObject(forKey: Self.userDefaultsKey)
        }
    }

    /// Saves history to UserDefaults
    private func saveHistory() {
        guard let data = try? JSONEncoder().encode(colors) else {
            return
        }
        userDefaults.set(data, forKey: Self.userDefaultsKey)
    }
}
