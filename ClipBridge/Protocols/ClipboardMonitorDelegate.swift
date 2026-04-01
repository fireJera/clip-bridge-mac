//
//  ClipboardMonitorDelegate.swift
//  ClipBridge
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

/// Protocol for clipboard monitoring delegate
protocol ClipboardMonitorDelegate: AnyObject {

    /// Called when clipboard content changes
    /// - Parameters:
    ///   - content: The new clipboard content
    ///   - sourceApp: The application where the copy originated
    func clipboardDidChange(_ content: String, sourceApp: String)
}
