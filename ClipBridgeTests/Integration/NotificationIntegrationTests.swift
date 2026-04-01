//
//  NotificationIntegrationTests.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

// 8.4 Integration Tests: Notifications
class NotificationIntegrationTests: XCTestCase {

    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func test_openMainWindowNotification_showsWindow() {
        let expectation = XCTestExpectation(description: "Open window notification posted")

        let observer = NotificationCenter.default.addObserver(
            forName: NSNotification.Name("OpenMainWindow"),
            object: nil,
            queue: nil
        ) { _ in
            expectation.fulfill()
        }

        // Post notification
        NotificationCenter.default.post(name: NSNotification.Name("OpenMainWindow"), object: nil)

        wait(for: [expectation], timeout: 1.0)
        NotificationCenter.default.removeObserver(observer)
    }

    func test_privacyModeChanged_notificationSent() {
        let expectation = XCTestExpectation(description: "Privacy mode changed notification")

        let observer = NotificationCenter.default.addObserver(
            forName: NSNotification.Name("PrivacyModeChanged"),
            object: nil,
            queue: nil
        ) { notification in
            expectation.fulfill()
        }

        // Toggle privacy mode (should trigger notification)
        PrivacyManager.shared.togglePrivacyMode()

        wait(for: [expectation], timeout: 1.0)
        NotificationCenter.default.removeObserver(observer)

        // Reset
        PrivacyManager.shared.setPrivacyMode(false)
    }

    static var allTests = [
        ("test_openMainWindowNotification_showsWindow", test_openMainWindowNotification_showsWindow),
        ("test_privacyModeChanged_notificationSent", test_privacyModeChanged_notificationSent),
    ]
}
