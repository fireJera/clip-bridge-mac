//
//  PrivacyManager.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-31.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
import Cocoa
import Combine

// MARK: - Clear Result
/// Result of a bulk clear operation
struct ClearResult {
    let deletedCount: Int
    let preservedCount: Int
}

// MARK: - Privacy Manager
class PrivacyManager: ObservableObject {
    static let shared = PrivacyManager()

    // MARK: - 10.1 Properties
    private let userDefaults = UserDefaults.standard
    private let excludedAppsKey = "excludedApps"
    private let sensitiveKeywordsKey = "sensitiveKeywords"
    private let privacyModeEnabledKey = "privacyModeEnabled"

    // MARK: - Published Properties
    @Published var privacyModeEnabled: Bool {
        didSet {
            userDefaults.set(privacyModeEnabled, forKey: privacyModeEnabledKey)
            notifyPrivacyModeChange()
        }
    }

    @Published var excludedApps: Set<String> {
        didSet {
            userDefaults.set(Array(excludedApps), forKey: excludedAppsKey)
        }
    }

    @Published var sensitiveKeywords: [String] {
        didSet {
            userDefaults.set(sensitiveKeywords, forKey: sensitiveKeywordsKey)
        }
    }

    // MARK: - 10.3 Default Excluded Apps (Password Managers)
    private let defaultExcludedApps = [
        "1Password 7",
        "1Password",
        "Bitwarden",
        "LastPass",
        "Dashlane",
        "Keychain Access",
        "Secrets",
        "Enpass",
        "Keeper",
        "RoboForm"
    ]

    // MARK: - 10.10 First Launch Notification
    private let hasShownFirstLaunchAlertKey = "hasShownPrivacyFirstLaunchAlert"

    private init() {
        // Load saved settings
        self.privacyModeEnabled = userDefaults.bool(forKey: privacyModeEnabledKey)

        if let savedApps = userDefaults.array(forKey: excludedAppsKey) as? [String] {
            self.excludedApps = Set(savedApps)
        } else {
            // First launch - use defaults
            self.excludedApps = Set(defaultExcludedApps)
        }

        if let savedKeywords = userDefaults.stringArray(forKey: sensitiveKeywordsKey) {
            self.sensitiveKeywords = savedKeywords
        } else {
            // Default sensitive keywords
            self.sensitiveKeywords = [
                "password", "passwd", "pwd",
                "token", "api_key", "apikey", "secret",
                "ssn", "credit card", "cvv",
                "pin", "authorization", "bearer"
            ]
        }
    }

    // MARK: - 10.2 Exclude Apps Management
    func isAppExcluded(_ appName: String) -> Bool {
        return excludedApps.contains(appName)
    }

    func addExcludedApp(_ appName: String) {
        excludedApps.insert(appName)
        NSLog("[ClipBridge] Added to excluded apps: \(appName)")
    }

    func removeExcludedApp(_ appName: String) {
        excludedApps.remove(appName)
        NSLog("[ClipBridge] Removed from excluded apps: \(appName)")
    }

    func getAllExcludedApps() -> [String] {
        return Array(excludedApps).sorted()
    }

    // MARK: - 10.4 & 10.5 Sensitive Content Detection
    func shouldFilterContent(_ content: String) -> Bool {
        // Check if privacy mode is enabled
        if privacyModeEnabled {
            return true
        }

        // Check for sensitive keywords
        return containsSensitiveKeywords(content)
    }

    func containsSensitiveKeywords(_ content: String) -> Bool {
        let lowercased = content.lowercased()

        for keyword in sensitiveKeywords {
            if lowercased.contains(keyword.lowercased()) {
                NSLog("[ClipBridge] Blocked sensitive content containing: \(keyword)")
                return true
            }
        }

        return false
    }

    // MARK: - 10.6 Privacy Mode Toggle
    func togglePrivacyMode() {
        privacyModeEnabled.toggle()
        NSLog("[ClipBridge] Privacy mode: \(privacyModeEnabled ? "enabled" : "disabled")")
    }

    func setPrivacyMode(_ enabled: Bool) {
        privacyModeEnabled = enabled
    }

    private func notifyPrivacyModeChange() {
        let notification = Notification.Name("PrivacyModeChanged")
        NotificationCenter.default.post(name: notification, object: privacyModeEnabled)
    }

    // MARK: - 10.7 Manual Clear History

    /// Legacy method - maintained for backward compatibility
    /// Now uses the new deleteAllUnpinnedItems implementation
    func clearAllHistory(excludingPinned: Bool = true) -> Int {
        if excludingPinned {
            return DatabaseService.shared.deleteAllUnpinnedItems()
        } else {
            // Clear all including pinned (fallback to original logic)
            let items = DatabaseService.shared.fetchItems(limit: 1000)
            let ids = items.map { $0.id }
            let deleted = DatabaseService.shared.deleteItems(ids: ids)
            NSLog("[ClipBridge] Cleared \(deleted) items from history (including pinned)")
            return deleted
        }
    }

