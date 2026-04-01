//
//  DatabaseServiceProtocol.swift
//  ClipBridge
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation

/// Protocol defining database operations for testing and dependency injection
protocol DatabaseServiceProtocol {

    /// Saves a clipboard item to the database
    /// - Parameter item: The ClipboardItem to save
    /// - Returns: true if save was successful, false otherwise
    func saveItem(_ item: ClipboardItem) -> Bool

    /// Fetches clipboard items from the database
    /// - Parameters:
    ///   - limit: Maximum number of items to fetch
    ///   - offset: Number of items to skip (default: 0)
    /// - Returns: Array of ClipboardItem instances
    func fetchItems(limit: Int, offset: Int) -> [ClipboardItem]

    /// Searches for clipboard items matching a query
    /// - Parameters:
    ///   - query: Search query string
    ///   - limit: Maximum number of results
    /// - Returns: Array of matching ClipboardItem instances
    func searchItems(_ query: String, limit: Int) -> [ClipboardItem]

    /// Updates the pinned status of an item
    /// - Parameters:
    ///   - id: The item ID to update
    ///   - isPinned: New pinned status
    /// - Returns: true if update was successful, false otherwise
    func updateItemPinned(id: UUID, isPinned: Bool) -> Bool

    /// Deletes a clipboard item
    /// - Parameter id: The item ID to delete
    /// - Returns: true if deletion was successful, false otherwise
    func deleteItem(id: UUID) -> Bool

    /// Deletes all unpinned clipboard items
    /// - Returns: Number of items deleted
    func deleteAllUnpinnedItems() -> Int

    /// Closes the database connection
    func close()
}
