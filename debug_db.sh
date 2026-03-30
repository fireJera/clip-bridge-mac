#!/bin/bash

echo "================================================"
echo "      数据库调试工具"
echo "================================================"
echo ""

DB_PATH="$HOME/Documents/ClipBridge.sqlite"

echo "1. 检查数据库文件:"
if [ -f "$DB_PATH" ]; then
    echo "   ✓ 文件存在: $DB_PATH"
    ls -lh "$DB_PATH"
else
    echo "   ✗ 文件不存在: $DB_PATH"
fi

echo ""
echo "2. 检查数据库中的表:"
sqlite3 "$DB_PATH" ".tables" 2>&1

echo ""
echo "3. 检查clipboard_items表结构:"
sqlite3 "$DB_PATH" ".schema clipboard_items" 2>&1

echo ""
echo "4. 查询所有记录:"
sqlite3 "$DB_PATH" "SELECT * FROM clipboard_items;" 2>&1

echo ""
echo "5. 统计记录数:"
sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items;" 2>&1

echo ""
echo "6. 检查数据库文件信息:"
stat -f "修改时间: %Sm" "$DB_PATH" 2>/dev/null || stat -c "修改时间: %y" "$DB_PATH"

echo ""
echo "================================================"
