#!/bin/bash

echo "================================================"
echo "    ClipBridge 手动测试启动程序"
echo "================================================"
echo ""

# 清理旧数据
echo "1. 清理旧数据库..."
rm -f ~/Documents/ClipBridge.sqlite
rm -f /tmp/clipbridge_debug.log
echo "   ✓ 已清理"
echo ""

# 启动应用
echo "2. 启动 ClipBridge 应用..."
.build/arm64-apple-macosx/debug/ClipBridge > /tmp/clipbridge_stdout.log 2>&1 &
APP_PID=$!
echo "   ✓ 应用已启动"
echo "   PID: $APP_PID"
echo ""

# 等待初始化
echo "3. 等待应用初始化..."
sleep 3
echo "   ✓ 初始化完成"
echo ""

# 显示菜单栏图标状态
echo "4. 检查菜单栏状态..."
if ps -p $APP_PID > /dev/null; then
    echo "   ✓ 应用正在运行"
    echo ""
    echo "   👆 请查看菜单栏右上角，应该有一个剪贴板图标 📋"
    echo ""
else
    echo "   ✗ 应用未运行"
    exit 1
fi

# 显示测试说明
echo "================================================"
echo "               测试说明"
echo "================================================"
echo ""
echo "请按照以下步骤测试剪贴板监控功能："
echo ""
echo "【步骤 1】复制普通文本"
echo "  - 打开 TextEdit 或任意文本编辑器"
echo "  - 输入或选择一些文本"
echo "  - 按 Cmd+C 复制"
echo "  - 等待 2 秒"
echo ""
echo "【步骤 2】复制 URL"
echo "  - 在浏览器地址栏复制一个 URL (Cmd+C)"
echo "  - 等待 2 秒"
echo ""
echo "【步骤 3】复制其他内容"
echo "  - 复制邮箱地址: test@example.com"
echo "  - 复制颜色代码: #FF5733"
echo "  - 每次复制后等待 2 秒"
echo ""
echo "【步骤 4】检查结果"
echo "  - 在新终端窗口运行:"
echo "    sqlite3 ~/Documents/ClipBridge.sqlite \\"
echo "      \"SELECT content_type, preview, source_app, \\"
echo "       datetime(created_at, 'unixepoch', 'localtime') as time \\"
echo "       FROM clipboard_items ORDER BY created_at DESC;\""
echo ""
echo "================================================"
echo ""
echo "应用正在运行中... (PID: $APP_PID)"
echo ""
echo "提示："
echo "  - 点击菜单栏的剪贴板图标可以查看快速访问菜单"
echo "  - 测试完成后按 Ctrl+C 停止应用"
echo ""
echo "查看实时日志："
echo "  tail -f /tmp/clipbridge_stdout.log"
echo ""

# 创建快速检查命令
cat > /tmp/check_clipbridge.sh << 'EOF'
#!/bin/bash
echo "=== ClipBridge 数据库检查 ==="
echo ""
if [ -f ~/Documents/ClipBridge.sqlite ]; then
    COUNT=$(sqlite3 ~/Documents/ClipBridge.sqlite "SELECT COUNT(*) FROM clipboard_items;")
    echo "记录总数: $COUNT"
    echo ""
    if [ "$COUNT" -gt 0 ]; then
        echo "最近的剪贴板记录:"
        echo "----------------------------------------"
        sqlite3 ~/Documents/ClipBridge.sqlite \
            "SELECT
                '[' || content_type || '] ' as type,
                substr(preview, 1, 40) as content,
                source_app,
                datetime(created_at, 'unixepoch', 'localtime') as time
             FROM clipboard_items
             ORDER BY created_at DESC
             LIMIT 10;" \
            | while IFS='|' read -r type content app time; do
                echo "$type $content"
                echo "   来源: $app | 时间: $time"
                echo ""
            done
    fi
else
    echo "❌ 数据库文件不存在"
    echo "   请确保应用正在运行"
fi
EOF
chmod +x /tmp/check_clipbridge.sh

echo "快速检查命令已创建: /tmp/check_clipbridge.sh"
echo "运行检查: /tmp/check_clipbridge.sh"
echo ""

# 保持应用运行
trap "echo ''; echo '停止应用...'; kill $APP_PID 2>/dev/null; echo '✓ 应用已停止'; exit 0" INT TERM

wait $APP_PID
