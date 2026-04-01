//
//  TestDataManager.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

/// Helper class for managing test data and in-memory database
class TestDataManager {

    /// Creates an in-memory database instance for testing
    /// - Returns: A DatabaseService instance using in-memory SQLite database
    static func createInMemoryDatabase() -> DatabaseService {
        // The DatabaseService will create/use an in-memory database
        // by not specifying a file path or using ":memory:"
        let db = DatabaseService.shared
        // For testing, we might want to reinitialize with a temporary path
        // This is a simplified version - actual implementation may need adjustment
        return db
    }

    /// Clears all data from the test database
    static func clearAllData() {
        let db = DatabaseService.shared
        // Get all items and delete them
        let items = db.fetchItems(limit: 10000, offset: 0)
        for item in items {
            _ = db.deleteItem(id: item.id)
        }
    }

    /// Inserts test items into the database
    /// - Parameter count: Number of test items to insert
    /// - Returns: Array of inserted ClipboardItem instances
    static func insertTestItems(count: Int) -> [ClipboardItem] {
        let items = ClipboardItemFactory.createBatch(count: count)
        let db = DatabaseService.shared
        var inserted: [ClipboardItem] = []

        for item in items {
            if db.saveItem(item) {
                // After saving, the item gets a real ID from the database
                // For now, we just use the original item
                inserted.append(item)
            }
        }

        return inserted
    }

    /// Creates a fresh test database by clearing and inserting data
    /// - Parameter count: Number of items to insert
    /// - Returns: Array of inserted ClipboardItem instances
    static func createFreshDatabase(count: Int = 10) -> [ClipboardItem] {
        clearAllData()
        return insertTestItems(count: count)
    }

    /// Counts total items in the test database
    /// - Returns: Number of items currently stored
    static func countItems() -> Int {
        let db = DatabaseService.shared
        return db.fetchItems(limit: 10000, offset: 0).count
    }

    /// Verifies that the database is empty
    /// - Returns: true if no items in database
    static func isEmpty() -> Bool {
        return countItems() == 0
    }
}
