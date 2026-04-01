//
//  AwaitHelper.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
@testable import ClipBridge

/// Helper class for handling async operations in tests
class AwaitHelper {

    /// Waits for a notification to be posted
    /// - Parameters:
    ///   - name: The notification name to wait for
    ///   - timeout: Maximum time to wait in seconds (default: 1.0)
    /// - Throws: TestError if notification not received within timeout
    static func waitForNotification(
        _ name: Notification.Name,
        timeout: TimeInterval = 1.0
    ) throws {
        let expectation = XCTestExpectation(description: "Waiting for notification \(name)")

        let observer = NotificationCenter.default.addObserver(
            forName: name,
            object: nil,
            queue: nil
        ) { _ in
            expectation.fulfill()
        }

        let result = XCTWaiter.wait(for: [expectation], timeout: timeout)
        NotificationCenter.default.removeObserver(observer)

        if result == .timedOut {
            throw TestError("Notification '\(name)' not received within \(timeout)s")
        }
    }

    /// Waits for a condition to become true
    /// - Parameters:
    ///   - condition: Closure that returns true when condition is met
    ///   - timeout: Maximum time to wait in seconds (default: 1.0)
    /// - Throws: TestError if condition not met within timeout
    static func waitFor(
        _ condition: @escaping () -> Bool,
        timeout: TimeInterval = 1.0
    ) throws {
        let startTime = Date()

        while Date().timeIntervalSince(startTime) < timeout {
            if condition() {
                return
            }
            Thread.sleep(forTimeInterval: 0.01)
        }

        throw TestError("Condition not met within \(timeout)s")
    }

    /// Waits for an async operation to complete
    /// - Parameter block: The async block to execute
    static func waitForAsync(_ block: @escaping () -> Void) {
        let group = DispatchGroup()

        group.enter()
        DispatchQueue.global().async {
            block()
            group.leave()
        }

        group.wait()
    }

    /// Waits for a specific count of items
    /// - Parameters:
    ///   - count: Expected number of items
    ///   - fetchClosure: Closure that fetches current count
    ///   - timeout: Maximum time to wait in seconds (default: 1.0)
    /// - Throws: TestError if count not reached within timeout
    static func waitForCount(
        _ count: Int,
        fetchClosure: @escaping () -> Int,
        timeout: TimeInterval = 1.0
    ) throws {
        try waitFor({
            return fetchClosure() >= count
        }, timeout: timeout)
    }

    /// Waits for a value to become non-nil
    /// - Parameters:
    ///   - getValue: Closure that returns an optional value
    ///   - timeout: Maximum time to wait in seconds (default: 1.0)
    /// - Returns: The unwrapped non-nil value
    /// - Throws: TestError if value remains nil after timeout
    static func waitForValue<T>(
        _ getValue: @escaping () -> T?,
        timeout: TimeInterval = 1.0
    ) throws -> T {
        let startTime = Date()

        while Date().timeIntervalSince(startTime) < timeout {
            if let value = getValue() {
                return value
            }
            Thread.sleep(forTimeInterval: 0.01)
        }

        throw TestError("Value did not become non-nil within \(timeout)s")
    }
}

/// Custom test error for AwaitHelper failures
struct TestError: Error {
    let message: String

    init(_ message: String) {
        self.message = message
    }
}
