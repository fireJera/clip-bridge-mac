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
- 🔍 **Instant Search** - Find anything in your clipboard history
- ⚡️ **One-Click Restore** - Quick access to your copy history
- 🎨 **Beautiful Interface** - Native macOS design with menu bar integration
- 🔒 **Privacy First** - All data stored locally, no network access
- 💾 **Smart Storage** - Automatic deduplication and space management
- 🌐 **Content Types** - Supports text, links, images, and more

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

Coming soon! We're working on global hotkeys for quick access.

### Managing History

- **View History**: Click the ClipBridge icon in your menu bar
- **Search**: Type in the search box to filter by content
- **Copy Item**: Click any item to copy it to your clipboard
- **Refresh**: Click the refresh button to reload the list

---

## ⚙️ Configuration

### Database Location

Your clipboard history is stored in:
```
~/Documents/ClipBridge.sqlite
```

### Maximum Items

ClipBridge automatically keeps up to 500 items. Older items are removed when the limit is reached (except pinned items).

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

### Creating a DMG

```bash
./build_dmg.sh
```

See [BUILD_GUIDE.md](BUILD_GUIDE.md) for detailed build instructions.

---

## 📝 Roadmap

- [ ] Global hotkeys for quick access
- [ ] Pin/favorite important items
- [ ] Edit clipboard content
- [ ] Export/import history
- [ ] Customizable themes
- [ ] iCloud sync (optional)
- [ ] Markdown preview
- [ ] Code syntax highlighting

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

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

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
