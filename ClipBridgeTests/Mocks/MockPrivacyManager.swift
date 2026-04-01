//
//  MockPrivacyManager.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
@testable import ClipBridge

/// Mock implementation of PrivacyManager for testing
class MockPrivacyManager {

    // Trackable state
    var privacyModeEnabled = false
    var excludedApps: Set<String> = []
    var sensitiveKeywords: Set<String> = []

    // Simulate export success/failure
    var exportShouldSucceed = true

    // Track method calls
    var monitorCallCount = 0
    var toggleCallCount = 0

    // MARK: - Privacy Mode

    func togglePrivacyMode() {
        toggleCallCount += 1
        privacyModeEnabled.toggle()
    }

    func shouldMonitor(content: String, sourceApp: String) -> Bool {
        monitorCallCount += 1

        // Check privacy mode
        if privacyModeEnabled {
            return false
        }

        // Check excluded apps
        if excludedApps.contains(sourceApp) {
            return false
        }

        // Check sensitive keywords
        for keyword in sensitiveKeywords {
            if content.localizedCaseInsensitiveContains(keyword) {
                return false
            }
        }

        return true
    }

    // MARK: - Excluded Apps

    func addExcludedApp(_ appName: String) {
        excludedApps.insert(appName)
    }

    func removeExcludedApp(_ appName: String) {
        excludedApps.remove(appName)
    }

    // MARK: - Sensitive Keywords

    func addSensitiveKeyword(_ keyword: String) {
        sensitiveKeywords.insert(keyword)
    }

    func removeSensitiveKeyword(_ keyword: String) {
        sensitiveKeywords.remove(keyword)
    }

    // MARK: - Data Export

    func exportToJSON() -> URL? {
        if exportShouldSucceed {
            // Return a fake URL for testing
            return URL(fileURLWithPath: "/tmp/test_export.json")
        }
        return nil
    }

    func exportToCSV() -> URL? {
        if exportShouldSucceed {
            // Return a fake URL for testing
            return URL(fileURLWithPath: "/tmp/test_export.csv")
        }
        return nil
    }

    // MARK: - Bulk Clear

    func clearAllHistoryWithConfirmation() async throws -> ClearResult {
        // Return a mock result
        return ClearResult(deletedCount: 5, preservedCount: 3)
    }

    // MARK: - Test Helpers

    /// Resets the mock to initial state
    func reset() {
        privacyModeEnabled = false
        excludedApps.removeAll()
        sensitiveKeywords.removeAll()
        monitorCallCount = 0
        toggleCallCount = 0
        exportShouldSucceed = true
    }
}
