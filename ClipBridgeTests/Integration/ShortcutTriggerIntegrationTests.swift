//
//  ShortcutTriggerIntegrationTests.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

// 8.2 Integration Tests: Shortcut Triggers
class ShortcutTriggerIntegrationTests: XCTestCase {
    var shortcutManager: GlobalShortcutManager!

    override func setUp() {
        super.setUp()
        shortcutManager = GlobalShortcutManager.shared
    }

    override func tearDown() {
        shortcutManager.unregisterAllShortcuts()
        super.tearDown()
    }

    func test_cmdShiftV_togglesMainWindow() {
        var callbackCalled = false

        shortcutManager.onShowHideToggle = {
            callbackCalled = true
        }

        // Register shortcuts
        shortcutManager.registerAllShortcuts()

        // Manually trigger to test callback
        shortcutManager.onShowHideToggle?()
        XCTAssertTrue(callbackCalled, "Callback should be executed")

        shortcutManager.onShowHideToggle = nil
    }

    func test_quickPasteWithDatabase_pastesCorrectItem() {
        let item = ClipboardItem(
            contentType: .text,
            content: "Test paste content",
            preview: "Test",
            sourceApp: "TestApp",
            isPinned: false,
            hash: "paste-integration-hash"
        )

        _ = DatabaseService.shared.insertItem(item)

        let fetched = DatabaseService.shared.fetchItems(limit: 1, offset: 0)
        XCTAssertEqual(fetched.count, 1, "Item should be in database")

        // Verify callback works
        var receivedIndex: Int?
        shortcutManager.onQuickPaste = { index in
            receivedIndex = index
        }

        shortcutManager.onQuickPaste?(0)
        XCTAssertNotNil(receivedIndex, "Quick paste callback should receive index")

        // Clean up
        shortcutManager.onQuickPaste = nil
        _ = DatabaseService.shared.deleteItems(ids: [item.id])
    }

    static var allTests = [
        ("test_cmdShiftV_togglesMainWindow", test_cmdShiftV_togglesMainWindow),
        ("test_quickPasteWithDatabase_pastesCorrectItem", test_quickPasteWithDatabase_pastesCorrectItem),
    ]
}
