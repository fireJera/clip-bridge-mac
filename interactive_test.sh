#!/bin/bash

echo "=== ClipBridge 交互式测试 ==="
echo ""
echo "1. 清理旧数据库..."
rm -f ~/Documents/ClipBridge.sqlite /tmp/clipbridge_debug.log

echo ""
echo "2. 启动应用..."
./.build/arm64-apple-macosx/debug/ClipBridge > /tmp/clip_app.log 2>&1 &
APP_PID=$!
echo "   应用PID: $APP_PID"
echo "   日志文件: /tmp/clipbridge_debug.log"

echo ""
echo "3. 等待应用初始化..."
sleep 3

echo ""
echo "4. 检查应用状态..."
if ps -p $APP_PID > /dev/null; then
    echo "   ✓ 应用正在运行"
else
    echo "   ✗ 应用未运行"
    exit 1
fi

echo ""
echo "5. 查看启动日志..."
cat /tmp/clipbridge_debug.log

echo ""
echo "6. 现在请手动执行以下操作来测试:"
echo "   a) 在任意应用中复制一些文本（Cmd+C）"
echo "   b) 等待2秒"
echo "   c) 运行: sqlite3 ~/Documents/ClipBridge.sqlite \"SELECT COUNT(*) FROM clipboard_items;\""
echo "   d) 查看日志: tail -f /tmp/clipbridge_debug.log"
echo ""
echo "   按Ctrl+C停止应用..."
echo ""

# 保持应用运行
wait $APP_PID
