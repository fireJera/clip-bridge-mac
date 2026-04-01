//
//  MockNotificationCenter.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
@testable import ClipBridge

/// Mock implementation of NotificationCenter for testing
class MockNotificationCenter {

    // Track all posted notifications
    private(set) var postedNotifications: [NotificationRecord] = []

    /// Record of a posted notification
    struct NotificationRecord {
        let name: Notification.Name
        let object: Any?
        let userInfo: [AnyHashable: Any]?
        let timestamp: Date
    }

    /// Posts a notification through the real NotificationCenter
    /// - Parameters:
    ///   - name: The notification name
    ///   - object: The object sending the notification (optional)
    ///   - userInfo: Information dictionary (optional)
    func post(
        name: Notification.Name,
        object: Any? = nil,
        userInfo: [AnyHashable: Any]? = nil
    ) {
        let record = NotificationRecord(
            name: name,
            object: object,
            userInfo: userInfo,
            timestamp: Date()
        )
        postedNotifications.append(record)

        // Also post to real notification center so observers work
        NotificationCenter.default.post(name: name, object: object, userInfo: userInfo)
    }

    /// Adds an observer and returns the observer object
    /// - Parameters:
    ///   - name: The notification name to observe
    ///   - object: The object to observe (optional)
    ///   - queue: The operation queue (optional)
    ///   - block: The block to execute when notification is posted
    /// - Returns: An observer object that can be used to remove the observation
    func addObserver(
        forName name: Notification.Name,
        object: Any? = nil,
        queue: OperationQueue? = nil,
        using block: @escaping (Notification) -> Void
    ) -> NSObjectProtocol {
        return NotificationCenter.default.addObserver(
            forName: name,
            object: object,
            queue: queue,
            using: block
        )
    }

    /// Removes an observer
    /// - Parameter observer: The observer object to remove
    func removeObserver(_ observer: NSObjectProtocol) {
        NotificationCenter.default.removeObserver(observer)
    }

    /// Returns the count of notifications posted with a given name
    /// - Parameter name: The notification name to count
    /// - Returns: Number of notifications posted
    func notificationCount(forName name: Notification.Name) -> Int {
        return postedNotifications.filter { $0.name == name }.count
    }

    /// Returns the most recent notification posted with a given name
    /// - Parameter name: The notification name
    /// - Returns: The most recent NotificationRecord or nil
    func mostRecentNotification(forName name: Notification.Name) -> NotificationRecord? {
        let notifications = postedNotifications.filter { $0.name == name }
        return notifications.last
    }

    /// Clears all notification history
    func clearHistory() {
        postedNotifications.removeAll()
    }

    /// Checks if a notification with the given name was posted
    /// - Parameter name: The notification name
    /// - Returns: true if notification was posted at least once
    func wasNotificationPosted(_ name: Notification.Name) -> Bool {
        return postedNotifications.contains { $0.name == name }
    }
}
