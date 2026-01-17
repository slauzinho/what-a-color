import Foundation

/// Represents a color with hex code and RGB values
struct Color: Codable, Equatable, Hashable {
    let hexCode: String
    let red: Int
    let green: Int
    let blue: Int

    /// Creates a Color from a hex code string
    /// - Parameter hex: Hex color code (with or without # prefix)
    init?(hex: String) {
        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if hexString.hasPrefix("#") {
            hexString.removeFirst()
        }

        guard hexString.count == 6,
              let hexValue = UInt32(hexString, radix: 16) else {
            return nil
        }

        self.hexCode = "#\(hexString.uppercased())"
        self.red = Int((hexValue >> 16) & 0xFF)
        self.green = Int((hexValue >> 8) & 0xFF)
        self.blue = Int(hexValue & 0xFF)
    }

    /// Creates a Color from RGB values
    /// - Parameters:
    ///   - red: Red component (0-255)
    ///   - green: Green component (0-255)
    ///   - blue: Blue component (0-255)
    init?(red: Int, green: Int, blue: Int) {
        guard (0...255).contains(red),
              (0...255).contains(green),
              (0...255).contains(blue) else {
            return nil
        }

        self.red = red
        self.green = green
        self.blue = blue
        self.hexCode = String(format: "#%02X%02X%02X", red, green, blue)
    }

    /// Returns the color in RGB format: rgb(R, G, B)
    var rgbString: String {
        "rgb(\(red), \(green), \(blue))"
    }
}
