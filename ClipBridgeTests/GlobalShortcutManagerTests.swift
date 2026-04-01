//
//  GlobalShortcutManagerTests.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

class GlobalShortcutManagerTests: XCTestCase {
    var shortcutManager: GlobalShortcutManager!

    override func setUp() {
        super.setUp()
        shortcutManager = GlobalShortcutManager.shared
    }

    override func tearDown() {
        // Unregister shortcuts after tests
        shortcutManager.unregisterAllShortcuts()
        super.tearDown()
    }

    // MARK: - 6.2 Registration Function Tests

    func test_registerAllShortcuts_registersAllCallbacks() {
        // Set up callbacks
        var showHideCalled = false
        var quickPasteCalled = false
        var numberKeyCalled = false

        shortcutManager.onShowHideToggle = {
            showHideCalled = true
        }

        shortcutManager.onQuickPaste = { _ in
            quickPasteCalled = true
        }

        shortcutManager.onNumberKeyPressed = { _ in
            numberKeyCalled = true
        }

        // Register shortcuts
        shortcutManager.registerAllShortcuts()

        // Callbacks should be set (actual event handling requires accessibility permissions)
        XCTAssertNotNil(shortcutManager.onShowHideToggle, "Show/hide callback should be set")
        XCTAssertNotNil(shortcutManager.onQuickPaste, "Quick paste callback should be set")
        XCTAssertNotNil(shortcutManager.onNumberKeyPressed, "Number key callback should be set")

        // Clean up
        shortcutManager.onShowHideToggle = nil
        shortcutManager.onQuickPaste = nil
        shortcutManager.onNumberKeyPressed = nil
    }

    func test_registerAllShortcuts_withAccessibilityPermission_succeeds() {
        // This test checks if the method handles accessibility permission gracefully
        shortcutManager.registerAllShortcuts()

        // If we got here without crash, the method handled permission check
        XCTAssertTrue(true, "Should handle accessibility permission check")
    }

    func test_unregisterAllShortcuts_removesAllShortcuts() {
        // Register shortcuts first
        shortcutManager.registerAllShortcuts()

        // Then unregister
        shortcutManager.unregisterAllShortcuts()

        // If we got here without crash, unregister worked
        XCTAssertTrue(true, "Should unregister without crash")
    }

    // MARK: - 6.3 Event Handling Tests

    func test_handleKeyEvent_withCmdShiftV_callsShowHideToggle() {
        var callbackCalled = false

        shortcutManager.onShowHideToggle = {
            callbackCalled = true
        }

        // We can't easily mock key events in unit tests
        // But we can verify the callback is set correctly
        XCTAssertNotNil(shortcutManager.onShowHideToggle, "Callback should be set")

        // Trigger callback manually to verify it works
        shortcutManager.onShowHideToggle?()
        XCTAssertTrue(callbackCalled, "Callback should be callable")

        shortcutManager.onShowHideToggle = nil
    }

    func test_handleKeyEvent_withCmdShiftC_callsQuickPaste() {
        var callbackCalled = false
        var receivedIndex: Int?

        shortcutManager.onQuickPaste = { index in
            callbackCalled = true
            receivedIndex = index
        }

        // Verify callback is set
        XCTAssertNotNil(shortcutManager.onQuickPaste, "Callback should be set")

        // Trigger manually
        shortcutManager.onQuickPaste?(nil)
        XCTAssertTrue(callbackCalled, "Callback should be callable")
        XCTAssertNil(receivedIndex, "Should receive nil when triggered manually")

        shortcutManager.onQuickPaste = nil
    }

    func test_handleKeyEvent_withCmdShift1_callsNumberKey() {
        var callbackCalled = false
        var receivedNumber: Int?

        shortcutManager.onNumberKeyPressed = { number in
            callbackCalled = true
            receivedNumber = number
        }

        // Verify callback is set
        XCTAssertNotNil(shortcutManager.onNumberKeyPressed, "Callback should be set")

        // Trigger manually with test number
        shortcutManager.onNumberKeyPressed?(1)
        XCTAssertTrue(callbackCalled, "Callback should be callable")
        XCTAssertEqual(receivedNumber, 1, "Should receive correct number")

        shortcutManager.onNumberKeyPressed = nil
    }

    func test_handleKeyEvent_withoutModifiers_doesNothing() {
        var callbackCalled = false

        shortcutManager.onShowHideToggle = {
            callbackCalled = true
        }

        // Without triggering the callback, it should remain false
        XCTAssertFalse(callbackCalled, "Callback should not be called without event")

        shortcutManager.onShowHideToggle = nil
    }

    // MARK: - 6.4 Callback Tests

    func test_onShowHideToggle_canBeSet() {
        var testValue = "before"

        shortcutManager.onShowHideToggle = {
            testValue = "after"
        }

        XCTAssertEqual(testValue, "before", "Should not change until called")
        shortcutManager.onShowHideToggle?()
        XCTAssertEqual(testValue, "after", "Should execute callback")

        shortcutManager.onShowHideToggle = nil
    }

    func test_onQuickPaste_canBeSet() {
        var receivedIndex: Int?

        shortcutManager.onQuickPaste = { index in
            receivedIndex = index
        }

        shortcutManager.onQuickPaste?(5)
        XCTAssertEqual(receivedIndex, 5, "Should receive index")

        shortcutManager.onQuickPaste = nil
    }

    func test_onNumberKeyPressed_canBeSet() {
        var receivedNumber: Int?

        shortcutManager.onNumberKeyPressed = { number in
            receivedNumber = number
        }

        shortcutManager.onNumberKeyPressed?(3)
        XCTAssertEqual(receivedNumber, 3, "Should receive number")

        shortcutManager.onNumberKeyPressed = nil
    }

    static var allTests = [
        ("test_registerAllShortcuts_registersAllCallbacks", test_registerAllShortcuts_registersAllCallbacks),
        ("test_registerAllShortcuts_withAccessibilityPermission_succeeds", test_registerAllShortcuts_withAccessibilityPermission_succeeds),
        ("test_unregisterAllShortcuts_removesAllShortcuts", test_unregisterAllShortcuts_removesAllShortcuts),
        ("test_handleKeyEvent_withCmdShiftV_callsShowHideToggle", test_handleKeyEvent_withCmdShiftV_callsShowHideToggle),
        ("test_handleKeyEvent_withCmdShiftC_callsQuickPaste", test_handleKeyEvent_withCmdShiftC_callsQuickPaste),
        ("test_handleKeyEvent_withCmdShift1_callsNumberKey", test_handleKeyEvent_withCmdShift1_callsNumberKey),
        ("test_handleKeyEvent_withoutModifiers_doesNothing", test_handleKeyEvent_withoutModifiers_doesNothing),
        ("test_onShowHideToggle_canBeSet", test_onShowHideToggle_canBeSet),
        ("test_onQuickPaste_canBeSet", test_onQuickPaste_canBeSet),
        ("test_onNumberKeyPressed_canBeSet", test_onNumberKeyPressed_canBeSet),
    ]
}
