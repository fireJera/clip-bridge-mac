#!/bin/bash
# Verify shortcuts are working

pkill -x ClipBridge 2>/dev/null
sleep 1

echo "Starting ClipBridge..."
.build/arm64-apple-macosx/debug/ClipBridge.app/Contents/MacOS/ClipBridge &
PID=$!
sleep 3

echo ""
echo "=== Accessibility Status ==="
log stream --predicate "process == 'ClipBridge' AND message CONTAINS 'Trusted'" --level debug --style compact --last 30s 2>/dev/null | head -5 || echo "Could not check logs"

echo ""
echo "App is running (PID: $PID)"
echo "Please press Cmd+Shift+V to test the shortcut"
echo ""
echo "Press Ctrl+C to stop"

wait $PID
