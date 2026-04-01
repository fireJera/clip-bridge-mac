//
//  MockDatabaseService.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

/// Mock implementation of DatabaseServiceProtocol for testing
class MockDatabaseService: DatabaseServiceProtocol {

    // Storage for "saved" items (in memory)
    var savedItems: [ClipboardItem] = []

    // Simulate errors
    var shouldReturnError = false

    // MARK: - DatabaseServiceProtocol

    func saveItem(_ item: ClipboardItem) -> Bool {
        if shouldReturnError {
            return false
        }

        savedItems.append(item)
        return true
    }

    func fetchItems(limit: Int, offset: Int = 0) -> [ClipboardItem] {
        if shouldReturnError {
            return []
        }

        let allItems = savedItems.sorted { $0.createdAt > $1.createdAt }
        let start = min(offset, allItems.count)
        let end = min(offset + limit, allItems.count)
        return Array(allItems[start..<end])
    }

    func searchItems(_ query: String, limit: Int) -> [ClipboardItem] {
        if shouldReturnError {
            return []
        }

        let filtered = savedItems.filter { item in
            item.content.localizedCaseInsensitiveContains(query) ||
            item.preview.localizedCaseInsensitiveContains(query)
        }

        return Array(filtered.prefix(limit))
    }

    func updateItemPinned(id: UUID, isPinned: Bool) -> Bool {
        if shouldReturnError {
            return false
        }

        if let index = savedItems.firstIndex(where: { $0.id == id }) {
            savedItems[index].isPinned = isPinned
            return true
        }

        return false
    }

    func deleteItem(id: UUID) -> Bool {
        if shouldReturnError {
            return false
        }

        if let index = savedItems.firstIndex(where: { $0.id == id }) {
            savedItems.remove(at: index)
            return true
        }

        return false
    }

    func deleteAllUnpinnedItems() -> Int {
        if shouldReturnError {
            return 0
        }

        let initialCount = savedItems.count
        savedItems.removeAll { !$0.isPinned }
        return initialCount - savedItems.count
    }

    func close() {
        // No-op for mock
    }

    // MARK: - Test Helpers

    /// Resets the mock to initial state
    func reset() {
        savedItems.removeAll()
        shouldReturnError = false
    }

    /// Returns the number of items currently stored
    var count: Int {
        return savedItems.count
    }
}
