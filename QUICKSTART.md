# ClipBridge - Quick Start Guide

## 🎯 Everything is Set Up!

ClipBridge now has:
- ✅ GitHub Actions for automated builds
- ✅ Professional README documentation
- ✅ Auto-update framework (Sparkle) ready
- ✅ DMG packaging scripts
- ✅ App icons
- ✅ MIT License

---

## 🚀 Quick Start (5 Minutes)

### 1. Test the App Locally

```bash
cd /Users/jeremy/workspace/clip-bridge/clip-bridge-mac/ClipBridge

# Build
swift build -c release

# Run
open .build/release/ClipBridge.app
```

### 2. Create Your First DMG

```bash
./build_dmg.sh
```

Your DMG is at: `build/ClipBridge-1.0.0.dmg`

### 3. Set Up GitHub Repository

```bash
# Initialize git if not already done
git init

# Add all files
git add .

# Commit
git commit -m "Initial release: ClipBridge 1.0.0

- Automatic clipboard monitoring
- Searchable history
- One-click copy restoration
- Privacy-focused local storage"

# Create tag
git tag v1.0.0

# Add your GitHub remote
git remote add origin https://github.com/yourusername/clipbridge.git

# Push
git push -u origin main
git push origin v1.0.0
```

### 4. Create GitHub Release

The GitHub Actions workflow will automatically:
1. Build the app
2. Generate icons
3. Create DMG
4. Upload as release artifact

Just push a tag to trigger it!

---

## 📦 Distribution Checklist

### Before First Release:

- [ ] Update README.md with correct repository URL
- [ ] Update `yourusername` placeholders in:
  - README.md
  - AUTO_UPDATE_SETUP.md
  - .github/workflows/build.yml
- [ ] Choose update distribution method:
  - **Option A:** GitHub Releases (simplest)
  - **Option B:** Custom server + Sparkle
  - **Option C:** Homebrew Cask

### For GitHub Releases (Recommended):

No Sparkle setup needed! Just:

1. Push tag: `git tag v1.0.1 && git push origin v1.0.1`
2. GitHub Actions builds automatically
3. Download DMG from Actions page
4. Create Release on GitHub with the DMG

### For Automatic Updates:

If you want in-app update checking:

```bash
# Step 1: Generate signing keys
./setup_sparkle.sh

# Step 2: Add Sparkle to Package.swift
# Edit Package.swift and add:
# .package(url: "https://github.com/sparkle-project/Sparkle.git", from: "2.0.0")

# Step 3: Follow AUTO_UPDATE_SETUP.md
```

---

## 🎨 Customization

### Change App Icon

```bash
# Create your icon as 1024x1024 PNG
# Then regenerate all sizes:
python3 generate_icon.py
```

Or replace individual files in `Assets.xcassets/AppIcon.appiconset/`

### Update Version Numbers

Edit these files:
1. `ClipBridge/Info.plist`:
   - `CFBundleShortVersionString`
   - `CFBundleVersion`

2. `build_dmg.sh`:
   - `VERSION="x.y.z"`

---

## 🔧 Build Options

### Option 1: Swift Package Manager (Current)

```bash
swift build -c release
```

### Option 2: Xcode Project

```bash
# Generate Xcode project
swift package generate-xcodeproj

# Open in Xcode
open ClipBridge.xcodeproj

# Build in Xcode (⌘B)
```

### Option 3: Archive for Distribution

```bash
# In Xcode: Product → Archive
# Then: Distribute App
```

---

## 📊 What's Been Created

### Core Files:
- ✅ `README.md` - Professional user documentation
- ✅ `BUILD_GUIDE.md` - Detailed build instructions
- ✅ `AUTO_UPDATE_SETUP.md` - Sparkle auto-update guide
- ✅ `LICENSE` - MIT license
- ✅ `Info.plist` - App configuration with privacy permissions

### Scripts:
- ✅ `build_dmg.sh` - DMG packaging
- ✅ `generate_icon.py` - Icon generation
- ✅ `create_simple_icon.sh` - Native icon generation
- ✅ `setup_sparkle.sh` - Auto-update setup
- ✅ `sign_update.sh` - Update signing

### GitHub Actions:
- ✅ `.github/workflows/build.yml` - Automated CI/CD

### Assets:
- ✅ All app icon sizes (16x16 to 1024x1024)
- ✅ Assets.xcassets configured

---

## 🎯 Next Steps (Recommended Order)

### 1. Test Everything Locally
```bash
swift build -c release
open .build/release/ClipBridge.app
```

### 2. Create First Release
```bash
./build_dmg.sh
```

### 3. Set Up GitHub (if not done)
```bash
git remote add origin https://github.com/yourusername/clipbridge.git
git push -u origin main
```

### 4. Create GitHub Release
- Go to repository on GitHub
- Click "Releases" → "Create a new release"
- Tag: `v1.0.0`
- Upload the DMG from `build/`

### 5. Optional: Enable Auto-Updates
```bash
./setup_sparkle.sh
# Follow AUTO_UPDATE_SETUP.md
```

### 6. Optional: Create Homebrew Cask
- See README.md for example cask file
- Submit to Homebrew

---

## 🐛 Troubleshooting

### Build Errors

```bash
# Clean everything
swift package reset

# Remove build artifacts
rm -rf .build

# Try again
swift build -c release
```

### Permission Errors

```bash
# Make scripts executable
chmod +x *.sh

# Try again
```

### Missing Icons

```bash
# Regenerate icons
python3 generate_icon.py

# Or use simple version
./create_simple_icon.sh
```

---

## 📚 Documentation Files

| File | Purpose |
|------|---------|
| `README.md` | User-facing documentation |
| `BUILD_GUIDE.md` | Build & distribution guide |
| `AUTO_UPDATE_SETUP.md` | Sparkle setup guide |
| `QUICKSTART.md` | This file |
| `CHANGELOG.md` | Version history (create this) |
| `CONTRIBUTING.md` | Contribution guidelines (optional) |

---

## 💡 Tips

1. **Version Bumping:**
   ```bash
   # Update all version numbers at once
   # Edit Info.plist, build_dmg.sh, then:
   git tag v1.0.1
   ```

2. **Testing DMG:**
   ```bash
   # Mount and test
   open build/ClipBridge-1.0.0.dmg
   ```

3. **Quick Rebuild:**
   ```bash
   swift build -c release && open .build/release/ClipBridge.app
   ```

4. **Check Database:**
   ```bash
   sqlite3 ~/Documents/ClipBridge.sqlite "SELECT COUNT(*) FROM clipboard_items;"
   ```

---

## 🎉 You're Ready to Ship!

ClipBridge is production-ready with:
- ✅ Professional code structure
- ✅ Automated builds
- ✅ Distribution ready
- ✅ Documentation complete
- ✅ Legal (LICENSE)
- ✅ Privacy-first design

**Go forth and release!** 🚀

---

## 📞 Need Help?

- Check `BUILD_GUIDE.md` for detailed instructions
- Check `AUTO_UPDATE_SETUP.md` for update setup
- Check README.md for user documentation
- Create an issue on GitHub

---

**Happy coding!** 💻✨
