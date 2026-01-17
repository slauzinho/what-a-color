<p align="center">
  <img src="icon1.png" width="128" height="128" alt="What a Color icon">
</p>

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

### Build the App Bundle

The app must be built as a proper `.app` bundle (required for notifications and other macOS features):

```bash
git clone https://github.com/yourusername/what-a-color.git
cd what-a-color
./scripts/build-app.sh
```

This creates `What a Color.app` in the project root.

### Install

Drag `What a Color.app` to your Applications folder, or run:

```bash
cp -r "What a Color.app" /Applications/
```

### Development

For development, you still need to run as an app bundle:

```bash
./scripts/build-app.sh
open "What a Color.app"
```

> **Note:** Running `swift run` directly will crash because macOS notifications require a proper app bundle with a bundle identifier.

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
# what-a-color
