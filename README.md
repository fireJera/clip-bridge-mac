<div align="center">

  <img src="Assets.xcassets/AppIcon.appiconset/icon_512x512.png" width="128" height="128">

  # ClipBridge

  **A lightweight and elegant clipboard history manager for macOS**

  [![Build Status](https://github.com/yourusername/clipbridge/workflows/Build%20and%20Release/badge.svg)](https://github.com/yourusername/clipbridge/actions)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
  [![macOS](https://img.shields.io/badge/macOS-11.0+-blue.svg)](https://www.apple.com/macos)

  [Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [FAQ](#-faq) • [Privacy](#-privacy)

</div>

---

## ✨ Features

- 📋 **Automatic Monitoring** - Seamlessly captures everything you copy
- 🔍 **Instant Search** - Full-text search across your clipboard history
- ⚡ **Quick Access** - Menu bar dropdown with instant restore
- 🖥️ **Main Window** - Full-featured history viewer with filters
- ⌨️ **Global Shortcuts** - Keyboard shortcuts for power users
  - `⌘⇧V` - Show/Hide main window
  - `⌘⇧C` - Quick paste most recent item
  - `⌘⇧1-9` - Quick paste items 1-9
  - `⌘⇧K` - Clear all history (with two-step confirmation)
  - `⌘⇧P` - Toggle privacy mode
- 🌐 **Multi-Language Support** - Available in Simplified Chinese, English, Traditional Chinese, and Japanese
- 🎨 **Beautiful Interface** - Native SwiftUI design with system theme support
- 🔒 **Privacy First** - Privacy mode, excluded apps, sensitive content filtering
- 💾 **Smart Storage** - Auto-deduplication, pinned items, configurable limits
- 🌐 **Content Types** - Smart detection for text, URLs, images, emails, phone numbers, colors
- 📤 **Export** - Export history to JSON or CSV
- 🎯 **Advanced Filters** - Filter by type, source app, date range
- 🏷️ **User Categories** - Create custom categories to organize your clipboard items (e.g., Work, Personal, Project A)

---

## 📸 Screenshots

<div align="center">
  <img src="docs/images/screenshot-menu.png" width="600" alt="Menu Bar View">
  <p><i>Clean menu bar interface showing recent clipboard items</i></p>
</div>

---

## 📥 Installation

### Method 1: Direct Download (Recommended)

1. Download the latest [ClipBridge.dmg](https://github.com/yourusername/clipbridge/releases/latest)
2. Open the DMG file
3. Drag **ClipBridge** to **Applications**
4. Launch from Applications and grant clipboard permissions

### Method 2: Homebrew

```bash
brew install --cask clipbridge
```

### Method 3: Build from Source

```bash
# Clone the repository
git clone https://github.com/yourusername/clipbridge.git
cd clipbridge

# Build
swift build -c release

# Run
open .build/release/ClipBridge.app
```

---

## 🚀 Usage

### Basic Usage

1. **Copy anything** - ClipBridge automatically captures text, images, links, etc.
2. **Click menu bar icon** - View your clipboard history
3. **Search** - Type in the search box to filter items
4. **Click any item** - Instantly copy it back to your clipboard
5. **Refresh** - Click the refresh button to reload the list

### Keyboard Shortcuts

ClipBridge includes powerful global shortcuts for quick access:

| Shortcut | Action |
|----------|--------|
| `⌘⇧V` | Show/Hide main window |
| `⌘⇧C` | Quick paste most recent item |
| `⌘⇧1` through `⌘⇧9` | Quick paste items 1-9 |
| `⌘⇧K` | Clear all clipboard history (with confirmation) |
| `⌘⇧P` | Toggle privacy mode |

*Note: Shortcuts can be customized in Preferences*

### Managing History

- **View History**: Click the ClipBridge icon in your menu bar
- **Search**: Type in the search box to filter by content
- **Copy Item**: Click any item to copy it to your clipboard
- **Pin Items**: Right-click and select "Pin" to keep important items
- **Delete Items**: Right-click and select "Delete" to remove items
- **Open Main Window**: Use `⌘⇧V` or select from menu

### Clearing Clipboard History

ClipBridge provides multiple ways to clear your clipboard history:

**From Main Window:**
- Click the "Clear All" button in the filter bar
- You'll see a two-step confirmation dialog:
  1. First confirmation: "Clear All History?" - Click Continue
  2. Second confirmation: Type "DELETE" to confirm
- This prevents accidental deletion of your history

**From Keyboard Shortcut:**
- Press `⌘⇧K` to trigger the bulk clear flow
- The main window will open with the confirmation dialogs

**From Settings:**
- Go to **Preferences > Privacy > Data Management**
- Click "Clear All History" button
- Same two-step confirmation flow applies

**Important Notes:**
- Pinned items are **always preserved** during bulk clear
- You'll see how many items will be deleted and how many pinned items will be preserved
- The operation cannot be undone
- Large deletions run in the background without blocking the UI

### Preferences

Access preferences by clicking "Preferences..." in the menu bar:

- **General**: Adjust storage limits, monitoring frequency
- **Language**: Choose your preferred language
  - 简体中文
  - English
  - 繁體中文
  - 日本語
- **Privacy**: Manage excluded apps, sensitive keywords, privacy mode
- **Shortcuts**: View and customize keyboard shortcuts
- **About**: Version info and links

### Changing Language

1. Open Preferences from the menu bar
2. Select your preferred language from the Language section
3. Click "Restart Now" to apply the language change
4. The app will restart and display in your chosen language

**Note**: The language can also be set to automatically follow your system language on first launch.

---

## ⚙️ Configuration

### Settings Location

All settings are stored in:
```
~/Library/Preferences/com.clipbridge.app.plist
```

### Database Location

Your clipboard history is stored in:
```
~/Documents/ClipBridge.sqlite
```

**For Developers:**
ClipBridge uses database environment isolation:
- **Test/Debug builds:** Use `~/Documents/ClipBridge_test.sqlite`
- **Release builds:** Use `~/Documents/ClipBridge.sqlite`

This ensures testing never affects production data. See [Database Environment Isolation](openspec/changes/add-bulk-clear-history/DATABASE_ENVIRONMENT_ISOLATION.md) for details.

### Privacy Settings

ClipBridge includes several privacy features:

1. **Excluded Apps** - Automatically excludes password managers (1Password, LastPass, etc.)
2. **Sensitive Content Filtering** - Blocks content with keywords like "password", "token", "api_key"
3. **Privacy Mode** - Pause all clipboard monitoring with `⌘⇧P`

Configure these in **Preferences > Privacy**.

### Disable Monitoring

To temporarily stop clipboard monitoring:
1. Click the menu bar icon
2. Click "Quit"

To uninstall:
1. Quit ClipBridge
2. Delete from Applications
3. Optionally remove: `~/Documents/ClipBridge.sqlite`

---

## 🔒 Privacy & Security

ClipBridge is designed with your privacy in mind:

- ✅ **Local Storage** - All data stays on your Mac
- ✅ **No Network Access** - Zero network permissions required
- ✅ **No Tracking** - No analytics or telemetry
- ✅ **No Cloud Sync** - Your data never leaves your device
- ✅ **Open Source** - Fully transparent code

### Clipboard Permissions

ClipBridge requires clipboard access to function. You'll be prompted to grant this permission on first launch. The permission is used only to:
- Monitor clipboard changes
- Save clipboard content locally
- Restore clipboard content when you click items

---

## 🛠️ Development

### Requirements

- macOS 11.0 (Big Sur) or later
- Xcode 13.0 or later
- Swift 5.5 or later

### Building

```bash
# Clone the repository
git clone https://github.com/yourusername/clipbridge.git
cd clipbridge

# Generate icons (requires Pillow)
pip3 install Pillow
python3 generate_icon.py

# Build
swift build -c release

# Run
open .build/release/ClipBridge.app
```

### Running Tests

ClipBridge uses a comprehensive test suite following Test-Driven Development (TDD) principles.

```bash
# Run all tests
swift test

# Run tests with build
./build_app.sh --test

# Run tests only (skip build)
./build_app.sh --test-only
```

**Test Coverage:**
- 88 unit and integration tests
- Coverage for all core modules
- Tests include:
  - Database operations (CRUD, search, filtering)
  - Clipboard monitoring and change detection
  - Content type detection and processing
  - Privacy controls and filtering
  - Global shortcut management
  - Integration tests for key workflows

**Test Documentation:**
- [TDD Workflow](openspec/changes/add-tdd-tests/docs/TDD_WORKFLOW.md)
- [Test Naming Conventions](openspec/changes/add-tdd-tests/docs/TEST_NAMING.md)
- [Testing Best Practices](openspec/changes/add-tdd-tests/docs/TESTING_BEST_PRACTICES.md)

### Creating a DMG

```bash
./build_dmg.sh
```

See [BUILD_GUIDE.md](BUILD_GUIDE.md) for detailed build instructions.

---

## 📝 Roadmap

### Completed ✅
- [x] Global hotkeys for quick access
- [x] Pin/favorite important items
- [x] Export history (JSON/CSV)
- [x] Privacy controls and excluded apps
- [x] Main window with advanced filters
- [x] Sensitive content detection
- [x] Bulk clear with two-step confirmation
- [x] Pinned items preservation during clear

### Future Plans 🚧
- [ ] Edit clipboard content
- [ ] Customizable themes
- [ ] iCloud sync (optional, encrypted)
- [ ] Markdown preview
- [ ] Code syntax highlighting
- [ ] Sync across devices
- [ ] Team/enterprise features

---

## 🐛 Troubleshooting

### App won't launch

**Problem:** Double-clicking ClipBridge does nothing.

**Solution:**
1. Right-click (Control-click) the app icon
2. Select "Open"
3. Click "Open" in the security dialog
4. This only needs to be done once

### Permission denied

**Problem:** "ClipBridge would like to access this computer's clipboard"

**Solution:** Click "OK" to grant permission. This is required for ClipBridge to function.

### History not saving

**Problem:** Copied items not appearing in history

**Solution:**
1. Check that clipboard permissions are granted
2. Verify the database file exists: `~/Documents/ClipBridge.sqlite`
3. Check Console.app for error messages

### Uninstall

```bash
# Quit ClipBridge first
killall ClipBridge

# Remove app
rm -rf /Applications/ClipBridge.app

# Remove database (optional)
rm ~/Documents/ClipBridge.sqlite

# Remove preferences (optional)
rm ~/Library/Preferences/com.clipbridge.app.plist
```

---

## 📄 License

ClipBridge is released under the [MIT License](LICENSE).

```
Copyright © 2026 ClipBridge

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction...
```

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Adding Translations

We welcome translations for new languages! See [LOCALIZATION.md](docs/LOCALIZATION.md) for detailed instructions on:

- Adding a new language
- String key naming conventions
- Translation best practices
- Testing your translations

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

**Translation Contributions:**
- Add a new language? Follow the [Localization Guide](docs/LOCALIZATION.md)
- Improve existing translations? Submit a PR with your updates
- Report translation issues? Open an issue with details

---

## 💬 Feedback & Support

- 🐛 **Bug Reports**: [GitHub Issues](https://github.com/yourusername/clipbridge/issues)
- 💡 **Feature Requests**: [GitHub Discussions](https://github.com/yourusername/clipbridge/discussions)
- 📧 **Email**: your@email.com
- 💬 **Twitter**: [@yourusername](https://twitter.com/yourusername)

---

## 🙏 Acknowledgments

- Built with [Swift](https://swift.org) and [SwiftUI](https://developer.apple.com/xcode/swiftui/)
- Icons designed with SF Symbols
- Database powered by [SQLite](https://www.sqlite.org/)

---

<div align="center">

  **Made with ❤️ for the macOS community**

  [⬆ Back to Top](#-clipbridge)

</div>
