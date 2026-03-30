#!/bin/bash

echo "================================================"
echo "         详细数据库调试工具"
echo "================================================"
echo ""

DB_PATH="$HOME/Documents/ClipBridge.sqlite"
DB_DIR="$HOME/Documents"

echo "📁 数据库目录: $DB_DIR"
echo ""

echo "1. 所有 ClipBridge 数据库文件:"
ls -lah "$DB_DIR"/ClipBridge.sqlite* 2>/dev/null || echo "   没有找到任何文件"
echo ""

echo "2. 数据库文件详情:"
if [ -f "$DB_PATH" ]; then
    echo "   主数据库:"
    stat -f "大小: %z bytes" "$DB_PATH" 2>/dev/null || stat -c "大小: %s bytes" "$DB_PATH"
    stat -f "修改: %Sm" "$DB_PATH" 2>/dev/null || stat -c "修改: %y" "$DB_PATH"
else
    echo "   ❌ 主数据库不存在"
fi
echo ""

if [ -f "$DB_PATH-wal" ]; then
    echo "   WAL 文件:"
    stat -f "大小: %z bytes" "$DB_PATH-wal" 2>/dev/null || stat -c "大小: %s bytes" "$DB_PATH-wal"
    stat -f "修改: %Sm" "$DB_PATH-wal" 2>/dev/null || stat -c "修改: %y" "$DB_PATH-wal"
else
    echo "   ℹ️  WAL 文件不存在"
fi
echo ""

if [ -f "$DB_PATH-shm" ]; then
    echo "   SHM 文件:"
    stat -f "大小: %z bytes" "$DB_PATH-shm" 2>/dev/null || stat -c "大小: %s bytes" "$DB_PATH-shm"
else
    echo "   ℹ️  SHM 文件不存在"
fi
echo ""

echo "3. 数据库查询:"

echo "   A) 从主数据库查询:"
COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items;" 2>&1)
echo "   记录数: $COUNT"
echo ""

echo "   B) 使用 -wal 模式查询:"
COUNT_WAL=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items;" 2>&1)
echo "   记录数（WAL模式）: $COUNT_WAL"
echo ""

echo "4. PRAGMA 检查:"
sqlite3 "$DB_PATH" "PRAGMA journal_mode;" 2>&1
sqlite3 "$DB_PATH" "PRAGMA wal_checkpoint(TRUNCATE);" 2>&1
sqlite3 "$DB_PATH" "PRAGMA synchronous;" 2>&1
echo ""

echo "5. Checkpoint 后再次查询:"
sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items;" 2>&1
echo ""

echo "6. 所有记录（如果有的话）:"
sqlite3 "$DB_PATH" "SELECT id, preview, source_app FROM clipboard_items LIMIT 5;" 2>&1
echo ""

echo "================================================"
