//
//  ClipboardManager.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
import Combine
import AppKit

/// Clipboard data manager using Combine for reactive updates
/// Implements single-source-of-truth pattern for clipboard items
@MainActor
class ClipboardManager: ObservableObject {
    // MARK: - Singleton
    static let shared = ClipboardManager()

    // MARK: - Published Properties
    @Published var clipboardItems: [ClipboardItem] = []

    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let databaseService = DatabaseService.shared

    // MARK: - Initialization
    private init() {
        // Load initial data
        loadItems()

        // Listen for database change notifications
        NotificationCenter.default.publisher(for: Notification.Name("ClipboardItemsDidChange"))
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.loadItems()
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods

    /// Load clipboard items from database
    func loadItems(limit: Int = 500) {
        clipboardItems = databaseService.fetchItems(limit: limit)
        NSLog("[ClipBridge] 📋 Loaded \(clipboardItems.count) items")
    }

    /// Search clipboard items
    func searchItems(query: String, contentType: ContentType? = nil, sourceApp: String? = nil, limit: Int = 100) {
        if query.isEmpty {
            loadItems(limit: limit)
        } else {
            clipboardItems = databaseService.searchWithFilters(
                query: query,
                contentType: contentType,
                sourceApp: sourceApp,
                limit: limit
            )
            NSLog("[ClipBridge] 🔍 Found \(clipboardItems.count) items for '\(query)'")
        }
    }

    /// Filter items with multiple criteria
    func filterItems(
        query: String? = nil,
        contentType: ContentType? = nil,
        sourceApp: String? = nil,
        categoryIds: [UUID] = [],
        limit: Int = 100
    ) {
        // If category filtering is active, use category-specific query
        if !categoryIds.isEmpty {
            clipboardItems = databaseService.fetchItemsByUserCategories(
                categoryIds: categoryIds,
                limit: limit
            )

            // Apply additional filters (query, contentType, sourceApp) in memory
            if !clipboardItems.isEmpty {
                if let query = query, !query.isEmpty {
                    clipboardItems = clipboardItems.filter { item in
                        item.preview.localizedCaseInsensitiveContains(query) ||
                        item.sourceApp.localizedCaseInsensitiveContains(query)
                    }
                }
                if let contentType = contentType {
                    clipboardItems = clipboardItems.filter { $0.contentType == contentType }
                }
                if let sourceApp = sourceApp {
                    clipboardItems = clipboardItems.filter { $0.sourceApp == sourceApp }
                }
            }
        } else {
            clipboardItems = databaseService.searchWithFilters(
                query: query,
                contentType: contentType,
                sourceApp: sourceApp,
                limit: limit
            )
        }
    }

    /// Refresh items (reload from database)
    func refresh() {
        loadItems()
    }

    // MARK: - Item Operations

    /// Copy item to clipboard
    func copyToClipboard(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        NSLog("[ClipBridge] ✓ Copied: \(item.preview)")
    }

    /// Toggle pin status
    func togglePin(_ item: ClipboardItem) {
        if databaseService.updateItemPinned(id: item.id, isPinned: !item.isPinned) {
            // Force reload to get updated data
            loadItems()
        }
    }

    /// Delete item
    func deleteItem(_ item: ClipboardItem) {
        if databaseService.deleteItem(id: item.id) {
            // Remove from local state immediately for responsive UI
            clipboardItems.removeAll { $0.id == item.id }
            // Then reload to ensure consistency
            loadItems()
        }
    }

    /// Delete multiple items
    func deleteItems(_ items: [ClipboardItem]) {
        let ids = items.map { $0.id }
        let deletedCount = databaseService.deleteItems(ids: ids)
        if deletedCount > 0 {
            // Reload to reflect changes
            loadItems()
        }
    }

    // MARK: - Computed Properties

    /// Get unpinned items count
    var unpinnedCount: Int {
        clipboardItems.filter { !$0.isPinned }.count
    }

    /// Get pinned items count
    var pinnedCount: Int {
        clipboardItems.filter { $0.isPinned }.count
    }

    /// Get items by content type
    func itemsByContentType(_ type: ContentType) -> [ClipboardItem] {
        clipboardItems.filter { $0.contentType == type }
    }

    /// Get pinned items
    var pinnedItems: [ClipboardItem] {
        clipboardItems.filter { $0.isPinned }
        .sorted { $0.createdAt > $1.createdAt }
    }

    /// Get unpinned items
    var unpinnedItems: [ClipboardItem] {
        clipboardItems.filter { !$0.isPinned }
        .sorted { $0.createdAt > $1.createdAt }
    }
}
