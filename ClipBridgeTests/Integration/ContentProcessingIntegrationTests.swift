//
//  ContentProcessingIntegrationTests.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

// 8.3 Integration Tests: Content Processing
class ContentProcessingIntegrationTests: XCTestCase {
    var database: DatabaseService!

    override func setUp() {
        super.setUp()
        database = DatabaseService.shared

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

    func test_urlContent_typeDetectedAndSaved() {
        let url = "https://example.com/test"
        let type = ContentHelper.detectContentType(for: url)

        XCTAssertEqual(type, .url, "Should detect as URL")

        let item = ClipboardItem(
            contentType: type,
            content: url,
            preview: ContentHelper.generateOptimizedPreview(for: url),
            sourceApp: "Safari",
            isPinned: false,
            hash: ContentHelper.generateHash(for: url)
        )

        let success = database.insertItem(item)
        XCTAssertTrue(success, "URL item should be saved")

        let fetched = database.fetchItems(limit: 1, offset: 0)
        XCTAssertEqual(fetched[0].contentType, .url, "Saved item should have URL type")
    }

    func test_largeContent_previewTruncated() {
        let largeContent = String(repeating: "A", count: 1000)
        let preview = ContentHelper.generateOptimizedPreview(for: largeContent)

        XCTAssertLessThan(preview.count, largeContent.count, "Preview should be truncated")
        XCTAssertTrue(preview.hasSuffix("..."), "Preview should end with ...")
    }

    func test_sensitiveContent_filtered() {
        let sensitiveContent = "my password is secret123"

        let shouldFilter = PrivacyManager.shared.shouldFilterContent(sensitiveContent)
        XCTAssertTrue(shouldFilter, "Sensitive content should be filtered")

        // Even if we try to save, the PrivacyManager would filter it
        let item = ClipboardItem(
            contentType: .text,
            content: sensitiveContent,
            preview: "password...",
            sourceApp: "TestApp",
            isPinned: false,
            hash: ContentHelper.generateHash(for: sensitiveContent)
        )

        // Direct insert works, but ClipboardMonitor would filter this
        let success = database.insertItem(item)
        XCTAssertTrue(success, "Direct insert works")
    }

    static var allTests = [
        ("test_urlContent_typeDetectedAndSaved", test_urlContent_typeDetectedAndSaved),
        ("test_largeContent_previewTruncated", test_largeContent_previewTruncated),
        ("test_sensitiveContent_filtered", test_sensitiveContent_filtered),
    ]
}
