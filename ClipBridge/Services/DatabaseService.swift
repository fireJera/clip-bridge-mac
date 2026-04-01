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

    /// Serial queue to protect database access from multi-threading issues
    /// All database operations must be executed on this queue
    private let databaseQueue: DispatchQueue = DispatchQueue(label: "com.clipbridge.database", qos: .userInitiated)

    /// Database path with environment isolation
    /// - DEBUG builds: Uses ClipBridge_test.sqlite (test environment)
    /// - Release builds: Uses ClipBridge.sqlite (production environment)
    private let databasePath: String = {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]

        #if DEBUG
            // Test environment - use separate database
            let testDbPath = "\(documentsDirectory)/ClipBridge_test.sqlite"
            NSLog("[ClipBridge] 🔧 TEST ENVIRONMENT - Using database: \(testDbPath)")
            return testDbPath
        #else
            // Production environment - use production database
            let prodDbPath = "\(documentsDirectory)/ClipBridge.sqlite"
            NSLog("[ClipBridge] 🚀 PRODUCTION ENVIRONMENT - Using database: \(prodDbPath)")
            return prodDbPath
        #endif
    }()

    private init() {
        // Initialize database on the serial queue
        databaseQueue.sync {
            openDatabase()
            createTables()
            enableFTS5()
        }
    }

    /// Execute database operation on serial queue for thread safety
    private func executeDatabase<T>(_ operation: () -> T) -> T {
        return databaseQueue.sync {
            operation()
        }
    }

    /// Execute async database operation on serial queue
    private func executeDatabaseAsync<T>(_ operation: @escaping () -> T, completion: @escaping (T) -> Void) {
        databaseQueue.async {
            let result = operation()
            DispatchQueue.main.async {
                completion(result)
            }
        }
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
            hash TEXT NOT NULL,
            user_category_ids TEXT DEFAULT '[]'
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

        // Create user_categories table
        let createUserCategoriesTable = """
        CREATE TABLE IF NOT EXISTS user_categories (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            color_hex TEXT NOT NULL,
            created_at REAL NOT NULL,
            display_order INTEGER NOT NULL DEFAULT 0
        );
        """
        if sqlite3_exec(db, createUserCategoriesTable, nil, nil, nil) != SQLITE_OK {
            let errmsg = String(cString: sqlite3_errmsg(db)!)
            NSLog("[ClipBridge] ✗ Failed to create user_categories table: \(errmsg)")
        } else {
            NSLog("[ClipBridge] ✓ user_categories table created")
        }

        // Create indexes
        let createIndexes = [
            "CREATE INDEX IF NOT EXISTS idx_created_at ON clipboard_items(created_at DESC);",
            "CREATE INDEX IF NOT EXISTS idx_source_app ON clipboard_items(source_app);",
            "CREATE INDEX IF NOT EXISTS idx_content_type ON clipboard_items(content_type);",
            "CREATE INDEX IF NOT EXISTS idx_is_pinned ON clipboard_items(is_pinned);",
            "CREATE INDEX IF NOT EXISTS idx_hash ON clipboard_items(hash);",
            "CREATE INDEX IF NOT EXISTS idx_user_category_order ON user_categories(display_order);"
        ]

        for indexSQL in createIndexes {
            sqlite3_exec(db, indexSQL, nil, nil, nil)
        }

        // Run database migrations
        migrateDatabase()
    }

    /// Migrate database to the latest schema
    /// This handles adding new columns to existing tables
    private func migrateDatabase() {
        // Check if user_category_ids column exists in clipboard_items
        var checkStatement: OpaquePointer?
        let checkColumnSQL = "PRAGMA table_info(clipboard_items);"

        var columnExists = false
        if sqlite3_prepare_v2(db, checkColumnSQL, -1, &checkStatement, nil) == SQLITE_OK {
            while sqlite3_step(checkStatement) == SQLITE_ROW {
                let columnName = String(cString: sqlite3_column_text(checkStatement, 1))
                if columnName == "user_category_ids" {
                    columnExists = true
                    break
                }
            }
        }
        sqlite3_finalize(checkStatement)

        // Add column if it doesn't exist
        if !columnExists {
            let alterSQL = "ALTER TABLE clipboard_items ADD COLUMN user_category_ids TEXT DEFAULT '[]';"
            if sqlite3_exec(db, alterSQL, nil, nil, nil) == SQLITE_OK {
                NSLog("[ClipBridge] ✓ Added user_category_ids column to clipboard_items")
            } else {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                NSLog("[ClipBridge] ✗ Failed to add user_category_ids column: \(errmsg)")
            }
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
        return executeDatabase {
            // Check for duplicate
            var checkStatement: OpaquePointer?
            let checkSQL = "SELECT id FROM clipboard_items WHERE hash = ? LIMIT 1;"

            if sqlite3_prepare_v2(self.db, checkSQL, -1, &checkStatement, nil) == SQLITE_OK {
                sqlite3_bind_text(checkStatement, 1, (item.hash as NSString).utf8String, -1, nil)

                if sqlite3_step(checkStatement) == SQLITE_ROW {
                    // Duplicate found - update timestamp
                    sqlite3_finalize(checkStatement)

                    var updateStatement: OpaquePointer?
                    let updateSQL = "UPDATE clipboard_items SET created_at = ?, source_app = ? WHERE hash = ?;"

                    if sqlite3_prepare_v2(self.db, updateSQL, -1, &updateStatement, nil) == SQLITE_OK {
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
            sqlite3_exec(self.db, "BEGIN TRANSACTION;", nil, nil, nil)

            let sql = "INSERT INTO clipboard_items (id, content_type, content, preview, source_app, created_at, is_pinned, hash) VALUES (?, ?, ?, ?, ?, ?, ?, ?);"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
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
                    sqlite3_exec(self.db, "COMMIT;", nil, nil, nil)
                } else {
                    let errmsg = String(cString: sqlite3_errmsg(self.db)!)
                    NSLog("[ClipBridge] ✗ Insert failed: \(errmsg)")
                    sqlite3_exec(self.db, "ROLLBACK;", nil, nil, nil)
                }

                sqlite3_finalize(statement)
                return result
            }

            sqlite3_finalize(statement)
            return false
        }
    }

    func fetchItems(limit: Int = 100, offset: Int = 0) -> [ClipboardItem] {
        return executeDatabase {
            var items: [ClipboardItem] = []
            var statement: OpaquePointer?

            // Order by: pinned items first (DESC), then by creation date (DESC)
            // This ensures pinned items always appear at the top of the list
            let sql = "SELECT * FROM clipboard_items ORDER BY is_pinned DESC, created_at DESC LIMIT ? OFFSET ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_int(statement, 1, Int32(limit))
                sqlite3_bind_int(statement, 2, Int32(offset))

                while sqlite3_step(statement) == SQLITE_ROW {
                    if let item = self.createItemFromStatement(statement) {
                        items.append(item)
                    }
                }
            }

            sqlite3_finalize(statement)
            return items
        }
    }

    func searchItems(_ query: String, limit: Int = 100) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        // Order by: pinned items first, then by creation date
        let sql = """
        SELECT clipboard_items.* FROM clipboard_items
        JOIN clipboard_items_fts ON clipboard_items.rowid = clipboard_items_fts.rowid
        WHERE clipboard_items_fts MATCH ?
        ORDER BY clipboard_items.is_pinned DESC, clipboard_items.created_at DESC LIMIT ?;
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

    // MARK: - Filter functions (6.4 - 6.7)

    func filterByContentType(_ contentType: ContentType, limit: Int = 100) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        // Order by: pinned items first, then by creation date
        let sql = "SELECT * FROM clipboard_items WHERE content_type = ? ORDER BY is_pinned DESC, created_at DESC LIMIT ?;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (contentType.rawValue as NSString).utf8String, -1, nil)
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

    func filterBySourceApp(_ sourceApp: String, limit: Int = 100) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        let sql = "SELECT * FROM clipboard_items WHERE source_app = ? ORDER BY is_pinned DESC, created_at DESC LIMIT ?;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (sourceApp as NSString).utf8String, -1, nil)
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

    func filterByTimeRange(startDate: Date, endDate: Date, limit: Int = 100) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        let sql = "SELECT * FROM clipboard_items WHERE created_at >= ? AND created_at <= ? ORDER BY is_pinned DESC, created_at DESC LIMIT ?;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_double(statement, 1, startDate.timeIntervalSince1970)
            sqlite3_bind_double(statement, 2, endDate.timeIntervalSince1970)
            sqlite3_bind_int(statement, 3, Int32(limit))

            while sqlite3_step(statement) == SQLITE_ROW {
                if let item = createItemFromStatement(statement) {
                    items.append(item)
                }
            }
        }

        sqlite3_finalize(statement)
        return items
    }

    func filterByPinned(isPinned: Bool, limit: Int = 100) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        let sql = "SELECT * FROM clipboard_items WHERE is_pinned = ? ORDER BY created_at DESC LIMIT ?;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int(statement, 1, isPinned ? 1 : 0)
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

    // Combined filter (6.7)
    func searchWithFilters(
        query: String? = nil,
        contentType: ContentType? = nil,
        sourceApp: String? = nil,
        startDate: Date? = nil,
        endDate: Date? = nil,
        isPinned: Bool? = nil,
        limit: Int = 100
    ) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        var statement: OpaquePointer?

        var sql = "SELECT clipboard_items.* FROM clipboard_items"
        var whereClauses: [String] = []
        var params: [Any] = []
        var bindIndex: Int32 = 1

        // Join with FTS if searching
        if let query = query, !query.isEmpty {
            sql += " JOIN clipboard_items_fts ON clipboard_items.rowid = clipboard_items_fts.rowid"
            whereClauses.append("clipboard_items_fts MATCH ?")
            params.append(query)
        }

        // Add filters
        if let contentType = contentType {
            whereClauses.append("clipboard_items.content_type = ?")
            params.append(contentType.rawValue)
        }

        if let sourceApp = sourceApp {
            whereClauses.append("clipboard_items.source_app = ?")
            params.append(sourceApp)
        }

        if let startDate = startDate {
            whereClauses.append("clipboard_items.created_at >= ?")
            params.append(startDate.timeIntervalSince1970)
        }

        if let endDate = endDate {
            whereClauses.append("clipboard_items.created_at <= ?")
            params.append(endDate.timeIntervalSince1970)
        }

        if let isPinned = isPinned {
            whereClauses.append("clipboard_items.is_pinned = ?")
            params.append(isPinned ? 1 : 0)
        }

        // Build WHERE clause
        if !whereClauses.isEmpty {
            sql += " WHERE " + whereClauses.joined(separator: " AND ")
        }

        // Order by: pinned items first, then by creation date
        sql += " ORDER BY clipboard_items.is_pinned DESC, clipboard_items.created_at DESC LIMIT ?;"
        params.append(limit)

        // Prepare and bind
        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            for param in params {
                if let stringValue = param as? String {
                    sqlite3_bind_text(statement, bindIndex, (stringValue as NSString).utf8String, -1, nil)
                } else if let doubleValue = param as? Double {
                    sqlite3_bind_double(statement, bindIndex, doubleValue)
                } else if let intValue = param as? Int {
                    sqlite3_bind_int(statement, bindIndex, Int32(intValue))
                }
                bindIndex += 1
            }

            while sqlite3_step(statement) == SQLITE_ROW {
                if let item = createItemFromStatement(statement) {
                    items.append(item)
                }
            }
        }

        sqlite3_finalize(statement)
        return items
    }

    // Search result count (6.9)
    func getSearchResultCount(_ query: String) -> Int {
        var statement: OpaquePointer?

        let sql = """
        SELECT COUNT(*) FROM clipboard_items
        JOIN clipboard_items_fts ON clipboard_items.rowid = clipboard_items_fts.rowid
        WHERE clipboard_items_fts MATCH ?;
        """

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (query as NSString).utf8String, -1, nil)

            if sqlite3_step(statement) == SQLITE_ROW {
                let count = Int(sqlite3_column_int(statement, 0))
                sqlite3_finalize(statement)
                return count
            }
        }

        sqlite3_finalize(statement)
        return 0
    }

    func deleteItem(id: UUID) -> Bool {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "DELETE FROM clipboard_items WHERE id = ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_text(statement, 1, (id.uuidString as NSString).utf8String, -1, nil)

                let result = sqlite3_step(statement) == SQLITE_DONE
                sqlite3_finalize(statement)
                return result
            }

            sqlite3_finalize(statement)
            return false
        }
    }

    func updateItemPinned(id: UUID, isPinned: Bool) -> Bool {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "UPDATE clipboard_items SET is_pinned = ? WHERE id = ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_int(statement, 1, isPinned ? 1 : 0)
                sqlite3_bind_text(statement, 2, (id.uuidString as NSString).utf8String, -1, nil)

                let result = sqlite3_step(statement) == SQLITE_DONE
                sqlite3_finalize(statement)
                return result
            }

            sqlite3_finalize(statement)
            return false
        }
    }

    func getPinnedItems() -> [ClipboardItem] {
        return executeDatabase {
            var items: [ClipboardItem] = []
            var statement: OpaquePointer?

            let sql = "SELECT * FROM clipboard_items WHERE is_pinned = 1 ORDER BY created_at DESC;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                while sqlite3_step(statement) == SQLITE_ROW {
                    if let item = self.createItemFromStatement(statement) {
                        items.append(item)
                    }
                }
            }

            sqlite3_finalize(statement)
            return items
        }
    }

    func togglePin(id: UUID) -> Bool? {
        return executeDatabase {
            // We need to find the specific item
            var statement: OpaquePointer?
            let sql = "SELECT is_pinned FROM clipboard_items WHERE id = ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_text(statement, 1, (id.uuidString as NSString).utf8String, -1, nil)

                if sqlite3_step(statement) == SQLITE_ROW {
                    let currentIsPinned = sqlite3_column_int(statement, 0) == 1
                    sqlite3_finalize(statement)
                    return self.updateItemPinned(id: id, isPinned: !currentIsPinned)
                }
            }

            sqlite3_finalize(statement)
            return nil
        }
    }

    func deleteItems(ids: [UUID]) -> Int {
        return executeDatabase {
            var deletedCount = 0

            for id in ids {
                // Call the thread-safe deleteItem
                if self.deleteItem(id: id) {
                    deletedCount += 1
                }
            }

            return deletedCount
        }
    }

    func deleteItemsBefore(date: Date) -> Int {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "DELETE FROM clipboard_items WHERE created_at < ? AND is_pinned = 0;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_double(statement, 1, date.timeIntervalSince1970)

                let result = sqlite3_step(statement)
                if result == SQLITE_DONE {
                    let count = Int(sqlite3_changes(self.db))
                    NSLog("[ClipBridge] 🗑️ Deleted \(count) items before \(date)")
                    sqlite3_finalize(statement)
                    return count
                }
            }

            sqlite3_finalize(statement)
            return 0
        }
    }

    func deleteItemsAfter(date: Date) -> Int {
        var statement: OpaquePointer?
        let sql = "DELETE FROM clipboard_items WHERE created_at > ? AND is_pinned = 0;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_double(statement, 1, date.timeIntervalSince1970)

            let result = sqlite3_step(statement)
            if result == SQLITE_DONE {
                let count = Int(sqlite3_changes(db))
                NSLog("[ClipBridge] 🗑️ Deleted \(count) items after \(date)")
                sqlite3_finalize(statement)
                return count
            }
        }

        sqlite3_finalize(statement)
        return 0
    }

    func deleteItemsBetween(startDate: Date, endDate: Date) -> Int {
        var statement: OpaquePointer?
        let sql = "DELETE FROM clipboard_items WHERE created_at >= ? AND created_at <= ? AND is_pinned = 0;"

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_double(statement, 1, startDate.timeIntervalSince1970)
            sqlite3_bind_double(statement, 2, endDate.timeIntervalSince1970)

            let result = sqlite3_step(statement)
            if result == SQLITE_DONE {
                let count = Int(sqlite3_changes(db))
                NSLog("[ClipBridge] 🗑️ Deleted \(count) items between \(startDate) and \(endDate)")
                sqlite3_finalize(statement)
                return count
            }
        }

        sqlite3_finalize(statement)
        return 0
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

    /// Delete all unpinned items from the database (for bulk clear feature)
    /// Uses a transaction with rollback support for data integrity
    /// Thread-safe: Executes on serial database queue
    /// - Returns: Number of items deleted, or 0 if failed
    func deleteAllUnpinnedItems() -> Int {
        return executeDatabase {
            var statement: OpaquePointer?

            // Start transaction for atomic operation
            sqlite3_exec(self.db, "BEGIN IMMEDIATE TRANSACTION;", nil, nil, nil)

            let sql = "DELETE FROM clipboard_items WHERE is_pinned = 0;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                let result = sqlite3_step(statement)
                if result == SQLITE_DONE {
                    let deletedCount = Int(sqlite3_changes(self.db))

                    // Get pinned count before commit
                    var pinnedCount = 0
                    var countStmt: OpaquePointer?
                    let countSQL = "SELECT COUNT(*) FROM clipboard_items WHERE is_pinned = 1;"
                    if sqlite3_prepare_v2(self.db, countSQL, -1, &countStmt, nil) == SQLITE_OK {
                        if sqlite3_step(countStmt) == SQLITE_ROW {
                            pinnedCount = Int(sqlite3_column_int(countStmt, 0))
                        }
                        sqlite3_finalize(countStmt)
                    }

                    // Commit transaction
                    sqlite3_exec(self.db, "COMMIT;", nil, nil, nil)

                    sqlite3_finalize(statement)
                    NSLog("[ClipBridge] 🗑️ Deleted \(deletedCount) unpinned items, preserved \(pinnedCount) pinned items")
                    return deletedCount
                } else {
                    let errmsg = String(cString: sqlite3_errmsg(self.db)!)
                    NSLog("[ClipBridge] ✗ deleteAllUnpinnedItems failed: \(errmsg)")
                    sqlite3_exec(self.db, "ROLLBACK;", nil, nil, nil)
                }
            }

            sqlite3_finalize(statement)
            return 0
        }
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

        // Try to read user_category_ids (column 8), may not exist in older databases
        var userCategoryIds: [UUID] = []
        let columnCount = sqlite3_column_count(statement)
        if columnCount > 8 {
            if let categoryIdsJson = sqlite3_column_text(statement, 8) {
                let categoryIdsString = String(cString: categoryIdsJson)
                if let data = categoryIdsString.data(using: .utf8),
                   let ids = try? JSONDecoder().decode([UUID].self, from: data) {
                    userCategoryIds = ids
                }
            }
        }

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
            hash: hash,
            userCategoryIds: userCategoryIds
        )
    }

    deinit {
        close()
    }

    func close() {
        if db != nil {
            sqlite3_close(db)
            db = nil
            NSLog("[ClipBridge] ✓ Database closed")
        }
    }
}

// MARK: - DatabaseServiceProtocol Implementation
extension DatabaseService: DatabaseServiceProtocol {
    func saveItem(_ item: ClipboardItem) -> Bool {
        return insertItem(item)
    }
}

// MARK: - User Category Operations
extension DatabaseService {

    /// Insert a new user category
    func insertUserCategory(_ category: UserCategory) -> Bool {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "INSERT INTO user_categories (id, name, color_hex, created_at, display_order) VALUES (?, ?, ?, ?, ?);"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_text(statement, 1, (category.id.uuidString as NSString).utf8String, -1, nil)
                sqlite3_bind_text(statement, 2, (category.name as NSString).utf8String, -1, nil)
                sqlite3_bind_text(statement, 3, (category.colorHex as NSString).utf8String, -1, nil)
                sqlite3_bind_double(statement, 4, category.createdAt.timeIntervalSince1970)
                sqlite3_bind_int(statement, 5, Int32(category.order))

                let result = sqlite3_step(statement) == SQLITE_DONE
                sqlite3_finalize(statement)

                if result {
                    NSLog("[ClipBridge] ✓ User category created: \(category.name)")
                }

                return result
            }

            sqlite3_finalize(statement)
            return false
        }
    }

    /// Update an existing user category
    func updateUserCategory(_ category: UserCategory) -> Bool {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "UPDATE user_categories SET name = ?, color_hex = ?, display_order = ? WHERE id = ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_text(statement, 1, (category.name as NSString).utf8String, -1, nil)
                sqlite3_bind_text(statement, 2, (category.colorHex as NSString).utf8String, -1, nil)
                sqlite3_bind_int(statement, 3, Int32(category.order))
                sqlite3_bind_text(statement, 4, (category.id.uuidString as NSString).utf8String, -1, nil)

                let result = sqlite3_step(statement) == SQLITE_DONE
                sqlite3_finalize(statement)
                return result
            }

            sqlite3_finalize(statement)
            return false
        }
    }

    /// Delete a user category
    func deleteUserCategory(id: UUID) -> Bool {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "DELETE FROM user_categories WHERE id = ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                sqlite3_bind_text(statement, 1, (id.uuidString as NSString).utf8String, -1, nil)

                let result = sqlite3_step(statement) == SQLITE_DONE
                sqlite3_finalize(statement)

                if result {
                    NSLog("[ClipBridge] ✓ User category deleted")
                }

                return result
            }

            sqlite3_finalize(statement)
            return false
        }
    }

    /// Fetch all user categories
    func fetchAllUserCategories() -> [UserCategory] {
        return executeDatabase {
            var categories: [UserCategory] = []
            var statement: OpaquePointer?

            let sql = "SELECT * FROM user_categories ORDER BY display_order ASC;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                while sqlite3_step(statement) == SQLITE_ROW {
                    if let category = self.createUserCategoryFromStatement(statement) {
                        categories.append(category)
                    }
                }
            }

            sqlite3_finalize(statement)
            return categories
        }
    }

    /// Count clipboard items that have a specific category
    func countItemsWithCategory(id: UUID) -> Int {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "SELECT COUNT(*) FROM clipboard_items WHERE user_category_ids LIKE ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                let pattern = "%\"\(id.uuidString)\"%"
                sqlite3_bind_text(statement, 1, (pattern as NSString).utf8String, -1, nil)

                if sqlite3_step(statement) == SQLITE_ROW {
                    let count = Int(sqlite3_column_int(statement, 0))
                    sqlite3_finalize(statement)
                    return count
                }
            }

            sqlite3_finalize(statement)
            return 0
        }
    }

    /// Update user category IDs for a clipboard item
    func updateUserCategoryIds(itemId: UUID, categoryIds: [UUID]) -> Bool {
        return executeDatabase {
            var statement: OpaquePointer?
            let sql = "UPDATE clipboard_items SET user_category_ids = ? WHERE id = ?;"

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                // Encode category IDs as JSON array
                if let jsonData = try? JSONEncoder().encode(categoryIds),
                   let jsonString = String(data: jsonData, encoding: .utf8) {
                    sqlite3_bind_text(statement, 1, (jsonString as NSString).utf8String, -1, nil)
                    sqlite3_bind_text(statement, 2, (itemId.uuidString as NSString).utf8String, -1, nil)

                    let result = sqlite3_step(statement) == SQLITE_DONE
                    sqlite3_finalize(statement)
                    return result
                }
            }

            sqlite3_finalize(statement)
            return false
        }
    }

    /// Remove a category ID from all clipboard items
    func removeCategoryFromItems(categoryId: UUID) -> Bool {
        return executeDatabase {
            // Fetch all items that have this category
            var statement: OpaquePointer?
            let sql = "SELECT id, user_category_ids FROM clipboard_items WHERE user_category_ids LIKE ?;"

            var itemsToUpdate: [(id: UUID, categoryIds: [UUID])] = []

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                let pattern = "%\"\(categoryId.uuidString)\"%"
                sqlite3_bind_text(statement, 1, (pattern as NSString).utf8String, -1, nil)

                while sqlite3_step(statement) == SQLITE_ROW {
                    let idString = String(cString: sqlite3_column_text(statement, 0))
                    let categoryIdsJson = String(cString: sqlite3_column_text(statement, 1))

                    if let id = UUID(uuidString: idString),
                       let data = categoryIdsJson.data(using: .utf8),
                       var categoryIds = try? JSONDecoder().decode([UUID].self, from: data) {
                        categoryIds.removeAll { $0 == categoryId }
                        itemsToUpdate.append((id, categoryIds))
                    }
                }
            }
            sqlite3_finalize(statement)

            // Update each item
            var success = true
            for (id, categoryIds) in itemsToUpdate {
                if !updateUserCategoryIds(itemId: id, categoryIds: categoryIds) {
                    success = false
                }
            }

            return success
        }
    }

    /// Fetch clipboard items filtered by user categories (OR logic)
    func fetchItemsByUserCategories(categoryIds: [UUID], limit: Int = 100) -> [ClipboardItem] {
        guard !categoryIds.isEmpty else {
            return []
        }

        return executeDatabase {
            var items: [ClipboardItem] = []

            // Build SQL query with OR logic for multiple categories
            var sql = "SELECT * FROM clipboard_items WHERE "
            var conditions: [String] = []
            var params: [String] = []

            for categoryId in categoryIds {
                conditions.append("user_category_ids LIKE ?")
                params.append("%\"\(categoryId.uuidString)\"%")
            }

            sql += conditions.joined(separator: " OR ")
            sql += " ORDER BY is_pinned DESC, created_at DESC LIMIT ?;"

            var statement: OpaquePointer?

            if sqlite3_prepare_v2(self.db, sql, -1, &statement, nil) == SQLITE_OK {
                var bindIndex: Int32 = 1
                for param in params {
                    sqlite3_bind_text(statement, bindIndex, (param as NSString).utf8String, -1, nil)
                    bindIndex += 1
                }
                sqlite3_bind_int(statement, bindIndex, Int32(limit))

                while sqlite3_step(statement) == SQLITE_ROW {
                    if let item = self.createItemFromStatement(statement) {
                        items.append(item)
                    }
                }
            }

            sqlite3_finalize(statement)
            return items
        }
    }

    /// Get category statistics - count of items per category
    func fetchCategoryStatistics() -> [(categoryId: UUID, count: Int)] {
        return executeDatabase {
            var statistics: [(UUID, Int)] = []
            var statement: OpaquePointer?

            // Get all categories
            let categories = fetchAllUserCategories()

            for category in categories {
                let count = countItemsWithCategory(id: category.id)
                statistics.append((category.id, count))
            }

            return statistics
        }
    }

    /// Create UserCategory from database statement
    private func createUserCategoryFromStatement(_ statement: OpaquePointer?) -> UserCategory? {
        guard let statement = statement else { return nil }

        let idString = String(cString: sqlite3_column_text(statement, 0))
        let name = String(cString: sqlite3_column_text(statement, 1))
        let colorHex = String(cString: sqlite3_column_text(statement, 2))
        let createdAt = Date(timeIntervalSince1970: sqlite3_column_double(statement, 3))
        let order = Int(sqlite3_column_int(statement, 4))

        guard let id = UUID(uuidString: idString) else {
            return nil
        }

        return UserCategory(
            id: id,
            name: name,
            colorHex: colorHex,
            createdAt: createdAt,
            order: order
        )
    }
}
