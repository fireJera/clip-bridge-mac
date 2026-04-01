//
//  BulkClearIntegrationTests.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

// 8.5 Integration Tests: Bulk Clear
class BulkClearIntegrationTests: XCTestCase {
    var database: DatabaseService!
    var privacyManager: PrivacyManager!

    override func setUp() {
        super.setUp()
        database = DatabaseService.shared
        privacyManager = PrivacyManager.shared

        // Clear any existing data
        let items = database.fetchItems(limit: 10000, offset: 0)
        if !items.isEmpty {
            _ = database.deleteItems(ids: items.map { $0.id })
        }
    }

    override func tearDown() {
        // Clean up test data
        let items = database.fetchItems(limit: 10000, offset: 0)
        if !items.isEmpty {
            _ = database.deleteItems(ids: items.map { $0.id })
        }
        super.tearDown()
    }

    func test_bulkClear_deletesOnlyUnpinned() {
        // Create test items
        let pinnedItem = ClipboardItem(
            contentType: .text,
            content: "Pinned item",
            preview: "Pinned",
            sourceApp: "TestApp",
            isPinned: true,
            hash: "pinned-bulk-hash"
        )

        let unpinnedItem1 = ClipboardItem(
            contentType: .text,
            content: "Unpinned 1",
            preview: "U1",
            sourceApp: "TestApp",
            isPinned: false,
            hash: "unpinned-1-hash"
        )

        let unpinnedItem2 = ClipboardItem(
            contentType: .text,
            content: "Unpinned 2",
            preview: "U2",
            sourceApp: "TestApp",
            isPinned: false,
            hash: "unpinned-2-hash"
        )

        _ = database.insertItem(pinnedItem)
        _ = database.insertItem(unpinnedItem1)
        _ = database.insertItem(unpinnedItem2)

        // Clear all unpinned
        let deleted = privacyManager.clearAllHistory()

        XCTAssertEqual(deleted, 2, "Should delete 2 unpinned items")

        let remaining = database.fetchItems(limit: 10, offset: 0)
        XCTAssertEqual(remaining.count, 1, "Should have 1 pinned item remaining")
        XCTAssertTrue(remaining[0].isPinned, "Remaining item should be pinned")
    }

    static var allTests = [
        ("test_bulkClear_deletesOnlyUnpinned", test_bulkClear_deletesOnlyUnpinned),
    ]
}
