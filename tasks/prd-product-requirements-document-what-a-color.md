# Product Requirements Document: What a Color

## Overview
**What a Color** is a lightweight native macOS utility app that provides a system-wide color picker accessible via a customizable keyboard shortcut. It displays the picked color's hex code, automatically copies it to the clipboard, and maintains a history of the last 20 colors accessible from the menu bar.

## Goals
- Provide instant access to a color picker from anywhere in macOS
- Minimize friction by auto-copying hex values to clipboard
- Keep a persistent history of recently picked colors for easy re-access
- Stay out of the user's way with a menu-bar-only presence

## Tech Stack
- **Language:** Swift
- **UI Framework:** SwiftUI
- **Target:** macOS 13.0+ (Ventura and later)
- **Architecture:** Menu bar app (LSUIElement)

---

## User Stories

### US-1: Global Hotkey Color Picker
**As a** user  
**I want to** press a keyboard shortcut to activate a color picker  
**So that** I can quickly sample any color on my screen

**Acceptance Criteria:**
- User can configure their preferred hotkey in settings
- Pressing the hotkey transforms cursor into a color picker/magnifier
- Picker shows a zoomed preview of the area under cursor
- Pressing Escape cancels the picker
- Works system-wide regardless of active application

### US-2: Color Capture & Copy
**As a** user  
**I want to** click to capture a color and have it copied automatically  
**So that** I can immediately paste the hex code where I need it

**Acceptance Criteria:**
- Clicking while picker is active captures the color at cursor position
- Hex code (format: #RRGGBB) is automatically copied to clipboard
- System notification confirms the captured color and hex code
- RGB values are also stored internally for the history

### US-3: Menu Bar Icon & Access
**As a** user  
**I want to** access the app from the menu bar  
**So that** it doesn't clutter my dock

**Acceptance Criteria:**
- App displays an icon in the macOS menu bar
- App does NOT appear in the Dock
- Clicking menu bar icon reveals dropdown menu
- Menu includes: color history, settings access, quit option

### US-4: Color History Display
**As a** user  
**I want to** see my last 20 picked colors in a dropdown  
**So that** I can quickly access colors I've used recently

**Acceptance Criteria:**
- Menu bar dropdown shows up to 20 color entries
- Each entry displays: color swatch + hex code
- Most recent color appears at the top
- When history exceeds 20 items, oldest is removed

### US-5: History Persistence
**As a** user  
**I want to** have my color history saved across app restarts  
**So that** I don't lose my recent colors

**Acceptance Criteria:**
- Color history is persisted to disk (UserDefaults or JSON file)
- History loads automatically on app launch
- Corrupted data is handled gracefully (reset to empty)

### US-6: History Interactions
**As a** user  
**I want to** interact with colors in my history  
**So that** I can copy them again or manage my history

**Acceptance Criteria:**
- Left-click on history item copies hex to clipboard
- Right-click shows context menu with options:
  - Copy Hex (#RRGGBB)
  - Copy RGB (rgb(R, G, B))
  - Delete from history
- Visual feedback confirms copy action

### US-7: Customizable Hotkey
**As a** user  
**I want to** set my own keyboard shortcut  
**So that** it doesn't conflict with my other apps

**Acceptance Criteria:**
- Settings panel allows recording a new hotkey
- Hotkey is validated (not a system-reserved shortcut)
- New hotkey takes effect immediately
- Hotkey preference persists across restarts

### US-8: Launch at Login
**As a** user  
**I want to** have the app start automatically when I log in  
**So that** it's always available when I need it

**Acceptance Criteria:**
- Settings includes "Launch at Login" toggle
- Uses macOS ServiceManagement for proper implementation
- Setting persists across restarts

---

## Non-Functional Requirements

- **Performance:** Color picker should activate within 200ms of hotkey press
- **Memory:** App should use < 50MB RAM when idle
- **Accessibility:** Support macOS accessibility permissions gracefully with clear prompts
- **Privacy:** No analytics, no network requests, fully offline operation

## Out of Scope (v1)
- Multiple color format displays in history
- Manual color entry
- Export functionality
- Color palettes/organization
- Sync across devices

---

## Technical Notes

### Required Permissions
- **Accessibility:** Required for global hotkey capture
- **Screen Recording:** Required for color sampling

### Key Frameworks
- `Carbon.HIToolbox` or `HotKey` library for global shortcuts
- `NSColorSampler` for native color picking
- `UserNotifications` for copy confirmations
- `ServiceManagement` for launch at login