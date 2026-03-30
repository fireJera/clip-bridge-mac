#!/bin/bash

# ClipBridge DMG Build Script
# This script builds the app and creates a distributable DMG file

set -e  # Exit on error

# Configuration
APP_NAME="ClipBridge"
VERSION="1.0.0"
BUNDLE_ID="com.clipbridge.app"
BUILD_DIR="build"
DMG_DIR="$BUILD_DIR/dmg"
APP_FILE="$APP_NAME.app"
DMG_FILE="$BUILD_DIR/${APP_NAME}-${VERSION}.dmg"
VOLUME_NAME="${APP_NAME}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🚀 Starting ClipBridge DMG build process..."
echo ""

# Clean build directory
echo "🧹 Cleaning build directory..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
mkdir -p "$DMG_DIR"

# Build the app
echo "🔨 Building $APP_NAME..."
swift build -c release --product "$APP_FILE" || {
    echo -e "${RED}❌ Build failed!${NC}"
    echo "   Make sure you're in the ClipBridge directory."
    exit 1
}

# Move app to DMG directory
echo "📦 Preparing app bundle..."
if [ -f "$APP_FILE" ]; then
    mv "$APP_FILE" "$DMG_DIR/"
else
    echo -e "${RED}❌ App file not found after build!${NC}"
    exit 1
fi

# Create symbolic link to Applications folder
echo "🔗 Creating Applications symlink..."
ln -s /Applications "$DMG_DIR/Applications"

# Create DMG background folder (optional, for custom background)
mkdir -p "$DMG_DIR/.background"

# Create a simple README
cat > "$DMG_DIR/README.txt" << EOF
ClipBridge v${VERSION}
====================

A lightweight clipboard history manager for macOS.

Installation:
1. Drag ClipBridge to the Applications folder
2. Launch ClipBridge from Applications
3. Grant clipboard permissions when prompted

Features:
- Automatic clipboard monitoring
- Searchable history
- One-click copy restoration
- Local storage (no network access)

Uninstallation:
1. Quit ClipBridge (click the menu bar icon, then Quit)
2. Delete ClipBridge from Applications
3. Optionally remove: ~/Documents/ClipBridge.sqlite

For more information, visit: https://github.com/yourusername/clipbridge

Copyright © 2026 ClipBridge. All rights reserved.
EOF

# Create temporary DMG
echo "💿 Creating DMG image..."
TEMP_DMG="$BUILD_DIR/temp.dmg"

# Calculate size (add 50% for filesystem overhead)
APP_SIZE=$(du -sm "$DMG_DIR" | awk '{print $1}')
DMG_SIZE=$((APP_SIZE + APP_SIZE / 2 + 20))

hdiutil create -volname "$VOLUME_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov \
    -format UDRW \
    -size "${DMG_SIZE}m" \
    "$TEMP_DMG"

# Mount the DMG
echo "🔓 Mounting DMG for customization..."
MOUNT_DIR="/Volumes/$VOLUME_NAME"
hdiutil attach "$TEMP_DMG" -readwrite -mountpoint "/Volumes/$VOLUME_NAME"

# Wait for mount
sleep 2

# Customization (optional - set window size, positions, etc.)
# Using AppleScript to set window properties
osascript << EOF
tell application "Finder"
    set f to make new file at (POSIX file "/Volumes/$VOLUME_NAME" as alias) with properties {name:"DS_Store", hidden:true}
    open folder f
    set position of container window of f to {400, 100}
    set bounds of container window of f to {400, 100, 900, 550}
    set view of container window of f to icon view
    set toolbar visible of container window of f to false
    set statusbar visible of container window of f to false
    set the position of item "$APP_NAME" of container window of f to {125, 200}
    set the position of item "Applications" of container window of f to {375, 200}
    close f
    delete f
end tell
EOF

# Wait for AppleScript
sleep 2

# Unmount
echo "💾 Finalizing DMG..."
hdiutil detach "/Volumes/$VOLUME_NAME" -quiet

# Convert to compressed read-only DMG
echo "🗜️  Compressing DMG..."
hdiutil convert "$TEMP_DMG" \
    -format UDZO \
    -imagekey zlib-level=9 \
    -o "$DMG_FILE"

# Clean up
rm -f "$TEMP_DMG"

# Code signing (optional - requires developer certificate)
if [ -n "$CODE_SIGN_IDENTITY" ]; then
    echo "✍️  Code signing with identity: $CODE_SIGN_IDENTITY"
    codesign --deep --force --verify --verbose \
        --sign "$CODE_SIGN_IDENTITY" \
        "$DMG_DIR/$APP_NAME"
fi

# Notarization (optional - requires Apple Developer account)
if [ -n "$APPLE_ID" ] && [ -n "$APP_SPECIFIC_PASSWORD" ] && [ -n "$TEAM_ID" ]; then
    echo "🔐 Submitting for notarization..."
    xcrun notarytool submit "$DMG_FILE" \
        --apple-id "$APPLE_ID" \
        --password "$APP_SPECIFIC_PASSWORD" \
        --team-id "$TEAM_ID" \
        --wait

    echo "📌 Stapling notarization ticket..."
    xcrun stapler staple "$DMG_FILE"
fi

# Summary
echo ""
echo -e "${GREEN}✅ Build completed successfully!${NC}"
echo ""
echo "📦 Output:"
echo "   DMG: $DMG_FILE"
echo "   Size: $(du -h "$DMG_FILE" | awk '{print $1}')"
echo ""

# Display file info
ls -lh "$DMG_FILE"

echo ""
echo "🎉 DMG is ready for distribution!"
echo ""
echo "To test the DMG:"
echo "   open \"$DMG_FILE\""
echo ""

# Optional: Open DMG for inspection
read -p "Open DMG for inspection? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open "$DMG_FILE"
fi
