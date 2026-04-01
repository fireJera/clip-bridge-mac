#!/bin/bash
# Test global shortcuts for ClipBridge

echo "=== ClipBridge Global Shortcut Test ==="
echo ""

# Kill any existing instances
pkill -x ClipBridge 2>/dev/null
sleep 1

echo "Starting ClipBridge..."
swift run ClipBridge > /tmp/clipbridge_test.log 2>&1 &
APP_PID=$!

echo "Waiting for app to start (PID: $APP_PID)..."
sleep 3

echo ""
echo "=== App Logs ==="
cat /tmp/clipbridge_test.log | grep -E "(Accessibility|Registered|Trusted)" || cat /tmp/clipbridge_test.log | head -25

echo ""
echo "=== Accessibility Permission Status ==="

# Check if accessibility is granted
if defaults read com.apple.universalaccessAuth 2>/dev/null | grep -q "com.clipbridge"; then
    echo "✓ ClipBridge has accessibility permission"
else
    echo "✗ ClipBridge does NOT have accessibility permission"
    echo ""
    echo "To grant permission:"
    echo "1. Open System Settings > Privacy & Security > Accessibility"
    echo "2. Click the lock to unlock"
    echo "3. Find ClipBridge and enable it"
    echo "4. Restart ClipBridge"
fi

echo ""
echo "Press Cmd+Shift+V to test the shortcut (check logs above)"
echo "Press Ctrl+C to stop the app"

# Wait for user to stop
wait $APP_PID
