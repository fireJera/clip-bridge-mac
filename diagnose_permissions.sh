#!/bin/bash
# Diagnose accessibility permissions for ClipBridge

APP_PATH="$(pwd)/.build/arm64-apple-macosx/debug/ClipBridge.app"

echo "=== ClipBridge Accessibility Permission Diagnosis ==="
echo ""
echo "App Path: $APP_PATH"
echo ""
echo "Checking app bundle:"
if [ -d "$APP_PATH" ]; then
    echo "✓ App bundle exists"
    echo ""
    echo "Bundle Info:"
    codesign -dv "$APP_PATH" 2>&1 | grep -E "(Identifier|TeamIdentifier|Authority)"
else
    echo "✗ App bundle not found at: $APP_PATH"
fi
echo ""
echo "=================================="
echo "PLEASE CHECK THE FOLLOWING:"
echo "=================================="
echo ""
echo "1. Open System Settings > Privacy & Security > Accessibility"
echo ""
echo "2. Look for 'ClipBridge' in the list with this path:"
echo "   $APP_PATH"
echo ""
echo "3. If you see it, make sure it's ENABLED (toggle is ON)"
echo ""
echo "4. If you DON'T see it:"
echo "   - Click the lock icon and enter your password"
echo "   - Click the '+' button"
echo "   - Navigate to: $(pwd)/.build/arm64-apple-macosx/debug/"
echo "   - Select 'ClipBridge.app' and click 'Open'"
echo "   - Make sure the toggle next to ClipBridge is ON"
echo ""
echo "5. After setting permission, run: ./verify_shortcuts.sh"
echo ""
