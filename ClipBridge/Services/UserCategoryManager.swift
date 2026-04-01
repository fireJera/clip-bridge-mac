//
//  UserCategoryManager.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
import Combine

/// Manager for user-defined categories
/// Handles CRUD operations for user categories and provides reactive updates
class UserCategoryManager: ObservableObject {
    static let shared = UserCategoryManager()

    // MARK: - Published Properties

    @Published var categories: [UserCategory] = []

    // MARK: - Constants

    private let maxCategories = 20
    private let db = DatabaseService.shared

    private init() {
        loadCategories()
    }

    // MARK: - Create Category

    /// Create a new user category
    /// - Parameters:
    ///   - name: Category name
    ///   - colorHex: Color in hex format (#RRGGBB)
    /// - Returns: Result containing the created category or error
    func createCategory(name: String, colorHex: String) -> Result<UserCategory, CategoryError> {
        // Validate name
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .failure(.emptyName)
        }

        // Check for duplicate name
        guard !categories.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) else {
            return .failure(.duplicateName)
        }

        // Check max categories limit
        guard categories.count < maxCategories else {
            return .failure(.maxLimitReached)
        }

        // Create category
        let newCategory = UserCategory(
            name: trimmedName,
            colorHex: colorHex,
            order: categories.count
        )

        // Save to database
        guard db.insertUserCategory(newCategory) else {
            return .failure(.databaseError)
        }

        // Update local cache
        categories.append(newCategory)

        return .success(newCategory)
    }

    // MARK: - Update Category

    /// Update an existing category
    /// - Parameters:
    ///   - id: Category ID
    ///   - name: New name (optional)
    ///   - colorHex: New color (optional)
    /// - Returns: Success or failure
    func updateCategory(id: UUID, name: String? = nil, colorHex: String? = nil) -> Bool {
        guard let index = categories.firstIndex(where: { $0.id == id }) else {
            return false
        }

        var updatedCategory = categories[index]

        // Update name if provided
        if let newName = name {
            let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedName.isEmpty else {
                return false
            }

            // Check for duplicate name (excluding current category)
            let duplicateName = categories.contains { category in
                category.id != id && category.name.lowercased() == trimmedName.lowercased()
            }
            guard !duplicateName else {
                return false
            }

            updatedCategory.name = trimmedName
        }

        // Update color if provided
        if let newColor = colorHex {
            updatedCategory.colorHex = newColor
        }

        // Save to database
        guard db.updateUserCategory(updatedCategory) else {
            return false
        }

        // Update local cache
        categories[index] = updatedCategory

        return true
    }

    // MARK: - Delete Category

    /// Delete a category
    /// - Parameter id: Category ID
    /// - Returns: Number of clipboard items that were using this category
    func deleteCategory(id: UUID) -> Int? {
        guard let index = categories.firstIndex(where: { $0.id == id }) else {
            return nil
        }

        // Get count of items using this category
        let affectedItemsCount = db.countItemsWithCategory(id: id)

        // Remove from database
        guard db.deleteUserCategory(id: id) else {
            return nil
        }

        // Remove from local cache
        categories.remove(at: index)

        // Reorder remaining categories
        reorderCategories()

        // Update all clipboard items that had this category
        if affectedItemsCount > 0 {
            _ = db.removeCategoryFromItems(categoryId: id)
        }

        return affectedItemsCount
    }

    // MARK: - Reorder Categories

    /// Reorder categories by swapping two categories
    /// - Parameters:
    ///   - from: Source index
    ///   - to: Destination index
    func reorderCategories(from: Int, to: Int) {
        guard from != to,
              from >= 0, from < categories.count,
              to >= 0, to < categories.count else {
            return
        }

        let category = categories.remove(at: from)
        categories.insert(category, at: to)

        // Update order values
        for (index, var category) in categories.enumerated() {
            category.order = index
            _ = db.updateUserCategory(category)
        }
    }

    /// Reorder all categories based on current array order
    private func reorderCategories() {
        for (index, var category) in categories.enumerated() {
            category.order = index
            _ = db.updateUserCategory(category)
        }
    }

    // MARK: - Load Categories

    /// Load all categories from database
    private func loadCategories() {
        categories = db.fetchAllUserCategories().sorted { $0.order < $1.order }
    }

    /// Reload categories from database
    func refresh() {
        loadCategories()
    }

    // MARK: - Category Statistics

    /// Get statistics for all categories
    /// - Returns: Array of tuples containing category and item count
    func getCategoryStatistics() -> [(category: UserCategory, count: Int)] {
        return categories.map { category in
            let count = db.countItemsWithCategory(id: category.id)
            return (category, count)
        }.sorted { $0.count > $1.count }
    }
}

// MARK: - Errors

enum CategoryError: Error, LocalizedError {
    case emptyName
    case duplicateName
    case maxLimitReached
    case databaseError

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Category name cannot be empty"
        case .duplicateName:
            return "A category with this name already exists"
        case .maxLimitReached:
            return "Maximum number of categories (20) reached"
        case .databaseError:
            return "Database error occurred"
        }
    }
}
