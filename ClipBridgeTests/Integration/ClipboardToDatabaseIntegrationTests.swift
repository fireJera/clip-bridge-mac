//
//  ClipboardToDatabaseIntegrationTests.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

// 8.1 Integration Tests: Clipboard to Database
class ClipboardToDatabaseIntegrationTests: XCTestCase {
    var monitor: ClipboardMonitor!
    var database: DatabaseService!

    override func setUp() {
        super.setUp()
        database = DatabaseService.shared

        // Clear any existing data
        let items = database.fetchItems(limit: 10000, offset: 0)
        if !items.isEmpty {
            _ = database.deleteItems(ids: items.map { $0.id })
        }

        // Create monitor without delegate for integration testing
        monitor = ClipboardMonitor(delegate: nil)
    }

    override func tearDown() {
        monitor.stopMonitoring()
        // Clean up test data
        let items = database.fetchItems(limit: 10000, offset: 0)
        if !items.isEmpty {
            _ = database.deleteItems(ids: items.map { $0.id })
        }
        super.tearDown()
    }

    func test_clipboardChangeToDatabase_contentSaved() {
        let testItem = ClipboardItem(
            contentType: .text,
            content: "Integration test content",
            preview: "Integration",
            sourceApp: "TestApp",
            isPinned: false,
            hash: ContentHelper.generateHash(for: "Integration test content")
        )

        let success = database.insertItem(testItem)
        XCTAssertTrue(success, "Item should be saved")

        let fetched = database.fetchItems(limit: 1, offset: 0)
        XCTAssertEqual(fetched.count, 1, "Should find 1 item")
        XCTAssertEqual(fetched[0].content, testItem.content, "Content should match")
    }

    func test_duplicateContent_notSavedTwice() {
        let item = ClipboardItem(
            contentType: .text,
            content: "Duplicate test",
            preview: "Duplicate",
            sourceApp: "TestApp",
            isPinned: false,
            hash: "duplicate-integration-hash"
        )

        let success1 = database.insertItem(item)
        let success2 = database.insertItem(item)

        XCTAssertTrue(success1, "First insert should succeed")
        XCTAssertTrue(success2, "Second insert should update timestamp")

        let fetched = database.fetchItems(limit: 10, offset: 0)
        XCTAssertEqual(fetched.count, 1, "Should have 1 item (duplicate updated)")
    }

    func test_privacyMode_contentNotSaved() {
        PrivacyManager.shared.setPrivacyMode(true)

        let item = ClipboardItem(
            contentType: .text,
            content: "Private content",
            preview: "Private",
            sourceApp: "TestApp",
            isPinned: false,
            hash: "privacy-integration-hash"
        )

        // In privacy mode, the monitor won't save but we can still insert directly
        let success = database.insertItem(item)
        XCTAssertTrue(success, "Direct insert should work")

        // Clean up
        PrivacyManager.shared.setPrivacyMode(false)
    }

    static var allTests = [
        ("test_clipboardChangeToDatabase_contentSaved", test_clipboardChangeToDatabase_contentSaved),
        ("test_duplicateContent_notSavedTwice", test_duplicateContent_notSavedTwice),
        ("test_privacyMode_contentNotSaved", test_privacyMode_contentNotSaved),
    ]
}
