//
//  Translation Template for ClipBridge
//  Copy this file and replace the translations with your language
//
//  INSTRUCTIONS:
//  1. Copy this file to a new file named after your language (e.g., French.swift)
//  2. Replace all placeholder text with actual translations
//  3. Follow the naming convention: use your language code (e.g., "fr")
//  4. Add your language to the AppLanguage enum in LocalizationManager.swift
//  5. Add your language dictionary to LocalizationData.swift
//

import Foundation

/// Translation template for a new language
/// Replace the values in this dictionary with your translations
enum YourLanguageTranslations {
    static let strings: [String: String] = [
        // MARK: - Common
        "common.ok": "OK",  // Button text for confirming
        "common.cancel": "Cancel",  // Button text for canceling
        "common.delete": "Delete",  // Button text for deleting
        "common.copy": "Copy",  // Button text for copying
        "common.pin": "Pin",  // Button text for pinning an item
        "common.unpin": "Unpin",  // Button text for unpinning an item
        "common.refresh": "Refresh",  // Button text for refreshing
        "common.close": "Close",  // Button text for closing
        "common.continue": "Continue",  // Button text for continuing
        "common.button.save": "Save",  // Button text for saving
        "common.button.done": "Done",  // Button text for done

        // MARK: - App Name
        "app.name": "ClipBridge",  // App name (keep as is or transliterate)
        "app.tagline": "Clipboard History Manager",  // App tagline/description

        // MARK: - Restart
        "restart.title": "Application Restart Required",  // Alert title when restart needed
        "restart.message": "The language change will take effect after restarting the application. Restart now?",  // Restart message
        "restart.now": "Restart Now",  // Button to restart immediately
        "restart.later": "Later",  // Button to restart later

        // MARK: - Menu Bar
        "menu.search.placeholder": "Search...",  // Placeholder text in menu bar search
        "menu.empty.title": "No clipboard history yet",  // Empty state message
        "menu.privacy.enabled": "Privacy mode is enabled",  // Privacy mode enabled message
        "menu.privacy.disable": "Disable privacy mode",  // Privacy mode disable button
        "menu.privacy.enable": "Enable privacy mode",  // Privacy mode enable button
        "menu.action.openMainWindow": "Open Main Window",  // Menu item text
        "menu.action.refresh": "Refresh",  // Menu item text
        "menu.action.preferences": "Preferences...",  // Menu item text
        "menu.action.checkUpdates": "Check for Updates...",  // Menu item text
        "menu.action.quit": "Quit ClipBridge",  // Menu item text

        // MARK: - Main Window
        "main.search.placeholder": "Search clipboard history...",  // Main window search placeholder
        "main.filter.allTypes": "All Types",  // Filter option for all content types
        "main.filter.allApps": "All Apps",  // Filter option for all apps
        "main.filter.clearFilters": "Clear Filters",  // Button to clear filters
        
        // Content Types
        "main.contentType.text": "Text",  // Content type name
        "main.contentType.image": "Image",  // Content type name
        "main.contentType.url": "URL",  // Content type name
        "main.contentType.email": "Email",  // Content type name
        "main.contentType.file": "File",  // Content type name
        
        "main.button.clearAll": "Clear All",  // Button text to clear all
        "main.button.clearAll.help": "Clear all clipboard history (except pinned items)",  // Help text
        
        // Empty States
        "main.empty.noHistory": "No clipboard history",  // Empty state title
        "main.empty.noResults": "No results found",  // Empty state title
        "main.empty.getStart": "Copy something to get started",  // Empty state message
        
        // Detail Panel
        "main.detail.title": "Details",  // Detail panel header
        "main.detail.content": "Content",  // Content label
        "main.detail.source": "Source",  // Source label
        "main.detail.created": "Created",  // Created date label
        "main.detail.status": "Status",  // Status label
        "main.detail.status.pinned": "Pinned",  // Pinned status text
        "main.detail.hash": "Hash",  // Hash label
        "main.detail.loadImageFailed": "Unable to load image",  // Error message
        
        // Welcome Panel
        "main.welcome.statistics": "Statistics",  // Statistics section header
        "main.welcome.totalItems": "Total Items",  // Total items label
        "main.welcome.shortcuts": "Keyboard Shortcuts",  // Shortcuts section header
        
        // Shortcut descriptions
        "main.welcome.shortcut.showHide": "Show/Hide Window",  // Shortcut description
        "main.welcome.shortcut.quickPaste": "Quick Paste Latest",  // Shortcut description
        "main.welcome.shortcut.quickPasteItem": "Quick Paste Item 1-9",  // Shortcut description
        "main.welcome.shortcut.clearHistory": "Clear History",  // Shortcut description
        "main.welcome.shortcut.togglePrivacy": "Toggle Privacy Mode",  // Shortcut description
        
        "main.welcome.tips": "Tips",  // Tips section header
        "main.welcome.tip.clickItem": "Click on any item to view details",  // Tip text
        "main.welcome.tip.pinImportant": "Pin important items to keep them",  // Tip text
        "main.welcome.tip.useClearHistory": "Use Clear History button to clean up",  // Tip text
        "main.welcome.tip.pinnedPreserved": "Pinned items are preserved during clear",  // Tip text
        "main.welcome.tip.rightClickOptions": "Right-click for more options",  // Tip text

        // MARK: - Context Menu
        "context.copy": "Copy",  // Context menu item
        "context.pin": "Pin",  // Context menu item
        "context.unpin": "Unpin",  // Context menu item
        "context.delete": "Delete",  // Context menu item

        // MARK: - Tooltips
        "tooltip.copy": "Copy",  // Tooltip text
        "tooltip.pin": "Pin",  // Tooltip text
        "tooltip.unpin": "Unpin",  // Tooltip text
        "tooltip.delete": "Delete",  // Tooltip text

        // MARK: - Clear History
        "clear.title": "Clear All History?",  // Alert title
        "clear.message": "This will delete all unpinned clipboard items. This action cannot be undone.",  // Alert message
        "clear.confirmSheet.title": "Confirm Deletion",  // Confirmation sheet title
        "clear.confirmSheet.message": "%d items will be deleted, %d pinned items will be preserved.",  // Message with placeholders
        "clear.confirmSheet.instruction": "Type DELETE to confirm you want to clear all history.",  // Instruction text
        "clear.confirmSheet.typeDelete": "Type DELETE",  // TextField placeholder
        "clear.success.title": "Success",  // Success alert title
        "clear.success.message": "Cleared %d items from history.\n%d pinned items preserved.",  // Success message with placeholders
        "clear.error.title": "Error",  // Error alert title
        "clear.error.message": "Failed to clear history. Please try again.",  // Error message

        // MARK: - Settings
        "settings.title": "Preferences",  // Settings window title
        "settings.general": "General",  // General section header
        "settings.language": "Language",  // Language section header
        "settings.language.description": "Choose the display language for the app",  // Language description
        "settings.about": "About",  // About section header
        "settings.about.version": "Version",  // Version label

        // MARK: - Time Ago
        "time.justNow": "Just now",  // Time ago for less than 1 minute
        "time.minutesAgo": "%dm",  // Time ago for minutes (e.g., "5m")
        "time.hoursAgo": "%dh",  // Time ago for hours (e.g., "2h")
        "time.daysAgo": "%dd",  // Time ago for days (e.g., "3d")

        // MARK: - Keyboard Shortcuts
        "shortcut.showHide": "⌘⇧V",  // Shortcut key combination
        "shortcut.quickPaste": "⌘⇧C",  // Shortcut key combination
        "shortcut.quickPasteItem": "⌘⇧1-9",  // Shortcut key combination
        "shortcut.clearHistory": "⌘⇧K",  // Shortcut key combination
        "shortcut.togglePrivacy": "⌘⇧P",  // Shortcut key combination
    ]

    /// Helper to check if all keys are translated
    static func validateTranslation() -> [String] {
        let expectedKeys = Set(LocalizationData.zhHans.keys)  // Use any complete language as reference
        let providedKeys = Set(strings.keys)
        let missingKeys = expectedKeys.subtracting(providedKeys)
        
        if !missingKeys.isEmpty {
            print("⚠️ Missing translations for \(missingKeys.count) keys:")
            for key in missingKeys.sorted() {
                print("  - \(key)")
            }
        } else {
            print("✅ All \(expectedKeys.count) translation keys are present!")
        }
        
        return Array(missingKeys)
    }
}