    /// Async bulk clear with enhanced confirmation workflow
    /// Runs deletion on background queue to prevent UI blocking
    /// Returns ClearResult with deleted and preserved counts
    func clearAllHistoryWithConfirmation() async throws -> ClearResult {
        // Use Swift's async/await with background queue for non-blocking operation
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                // Get counts before deletion
                let allItems = DatabaseService.shared.fetchItems(limit: 10000)
                let pinnedCount = allItems.filter { $0.isPinned }.count

                // Perform deletion
                let deletedCount = DatabaseService.shared.deleteAllUnpinnedItems()

                let result = ClearResult(deletedCount: deletedCount, preservedCount: pinnedCount)
                continuation.resume(returning: result)
            }
        }
    }

    func clearHistoryBefore(date: Date) -> Int {
        return DatabaseService.shared.deleteItemsBefore(date: date)
    }

    // MARK: - 10.8 Data Export
    func exportToJSON() -> URL? {
        let items = DatabaseService.shared.fetchItems(limit: 10000)

        let exportData: [[String: Any]] = items.map { item in
            return [
                "id": item.id.uuidString,
                "contentType": item.contentType.rawValue,
                "content": item.content,
                "preview": item.preview,
                "sourceApp": item.sourceApp,
                "createdAt": item.createdAt.timeIntervalSince1970,
                "isPinned": item.isPinned,
                "hash": item.hash
            ]
        }

        do {
            let jsonData = try JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted)

            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd_HHmmss"
            let filename = "ClipBridge_Export_\(dateFormatter.string(from: Date())).json"

            let tempDir = FileManager.default.temporaryDirectory
            let fileURL = tempDir.appendingPathComponent(filename)

            try jsonData.write(to: fileURL)
            NSLog("[ClipBridge] Exported \(items.count) items to JSON")

            return fileURL
        } catch {
            NSLog("[ClipBridge] Failed to export: \(error)")
            return nil
        }
    }

    func exportToCSV() -> URL? {
        let items = DatabaseService.shared.fetchItems(limit: 10000)

        var csvContent = "ID,Content Type,Preview,Source App,Created At,Is Pinned\n"

        for item in items {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

            let preview = item.preview
                .replacingOccurrences(of: "\"", with: "\"\"")
                .replacingOccurrences(of: "\n", with: " ")

            let line = "\"\(item.id.uuidString)\",\"\(item.contentType.rawValue)\",\"\(preview)\",\"\(item.sourceApp)\",\"\(dateFormatter.string(from: item.createdAt))\",\"\(item.isPinned)\"\n"
            csvContent += line
        }

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HHmmss"
        let filename = "ClipBridge_Export_\(dateFormatter.string(from: Date())).csv"

        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(filename)

        do {
            try csvContent.write(to: fileURL, atomically: true, encoding: .utf8)
            NSLog("[ClipBridge] Exported \(items.count) items to CSV")
            return fileURL
        } catch {
            NSLog("[ClipBridge] Failed to export: \(error)")
            return nil
        }
    }

    // MARK: - 10.9 Delete All Data
    func deleteAllData() -> Int {
        let items = DatabaseService.shared.fetchItems(limit: 100000)
        let ids = items.map { $0.id }
        return DatabaseService.shared.deleteItems(ids: ids)
    }

    func deleteAllDataWithConfirmation() -> Bool {
        let alert = NSAlert()
        alert.messageText = "Delete All Data?"
        alert.informativeText = "This will permanently delete all clipboard history, including pinned items. This action cannot be undone."
        alert.alertStyle = .critical
        alert.addButton(withTitle: "Delete All")
        alert.addButton(withTitle: "Cancel")

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            let deleted = deleteAllData()
            NSLog("[ClipBridge] Deleted all data: \(deleted) items")
            return true
        }

        return false
    }

    // MARK: - 10.10 First Launch Alert
    func shouldShowFirstLaunchAlert() -> Bool {
        return !userDefaults.bool(forKey: hasShownFirstLaunchAlertKey)
    }

    // MARK: - Accessibility Permission Check
    func checkAccessibilityPermission() -> Bool {
        return AXIsProcessTrusted()
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)

        NSLog("[ClipBridge] Prompted for accessibility permission")
    }

    func showAccessibilityPermissionRequiredAlert() {
        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = """
        ClipBridge needs accessibility permission to use global shortcuts (⌘⇧V, etc.).

        Please grant permission in:
        System Settings > Privacy & Security > Accessibility

        Click "Open System Settings" to continue.
        """
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Cancel")

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            // Open System Settings to Accessibility pane
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    func markFirstLaunchAlertShown() {
        userDefaults.set(true, forKey: hasShownFirstLaunchAlertKey)
    }

    func showFirstLaunchPrivacyAlert() {
        guard shouldShowFirstLaunchAlert() else { return }

        let alert = NSAlert()
        alert.messageText = "Welcome to ClipBridge!"
        alert.informativeText = """
        ClipBridge monitors your clipboard to help you access your copy history.

        Privacy Features:
        • Excluded password managers by default
        • Filters sensitive content
        • Privacy mode to pause monitoring
        • All data stored locally on your Mac

        You can adjust these settings in Preferences.
        """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Got it")
        alert.addButton(withTitle: "Open Preferences")

        let response = alert.runModal()

        markFirstLaunchAlertShown()

        if response == .alertSecondButtonReturn {
            // Open preferences
            NotificationCenter.default.post(name: Notification.Name("OpenPreferences"), object: nil)
        }
    }

    // MARK: - Statistics
    func getPrivacyStats() -> (excludedApps: Int, sensitiveKeywords: Int, privacyMode: Bool) {
        return (
            excludedApps: excludedApps.count,
            sensitiveKeywords: sensitiveKeywords.count,
            privacyMode: privacyModeEnabled
        )
    }
}
