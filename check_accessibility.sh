#!/bin/bash
# Check and fix accessibility permissions for ClipBridge

APP_NAME="ClipBridge"
APP_PATH="$(pwd)/.build/arm64-apple-macosx/debug/$APP_NAME"

echo "=== ClipBridge Accessibility Permission Check ==="
echo ""
echo "If global shortcuts are not working, ClipBridge needs Accessibility permissions."
echo ""
echo "To grant permissions:"
echo ""
echo "1. Open System Settings > Privacy & Security > Accessibility"
echo "2. Click the lock icon to unlock (enter your password)"
echo "3. Find ClipBridge in the list and enable it"
echo "4. Or click '+' to add it manually from: $APP_PATH"
echo "5. After granting permission, restart ClipBridge"
echo ""
echo "Checking if ClipBridge is running..."
if pgrep -x "$APP_NAME" > /dev/null; then
    echo "✓ ClipBridge is running (PID: $(pgrep -x "$APP_NAME"))"
    echo ""
    echo "To restart ClipBridge after granting permission:"
    echo "  pkill -x $APP_NAME && swift run $APP_NAME"
else
    echo "✗ ClipBridge is not running"
    echo ""
    echo "To start ClipBridge:"
    echo "  swift run $APP_NAME"
fi
