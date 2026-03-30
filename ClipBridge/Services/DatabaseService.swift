//
//  DatabaseService.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
import SQLite3

class DatabaseService {
    static let shared = DatabaseService()
    private var db: OpaquePointer?
    private static var initCount = 0  // Track init calls

    private let databasePath: String = {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]
        return "\(documentsDirectory)/ClipBridge.sqlite"
    }()

    private init() {
        openDatabase()
        createTables()
        enableFTS5()
    }

    private func openDatabase() {
        if sqlite3_open(databasePath, &db) == SQLITE_OK {
            sqlite3_exec(db, "PRAGMA journal_mode=DELETE;", nil, nil, nil)
            sqlite3_exec(db, "PRAGMA synchronous=FULL;", nil, nil, nil)
            sqlite3_exec(db, "PRAGMA busy_timeout=5000;", nil, nil, nil)
            NSLog("[ClipBridge] ✓ Database opened")
        } else {
            let errmsg = String(cString: sqlite3_errmsg(db)!)
            NSLog("[ClipBridge] ✗ Failed to open database: \(errmsg)")
        }
    }

    private func createTables() {
        let createItemsTable = """
        CREATE TABLE IF NOT EXISTS clipboard_items (
            id TEXT PRIMARY KEY,
            content_type TEXT NOT NULL,
            content BLOB NOT NULL,
            preview TEXT,
            source_app TEXT,
            created_at REAL NOT NULL,
            is_pinned INTEGER NOT NULL DEFAULT 0,
            hash TEXT NOT NULL
        );
        """

        if sqlite3_exec(db, createItemsTable, nil, nil, nil) != SQLITE_OK {
            let errmsg = String(cString: sqlite3_errmsg(db)!)
            NSLog("[ClipBridge] ✗ Failed to create clipboard_items table: \(errmsg)")
        }

        // Create tags table
        let createTagsTable = """
        CREATE TABLE IF NOT EXISTS tags (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            color TEXT NOT NULL
        );
        """
        sqlite3_exec(db, createTagsTable, nil, nil, nil)

        // Create item_tags table
        let createItemTagsTable = """
        CREATE TABLE IF NOT EXISTS item_tags (
            id TEXT PRIMARY KEY,
            item_id TEXT NOT NULL,
            tag_id TEXT NOT NULL,
            FOREIGN KEY(item_id) REFERENCES clipboard_items(id) ON DELETE CASCADE,
            FOREIGN KEY(tag_id) REFERENCES tags(id) ON DELETE CASCADE
        );
        """
        sqlite3_exec(db, createItemTagsTable, nil, nil, nil)

        // Create indexes
        let createIndexes = [
            "CREATE INDEX IF NOT EXISTS idx_created_at ON clipboard_items(created_at DESC);",
            "CREATE INDEX IF NOT EXISTS idx_source_app ON clipboard_items(source_app);",
            "CREATE INDEX IF NOT EXISTS idx_content_type ON clipboard_items(content_type);",
            "CREATE INDEX IF NOT EXISTS idx_is_pinned ON clipboard_items(is_pinned);",
            "CREATE INDEX IF NOT EXISTS idx_hash ON clipboard_items(hash);"
        ]

        for indexSQL in createIndexes {
            sqlite3_exec(db, indexSQL, nil, nil, nil)
        }
    }

    private func enableFTS5() {
        let createFTSTable = """
        CREATE VIRTUAL TABLE IF NOT EXISTS clipboard_items_fts USING fts5(
            preview,
            source_app,
            content=clipboard_items,
            content_rowid=rowid
        );
        """

        if sqlite3_exec(db, createFTSTable, nil, nil, nil) != SQLITE_OK {
            // FTS5 not available, silently continue
            return
        }
    }

    // MARK: - CRUD Operations

    func insertItem(_ item: ClipboardItem) -> Bool {
        // Check for duplicate
        var checkStatement: OpaquePointer?
        let checkSQL = "SELECT id FROM clipboard_items WHERE hash = ? LIMIT 1;"

        if sqlite3_prepare_v2(db, checkSQL, -1, &checkStatement, nil) == SQLITE_OK {
            sqlite3_bind_text(checkStatement, 1, (item.hash as NSString).utf8String, -1, nil)

            if sqlite3_step(checkStatement) == SQLITE_ROW {
                // Duplicate found - update timestamp
                sqlite3_finalize(checkStatement)

                var updateStatement: OpaquePointer?
                let updateSQL = "UPDATE clipboard_items SET created_at = ?, source_app = ? WHERE hash = ?;"

                if sqlite3_prepare_v2(db, updateSQL, -1, &updateStatement, nil) == SQLITE_OK {
                    sqlite3_bind_double(updateStatement, 1, item.createdAt.timeIntervalSince1970)
                    sqlite3_bind_text(updateStatement, 2, (item.sourceApp as NSString).utf8String, -1, nil)
                    sqlite3_bind_text(updateStatement, 3, (item.hash as NSString).utf8String, -1, nil)

                    let result = sqlite3_step(updateStatement) == SQLITE_DONE
                    sqlite3_finalize(updateStatement)
                    return result
                }
                return false
            }
            sqlite3_finalize(checkStatement)
        }

        // Insert new item
        var statement: OpaquePointer?
        sqlite3_exec(db, "BEGIN TRANSACTION;", nil, nil, nil)

        let sql = "INSERT INTO clipboard_items (id, content_type, content, preview, source_app, created_at, is_pinned, hash) VALUES (?, ?, ?, ?, ?, ?, ?, ?);"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (item.id.uuidString as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 2, (item.contentType.rawValue as NSString).utf8String, -1, nil)

            if let contentData = item.content.data(using: .utf8) {
                sqlite3_bind_blob(statement, 3, (contentData as NSData).bytes, Int32(contentData.count), nil)
            }

            sqlite3_bind_text(statement, 4, (item.preview as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 5, (item.sourceApp as NSString).utf8String, -1, nil)
            sqlite3_bind_double(statement, 6, item.createdAt.timeIntervalSince1970)
            sqlite3_bind_int(statement, 7, item.isPinned ? 1 : 0)
            sqlite3_bind_text(statement, 8, (item.hash as NSString).utf8String, -1, nil)

            let result = sqlite3_step(statement) == SQLITE_DONE

            if result {
                sqlite3_exec(db, "COMMIT;", nil, nil, nil)
            } else {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                NSLog("[ClipBridge] ✗ Insert failed: \(errmsg)")
                sqlite3_exec(db, "ROLLBACK;", nil, nil, nil)
            }

            sqlite3_finalize(statement)
            return result
        }

        sqlite3_finalize(statement)
        return false
    }

    func fetchItems(limit: Int = 100, offset: Int = 0) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        let sql = "SELECT * FROM clipboard_items ORDER BY created_at DESC LIMIT ? OFFSET ?;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int(statement, 1, Int32(limit))
            sqlite3_bind_int(statement, 2, Int32(offset))

            while sqlite3_step(statement) == SQLITE_ROW {
                if let item = createItemFromStatement(statement) {
                    items.append(item)
                }
            }
        }

        sqlite3_finalize(statement)
        return items
    }

    func searchItems(_ query: String, limit: Int = 100) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        let sql = """
        SELECT clipboard_items.* FROM clipboard_items
        JOIN clipboard_items_fts ON clipboard_items.rowid = clipboard_items_fts.rowid
        WHERE clipboard_items_fts MATCH ?
        ORDER BY created_at DESC LIMIT ?;
        """

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (query as NSString).utf8String, -1, nil)
            sqlite3_bind_int(statement, 2, Int32(limit))

            while sqlite3_step(statement) == SQLITE_ROW {
                if let item = createItemFromStatement(statement) {
                    items.append(item)
                }
            }
        }

        sqlite3_finalize(statement)
        return items
    }

    func deleteItem(id: UUID) -> Bool {
        var statement: OpaquePointer?
        let sql = "DELETE FROM clipboard_items WHERE id = ?;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (id.uuidString as NSString).utf8String, -1, nil)

            let result = sqlite3_step(statement) == SQLITE_DONE
            sqlite3_finalize(statement)
            return result
        }

        sqlite3_finalize(statement)
        return false
    }

    func updateItemPinned(id: UUID, isPinned: Bool) -> Bool {
        var statement: OpaquePointer?
        let sql = "UPDATE clipboard_items SET is_pinned = ? WHERE id = ?;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int(statement, 1, isPinned ? 1 : 0)
            sqlite3_bind_text(statement, 2, (id.uuidString as NSString).utf8String, -1, nil)

            let result = sqlite3_step(statement) == SQLITE_DONE
            sqlite3_finalize(statement)
            return result
        }

        sqlite3_finalize(statement)
        return false
    }

    func deleteOldItems(keepingMaxItems: Int = 500) -> Int {
        var statement: OpaquePointer?

        // Correct logic: Keep all pinned items + newest unpinned items up to keepingMaxItems
        let sql = """
        DELETE FROM clipboard_items
        WHERE is_pinned = 0
        AND id NOT IN (
            SELECT id FROM clipboard_items
            WHERE is_pinned = 0
            ORDER BY created_at DESC
            LIMIT ?
        );
        """

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int(statement, 1, Int32(keepingMaxItems))
            let result = sqlite3_step(statement)
            if result != SQLITE_DONE {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                NSLog("[ClipBridge] ✗ deleteOldItems failed: \(errmsg)")
            }
            let deletedCount = Int(sqlite3_changes(db))
            if deletedCount > 0 {
                NSLog("[ClipBridge] 🗑️ deleteOldItems: Deleted \(deletedCount) old items")
            }
            sqlite3_finalize(statement)
            return deletedCount
        } else {
            let errmsg = String(cString: sqlite3_errmsg(db)!)
            NSLog("[ClipBridge] ✗ deleteOldItems: prepare failed - \(errmsg)")
        }

        sqlite3_finalize(statement)
        return 0
    }

    private func createItemFromStatement(_ statement: OpaquePointer?) -> ClipboardItem? {
        guard let statement = statement else { return nil }

        let idString = String(cString: sqlite3_column_text(statement, 0))
        let contentTypeString = String(cString: sqlite3_column_text(statement, 1))
        let contentData = Data(bytes: sqlite3_column_blob(statement, 2), count: Int(sqlite3_column_bytes(statement, 2)))
        let preview = String(cString: sqlite3_column_text(statement, 3))
        let sourceApp = String(cString: sqlite3_column_text(statement, 4))
        let createdAt = Date(timeIntervalSince1970: sqlite3_column_double(statement, 5))
        let isPinned = sqlite3_column_int(statement, 6) == 1
        let hash = String(cString: sqlite3_column_text(statement, 7))

        guard let id = UUID(uuidString: idString),
              let contentType = ContentType(rawValue: contentTypeString),
              let content = String(data: contentData, encoding: .utf8) else {
            return nil
        }

        return ClipboardItem(
            id: id,
            contentType: contentType,
            content: content,
            preview: preview,
            sourceApp: sourceApp,
            createdAt: createdAt,
            isPinned: isPinned,
            hash: hash
        )
    }

    deinit {
        sqlite3_close(db)
    }
}
