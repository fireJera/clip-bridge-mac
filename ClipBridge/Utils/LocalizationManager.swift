//
//  LocalizationManager.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
import SwiftUI
import Combine

/// Supported languages
enum AppLanguage: String, CaseIterable, Identifiable {
    case simplifiedChinese = "zh-Hans"
    case english = "en"
    case traditionalChinese = "zh-Hant"
    case japanese = "ja"

    var id: String { rawValue }

    /// Display name in the language itself
    var nativeName: String {
        switch self {
        case .simplifiedChinese: return "简体中文"
        case .english: return "English"
        case .traditionalChinese: return "繁體中文"
        case .japanese: return "日本語"
        }
    }

    /// Localized name for display in UI
    var localizedName: String {
        switch self {
        case .simplifiedChinese: return "简体中文"
        case .english: return "English"
        case .traditionalChinese: return "繁體中文"
        case .japanese: return "日本語"
        }
    }
}

/// Manages app localization and language switching
class LocalizationManager: ObservableObject {
    /// Shared instance
    static let shared = LocalizationManager()

    /// Current language
    @Published var currentLanguage: AppLanguage

    /// UserDefaults key for language preference
    private let languageKey = "appLanguage"

    /// Notification name for language changes
    static let languageChangedNotification = Notification.Name("LanguageChanged")

    /// Localized strings cache
    private var localizedStrings: [String: String] = [:]

    private init() {
        // Load saved preference or detect system language
        if let savedLanguageCode = UserDefaults.standard.string(forKey: languageKey),
           let savedLanguage = AppLanguage(rawValue: savedLanguageCode) {
            self.currentLanguage = savedLanguage
        } else {
            self.currentLanguage = Self.detectSystemLanguage()
        }

        // Load localized strings
        loadLocalizedStrings()
    }

    /// Detect the appropriate language based on system preferences
    private static func detectSystemLanguage() -> AppLanguage {
        let preferredLanguages = Locale.preferredLanguages

        // Check if any preferred language is supported
        for languageCode in preferredLanguages {
            // Map system language codes to our supported languages
            if languageCode.hasPrefix("zh-Hans") || languageCode == "zh_CN" {
                return .simplifiedChinese
            } else if languageCode.hasPrefix("en") {
                return .english
            } else if languageCode.hasPrefix("zh-Hant") || languageCode == "zh_TW" || languageCode == "zh_HK" {
                return .traditionalChinese
            } else if languageCode.hasPrefix("ja") {
                return .japanese
            }
        }

        // Fallback to simplified Chinese if no match
        return .simplifiedChinese
    }

    /// Load localized strings from the appropriate file
    private func loadLocalizedStrings() {
        localizedStrings = LocalizationData.strings(for: currentLanguage)
    }

    /// Change the app language
    func changeLanguage(to language: AppLanguage) -> Bool {
        guard language != currentLanguage else { return false }

        // Save to UserDefaults
        UserDefaults.standard.set(language.rawValue, forKey: languageKey)

        // Update current language
        currentLanguage = language

        // Reload strings
        loadLocalizedStrings()

        // Apply the language
        applyLanguage(language)

        // Post notification
        NotificationCenter.default.post(name: Self.languageChangedNotification, object: language)

        return true
    }

    /// Apply the language by updating AppleLanguages
    private func applyLanguage(_ language: AppLanguage) {
        UserDefaults.standard.set([language.rawValue], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()
    }

    /// Get localized string for key
    func localizedString(_ key: String) -> String {
        return localizedStrings[key] ?? key
    }

    /// Show restart alert and restart the app
    func showRestartAlertAndRestart() {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = self.localizedString("restart.title")
            alert.informativeText = self.localizedString("restart.message")
            alert.alertStyle = .informational
            alert.addButton(withTitle: self.localizedString("restart.now"))
            alert.addButton(withTitle: self.localizedString("restart.later"))

            let response = alert.runModal()

            if response == .alertFirstButtonReturn {
                self.restartApp()
            }
        }
    }

    /// Restart the application
    func restartApp() {
        let url = URL(fileURLWithPath: Bundle.main.resourcePath!)
        let path = url.deletingLastPathComponent().deletingLastPathComponent().absoluteString
        let task = Process()
        task.launchPath = "/usr/bin/open"
        task.arguments = [path]
        task.launch()

        NSApp.terminate(nil)
    }
}

/// Helper extension for SwiftUI views
extension View {
    /// Localize a string key
    func localize(_ key: String) -> String {
        LocalizationManager.shared.localizedString(key)
    }
}

/// Localization keys - organized by feature
/// Naming convention: <feature>.<component>.<property>
/// Examples:
/// - menu.action.copy
/// - main.search.placeholder
/// - settings.language.title
///
/// When adding new keys, follow this structure for consistency
