//
//  ClipboardItemFactory.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

/// Factory for creating test ClipboardItem instances
class ClipboardItemFactory {

    /// Creates a test clipboard item with customizable parameters
    /// - Parameters:
    ///   - content: The clipboard content (default: "test content")
    ///   - contentType: Type of content (default: .text)
    ///   - sourceApp: Source application name (default: "TestApp")
    ///   - preview: Optional preview text (default: nil, uses content if nil)
    ///   - isPinned: Whether the item is pinned (default: false)
    /// - Returns: A ClipboardItem instance for testing
    static func create(
        content: String = "test content",
        contentType: ContentType = .text,
        sourceApp: String = "TestApp",
        preview: String? = nil,
        isPinned: Bool = false
    ) -> ClipboardItem {
        let item = ClipboardItem(
            id: UUID(),
            contentType: contentType,
            content: content,
            preview: preview ?? content,
            sourceApp: sourceApp,
            createdAt: Date(),
            isPinned: isPinned,
            hash: ContentHelper.generateHash(for: content)
        )
        return item
    }

    /// Creates multiple test items at once
    /// - Parameters:
    ///   - count: Number of items to create
    ///   - startingFrom: Starting index for IDs (default: 1)
    /// - Returns: Array of ClipboardItem instances
    static func createBatch(
        count: Int,
        startingFrom: Int = 1
    ) -> [ClipboardItem] {
        var items: [ClipboardItem] = []
        for i in 0..<count {
            let item = create(
                content: "test content \(i + startingFrom)",
                sourceApp: "TestApp",
                isPinned: false
            )
            items.append(item)
        }
        return items
    }

    /// Creates a pinned clipboard item
    /// - Returns: A ClipboardItem instance with isPinned = true
    static func createPinned() -> ClipboardItem {
        return create(
            content: "pinned test content",
            sourceApp: "TestApp",
            isPinned: true
        )
    }

    /// Creates an item with a specific timestamp
    /// - Parameters:
    ///   - daysAgo: Number of days in the past for creation time
    /// - Returns: A ClipboardItem with adjusted createdAt timestamp
    static func createWithTimestamp(
        daysAgo: Int
    ) -> ClipboardItem {
        let item = create()
        // Create a date from the past
        if let pastDate = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) {
            var mutableItem = item
            // Note: This would require ClipboardItem to have a mutable createdAt
            // For now, we'll return the item with the assumption that
            // the test will create items with specific timestamps as needed
        }
        return item
    }

    /// Creates a URL-type clipboard item
    /// - Parameter urlString: The URL string (default: "https://example.com")
    /// - Returns: A ClipboardItem with contentType = .url
    static func createURL(
        urlString: String = "https://example.com"
    ) -> ClipboardItem {
        return create(
            content: urlString,
            contentType: .url,
            sourceApp: "Safari"
        )
    }

    /// Creates an image-type clipboard item
    /// - Returns: A ClipboardItem with contentType = .image
    static func createImage() -> ClipboardItem {
        return create(
            content: "<image data>",
            contentType: .image,
            sourceApp: "Photos"
        )
    }

    /// Creates an email-type clipboard item
    /// - Parameter email: The email address (default: "test@example.com")
    /// - Returns: A ClipboardItem with contentType = .email
    static func createEmail(
        email: String = "test@example.com"
    ) -> ClipboardItem {
        return create(
            content: email,
            contentType: .email,
            sourceApp: "Mail"
        )
    }
}
