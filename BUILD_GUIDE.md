# ClipBridge Build & Distribution Guide

This guide explains how to build, package, and distribute ClipBridge.

## 📋 Prerequisites

- macOS 11.0 or later
- Xcode 13.0 or later (or Swift toolchain)
- Optional: ImageMagick for icon generation (`brew install imagemagick`)
- Optional: Apple Developer account for code signing

---

## 🎨 Step 1: Generate App Icon

Choose one of the following methods:

### Option A: Using Python Script (Recommended)

```bash
# Install Pillow
pip3 install Pillow

# Generate icons
python3 generate_icon.py
```

### Option B: Using macOS Native Tools

```bash
# Requires ImageMagick or uses sips as fallback
./create_simple_icon.sh
```

### Option C: Custom Icon

1. Create a 1024x1024 PNG icon
2. Resize to all required sizes:
```bash
sips -z 16 16 your_icon.png --out ClipBridge/Assets.xcassets/AppIcon.appiconset/icon_16x16.png
sips -z 32 32 your_icon.png --out ClipBridge/Assets.xcassets/AppIcon.appiconset/icon_32x32.png
sips -z 128 128 your_icon.png --out ClipBridge/Assets.xcassets/AppIcon.appiconset/icon_128x128.png
sips -z 256 256 your_icon.png --out ClipBridge/Assets.xcassets/AppIcon.appiconset/icon_256x256.png
sips -z 512 512 your_icon.png --out ClipBridge/Assets.xcassets/AppIcon.appiconset/icon_512x512.png
sips -z 1024 1024 your_icon.png --out ClipBridge/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png
```

---

## 🔨 Step 2: Build the Application

### Using Swift Package Manager (SPM)

```bash
# Debug build
swift build

# Release build
swift build -c release
```

The built app will be at:
- Debug: `.build/debug/ClipBridge.app`
- Release: `.build/release/ClipBridge.app`

### Using Xcode (Optional)

1. Open `Package.swift` in Xcode
2. Select scheme: ClipBridge
3. Product → Build (⌘B)

---

## 📦 Step 3: Create DMG Installer

### Basic DMG (Unsigned)

```bash
./build_dmg.sh
```

This creates: `build/ClipBridge-1.0.0.dmg`

### Signed & Notarized DMG (Requires Developer Account)

```bash
# Set environment variables
export CODE_SIGN_IDENTITY="Developer ID Application: Your Name"
export APPLE_ID="your@email.com"
export APP_SPECIFIC_PASSWORD="xxxx-xxxx-xxxx-xxxx"  # From appleid.apple.com
export TEAM_ID="YOUR_TEAM_ID"

# Run build script
./build_dmg.sh
```

The script will:
1. Build the app
2. Create DMG with Applications symlink
3. Code sign (if credentials provided)
4. Submit for notarization (if credentials provided)
5. Staple notarization ticket (if notarized)

---

## ✅ Step 4: Test the DMG

```bash
# Mount and test
open build/ClipBridge-1.0.0.dmg

# The DMG window should open showing:
# - ClipBridge.app
# - Applications (symlink)
# - README.txt

# Drag ClipBridge to Applications to test installation
```

---

## 📤 Step 5: Distribution

### Option A: Direct Distribution (GitHub, Website, etc.)

1. Upload the DMG file
2. Include installation instructions
3. Users will:
   - Download DMG
   - Open it (may need to right-click → Open if unsigned)
   - Drag ClipBridge to Applications
   - Launch and grant permissions

### Option B: Homebrew Cask

Create a tap or submit to Homebrew:

```ruby
# clipbridge.rb
cask "clipbridge" do
  version "1.0.0"
  sha256 "DMG_SHA256_HASH"

  url "https://github.com/yourusername/clipbridge/releases/download/v#{version}/ClipBridge-#{version}.dmg"
  name "ClipBridge"
  desc "Clipboard history manager for macOS"
  homepage "https://github.com/yourusername/clipbridge"

  app "ClipBridge.app"

  uninstall quit: "com.clipbridge.app"

  zap trash: [
    "~/Documents/ClipBridge.sqlite",
    "~/Library/Caches/com.clipbridge.app",
  ]
end
```

