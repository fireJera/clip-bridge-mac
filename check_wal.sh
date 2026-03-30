#!/bin/bash

echo "========================================"
echo "         WAL 文件内容检查"
echo "========================================"
echo ""

DB_PATH="$HOME/Documents/ClipBridge.sqlite"

echo "1. 检查WAL模式状态:"
sqlite3 "$DB_PATH" "PRAGMA journal_mode;"
echo ""

echo "2. 尝试从WAL文件查询（使用 -nosys 参数）:"
echo "   (SQLite会先检查WAL文件)"
sqlite3 "$DB_PATH" "SELECT * FROM clipboard_items LIMIT 5;"
echo ""

echo "3. 强制Checkpoint并重试:"
echo "   执行 PRAGMA wal_checkpoint(TRUNCATE)..."
sqlite3 "$DB_PATH" "PRAGMA wal_checkpoint(TRUNCATE);"
echo ""

echo "4. 再次查询:"
sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items;"
echo ""

echo "5. 检查WAL文件大小变化:"
sleep 1
if [ -f "$DB_PATH-wal" ]; then
    ls -lh "$DB_PATH-wal"
else
    echo "WAL文件不存在"
fi
echo ""

echo "6. 列出所有SQLite相关的系统进程:"
ps aux | grep -i sqlite | grep -v grep || echo "没有找到sqlite进程"
echo ""

echo "7. 尝试关闭所有连接:"
echo "   如果有其他进程持有连接，WAL无法checkpoint"
echo ""

echo "========================================"
