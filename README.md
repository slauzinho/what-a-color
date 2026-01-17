# What a Color

A lightweight native macOS menu bar utility that provides a system-wide color picker accessible via a customizable keyboard shortcut.

## Features

- **Global Color Picker** - Press a hotkey (default: `Cmd+Shift+C`) to activate a native color sampler from anywhere
- **Automatic Clipboard Copy** - Captured color hex codes are automatically copied to the clipboard
- **Color History** - Maintains the last 20 colors in a menu bar dropdown
- **Context Menu** - Right-click colors to copy as hex, copy as RGB, or delete
- **Customizable Hotkey** - Configure your preferred keyboard shortcut in settings
- **Launch at Login** - Optional automatic startup
- **Persistent Storage** - Color history survives app restarts

## Requirements

- macOS 13.0 (Ventura) or later
- Swift 6.2+

## Building

### Using Swift Package Manager

Clone the repository and build using Swift:

```bash
git clone https://github.com/yourusername/what-a-color.git
cd what-a-color
swift build -c release
```

The built executable will be at `.build/release/WhatAColor`.

### Running from Source

For development, you can build and run directly:

```bash
swift run
```

### Creating an App Bundle (Optional)

To create a proper macOS app bundle that can be placed in `/Applications`:

```bash
swift build -c release

# Create app bundle structure
mkdir -p "What a Color.app/Contents/MacOS"
cp .build/release/WhatAColor "What a Color.app/Contents/MacOS/"

# Create Info.plist
cat > "What a Color.app/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>WhatAColor</string>
    <key>CFBundleIdentifier</key>
    <string>com.whatcolor.app</string>
    <key>CFBundleName</key>
    <string>What a Color</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF
```

## Permissions

The app requires the following permissions:

- **Accessibility** - Required for global hotkey capture
- **Screen Recording** - Required for color sampling

On first launch, the app will prompt you to grant these permissions and guide you to the appropriate System Settings pages.

## Usage

1. Launch the app - an eyedropper icon appears in the menu bar
2. Press `Cmd+Shift+C` (or your custom hotkey) to activate the color picker
3. Click anywhere on screen to sample a color
4. The hex code is automatically copied to your clipboard
5. Click the menu bar icon to view your color history

### Settings

Access settings from the menu bar dropdown to:
- Configure a custom keyboard shortcut
- Enable/disable launch at login

## Dependencies

- [HotKey](https://github.com/soffes/HotKey) - For global keyboard shortcut registration

## Project Structure

```
what-a-color/
├── Package.swift                 # Swift Package Manager manifest
├── Sources/WhatAColor/
│   ├── WhatAColor.swift         # App entry point & AppDelegate
│   ├── Color.swift              # Color model
│   ├── ColorHistoryManager.swift
│   ├── HotkeyManager.swift
│   ├── HotkeyRecorderView.swift
│   ├── SettingsWindowController.swift
│   ├── PermissionsManager.swift
│   ├── NotificationManager.swift
│   └── LaunchAtLoginManager.swift
└── README.md
```

## License

MIT License
