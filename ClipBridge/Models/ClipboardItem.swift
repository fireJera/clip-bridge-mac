//
//  ClipboardItem.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation

enum ContentType: String, Codable {
    case text
    case image
    case url
    case file
    case color
    case email
    case phoneNumber
    case unknown
}

struct ClipboardItem: Identifiable, Codable {
    let id: UUID
    let contentType: ContentType
    let content: String // Base64 encoded for binary data
    let preview: String
    let sourceApp: String
    let createdAt: Date
    var isPinned: Bool
    let hash: String
    var userCategoryIds: [UUID] // User-defined category IDs

    init(id: UUID = UUID(),
         contentType: ContentType,
         content: String,
         preview: String,
         sourceApp: String = "Unknown",
         createdAt: Date = Date(),
         isPinned: Bool = false,
         hash: String,
         userCategoryIds: [UUID] = []) {
        self.id = id
        self.contentType = contentType
        self.content = content
        self.preview = preview
        self.sourceApp = sourceApp
        self.createdAt = createdAt
        self.isPinned = isPinned
        self.hash = hash
        self.userCategoryIds = userCategoryIds
    }
}

struct Tag: Identifiable, Codable {
    let id: UUID
    var name: String
    var color: String

    init(id: UUID = UUID(), name: String, color: String = "#007AFF") {
        self.id = id
        self.name = name
        self.color = color
    }
}

struct ItemTag: Identifiable, Codable {
    let id: UUID
    let itemId: UUID
    let tagId: UUID

    init(id: UUID = UUID(), itemId: UUID, tagId: UUID) {
        self.id = id
        self.itemId = itemId
        self.tagId = tagId
    }
}

// MARK: - User Categories Extension
extension ClipboardItem {
    /// Get user categories for this item
    /// This requires fetching categories from UserCategoryManager
    func userCategories(from allCategories: [UserCategory]) -> [UserCategory] {
        return allCategories.filter { userCategoryIds.contains($0.id) }
    }
}
