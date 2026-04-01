//
//  Localization+Extensions.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

/// Helper extension to easily access localized strings in SwiftUI
extension Text {
    /// Initialize Text with a localized string key
    init(localized key: String) {
        self.init(LocalizationManager.shared.localizedString(key))
    }
}

/// Helper for formatting localized strings with arguments
func localizedString(_ key: String, _ args: CVarArg...) -> String {
    let string = LocalizationManager.shared.localizedString(key)
    return String(format: string, arguments: args)
}
