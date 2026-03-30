#!/bin/bash

echo "========================================"
echo "     直接 SQLite 写入测试"
echo "========================================"
echo ""

DB_PATH="$HOME/Documents/ClipBridge.sqlite"

echo "1. 删除旧数据库..."
rm -f "$DB_PATH"
echo "   ✓ 已删除"
echo ""

echo "2. 手动创建数据库和表..."
sqlite3 "$DB_PATH" << 'EOF'
CREATE TABLE clipboard_items (
    id TEXT PRIMARY KEY,
    content_type TEXT NOT NULL,
    content BLOB NOT NULL,
    preview TEXT,
    source_app TEXT,
    created_at REAL NOT NULL,
    is_pinned INTEGER NOT NULL DEFAULT 0,
    hash TEXT NOT NULL
);
INSERT INTO clipboard_items (id, content_type, content, preview, source_app, created_at, is_pinned, hash)
VALUES ('test-123', 'text', 'hello world', 'hello world', 'TestApp', 1711923456.789, 0, 'abc123');
EOF

echo "   ✓ 数据库和表已创建"
echo ""

echo "3. 立即查询:"
COUNT=$(sqlite3 "$DB_PATH" "SELECT COUNT(*) FROM clipboard_items;")
echo "   记录数: $COUNT"
echo ""

echo "4. 查询内容:"
sqlite3 "$DB_PATH" "SELECT preview, source_app FROM clipboard_items;"
echo ""

echo "5. 再次检查文件:"
ls -lh "$DB_PATH"
echo ""

echo "========================================"
