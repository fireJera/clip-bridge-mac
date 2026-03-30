#!/bin/bash

echo "================================================"
echo "         ClipBridge 数据库检查工具"
echo "================================================"
echo ""

DB_PATH="$HOME/Documents/ClipBridge.sqlite"

if [ ! -f "$DB_PATH" ]; then
    echo "❌ 数据库不存在: $DB_PATH"
    echo ""
    echo "可能的原因："
    echo "  1. ClipBridge 应用未运行"
    echo "  2. 应用刚刚启动，还没有数据"
    echo ""
    echo "建议："
    echo "  - 确认应用正在运行: ps aux | grep ClipBridge"
    echo "  - 复制一些内容并等待 2-3 秒"
    echo "  - 重新运行此检查"
    exit 1
fi

echo "✓ 找到数据库: $DB_PATH"
echo ""

# 获取记录数
COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items;" 2>/dev/null || echo "0")

echo "记录总数: $COUNT"
echo ""

if [ "$COUNT" -eq 0 ]; then
    echo "⚠️  数据库为空"
    echo ""
    echo "请尝试以下操作："
    echo "  1. 在任意应用中复制一些文本 (Cmd+C)"
    echo "  2. 等待 2-3 秒"
    echo "  3. 再次运行此检查"
    echo ""
    echo "测试内容建议："
    echo "  - 普通文本: Hello World"
    echo "  - URL: https://github.com"
    echo "  - 邮箱: user@example.com"
    echo "  - 颜色代码: #FF5733"
    exit 0
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "           最近的剪贴板记录"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

sqlite3 "$DB_PATH" \
    "SELECT
        content_type,
        preview,
        source_app,
        datetime(created_at, 'unixepoch', 'localtime') as created_time
     FROM clipboard_items
     ORDER BY created_at DESC
     LIMIT 20;" \
    | while IFS='|' read -r type preview app time; do
        # 类型图标
        case "$type" in
            text) ICON="📝" ;;
            url) ICON="🔗" ;;
            email) ICON="📧" ;;
            color) ICON="🎨" ;;
            image) ICON="🖼️" ;;
            phoneNumber) ICON="📱" ;;
            *) ICON="📄" ;;
        esac

        echo "$ICON [$type]"
        echo "   内容: ${preview:0:60}"
        echo "   来源: $app"
        echo "   时间: $time"
        echo ""
    done

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 统计信息
echo "统计信息:"
echo "  总记录数: $COUNT"

TEXT_COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items WHERE content_type='text';")
URL_COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items WHERE content_type='url';")
EMAIL_COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items WHERE content_type='email';")
IMAGE_COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items WHERE content_type='image';")

echo "  - 文本: $TEXT_COUNT"
echo "  - URL: $URL_COUNT"
echo "  - 邮箱: $EMAIL_COUNT"
echo "  - 图片: $IMAGE_COUNT"

PINNED_COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items WHERE is_pinned=1;")
echo "  - 固定记录: $PINNED_COUNT"
echo ""

# 检查是否有重复内容
DUPLICATE_HASHES=$(sqlite3 "$DB_PATH" \
    "SELECT hash, COUNT(*) as cnt FROM clipboard_items
     GROUP BY hash HAVING cnt > 1;" | wc -l | tr -d ' ')

if [ "$DUPLICATE_HASHES" -gt 0 ]; then
    echo "⚠️  检测到 $DUPLICATE_HASHES 组重复内容 (去重功能可能需要调整)"
fi

echo ""
echo "提示："
echo "  - 运行 ./manual_test.sh 启动应用"
echo "  - 运行 sqlite3 ~/Documents/ClipBridge.sqlite 进入数据库命令行"