Users install with:
```bash
brew install --cask clipbridge
```

### Option C: App Store (Requires Approval)

⚠️ **Warning:** Clipboard monitoring apps may face App Store approval challenges due to privacy concerns.

Requirements:
- Apple Developer Program membership ($99/year)
- Compliance with App Store Review Guidelines
- Detailed privacy policy
- Clear explanation of necessity

---

## 🔐 Code Signing & Notarization (Required for macOS 10.15+)

### Why Sign & Notarize?

- **Unsigned apps:** Users see security warnings, must right-click to open
- **Signed apps:** Smoother installation, better user experience
- **Notarized apps:** No warnings on macOS 10.15+

### Step-by-Step

1. **Get a Developer Certificate**
   - Log in to [developer.apple.com](https://developer.apple.com)
   - Certificates → Create a Certificate → Developer ID Application

2. **Create App-Specific Password**
   - Go to [appleid.apple.com](https://appleid.apple.com)
   - Security → App-Specific Passwords → Generate

3. **Sign & Notarize**
   ```bash
   # Set credentials
   export CODE_SIGN_IDENTITY="Developer ID Application: Your Name"
   export APPLE_ID="your@email.com"
   export APP_SPECIFIC_PASSWORD="xxxx-xxxx-xxxx-xxxx"
   export TEAM_ID="XXXXXXXXXX"

   # Build signed DMG
   ./build_dmg.sh
   ```

4. **Verify Notarization**
   ```bash
   xcrun stapler validate -v build/ClipBridge-1.0.0.dmg
   ```

---

## 📝 Version Bump Checklist

When preparing a new release:

1. Update version in `Info.plist`:
   - `CFBundleShortVersionString`
   - `CFBundleVersion`

2. Update version in `build_dmg.sh`:
   - `VERSION="x.y.z"`

3. Update `README.md` and `CHANGELOG.md`

4. Rebuild and test:
   ```bash
   swift build -c release
   ./build_dmg.sh
   ```

5. Commit and tag:
   ```bash
   git add .
   git commit -m "Release v1.0.0"
   git tag v1.0.0
   git push && git push --tags
   ```

---

## 🐛 Troubleshooting

### Build Fails

```bash
# Clean build artifacts
swift package reset

# Try again
swift build -c release
```

### DMG Won't Open

```bash
# Check quarantine attribute
xattr -l build/ClipBridge-1.0.0.dmg

# Remove quarantine (for testing)
xattr -d com.apple.quarantine build/ClipBridge-1.0.0.dmg
```

### Code Signing Errors

```bash
# Verify certificate
security find-identity -v -p codesigning

# Check signing
codesign -dv --verbose=4 ClipBridge.app

# Verify deep signature
codesign --verify --deep --strict ClipBridge.app
```

### Notarization Fails

- Check Apple ID and app-specific password
- Verify team ID is correct
- Check notarization log:
  ```bash
  xcrun notarytool log <submission-id> \
    --apple-id "$APPLE_ID" \
    --password "$APP_SPECIFIC_PASSWORD" \
    --team-id "$TEAM_ID"
  ```

---

## 📚 Additional Resources

- [Apple Code Signing Guide](https://developer.apple.com/support/code-signing/)
- [Notarizing macOS Apps](https://developer.apple.com/documentation/security/notarizing_macos_software_before_distribution)
- [DMG Best Practices](https://github.com/sindresorhus/create-dmg)
- [Homebrew Cask Cookbook](https://github.com/Homebrew/homebrew-cask/blob/master/CONTRIBUTING.md)

---

## 📄 License & Copyright

Include these in your distribution:

- **LICENSE** file (MIT, GPL, etc.)
- **README.md** with installation instructions
- **Privacy Policy** (if collecting any data)
- **Attribution** for third-party libraries

For ClipBridge:
- Data is stored locally
- No network access
- No analytics or tracking
- Open source

---

**Happy building! 🚀**
