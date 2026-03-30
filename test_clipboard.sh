#!/bin/bash

echo "=== ClipBridge 剪贴板测试 ==="
echo ""
echo "1. 清理旧数据库..."
rm -f ~/Documents/ClipBridge.sqlite

echo ""
echo "2. 启动应用..."
./.build/arm64-apple-macosx/debug/ClipBridge > /tmp/clip_debug.log 2>&1 &
APP_PID=$!
echo "   应用PID: $APP_PID"
sleep 2

echo ""
echo "3. 测试剪贴板功能..."

# 测试1: 文本
echo "   测试1: 普通文本"
pbcopy <<< "测试内容 - 这是一段中文文本"
sleep 1

# 测试2: URL
echo "   测试2: URL"
pbcopy <<< "https://github.com/username/repo"
sleep 1

# 测试3: 邮箱
echo "   测试3: Email"
pbcopy <<< "user@example.com"
sleep 1

# 测试4: 颜色代码
echo "   测试4: 颜色代码"
pbcopy <<< "#FF5733"
sleep 1

echo ""
echo "4. 等待写入数据库..."
sleep 2

echo ""
echo "5. 检查数据库..."
if [ -f ~/Documents/ClipBridge.sqlite ]; then
    RECORD_COUNT=$(sqlite3 ~/Documents/ClipBridge.sqlite "SELECT COUNT(*) FROM clipboard_items;")
    echo "   数据库记录数: $RECORD_COUNT"

    if [ "$RECORD_COUNT" -gt 0 ]; then
        echo ""
        echo "   剪贴板历史记录:"
        echo "   ---"
        sqlite3 ~/Documents/ClipBridge.sqlite \
            "SELECT content_type, substr(preview, 1, 30) as preview, source_app FROM clipboard_items ORDER BY created_at DESC;" \
            | while IFS='|' read -r type preview app; do
                echo "   [$type] $preview (来自: $app)"
            done
        echo "   ---"
    else
        echo "   ⚠️  没有检测到剪贴板记录"
        echo ""
        echo "   调试信息:"
        echo "   - 应用日志:"
        cat /tmp/clip_debug.log 2>/dev/null || echo "     (无日志)"
    fi
else
    echo "   ❌ 数据库文件未创建"
fi

echo ""
echo "6. 清理..."
kill $APP_PID 2>/dev/null
echo "   已停止应用"

echo ""
echo "=== 测试完成 ==="
