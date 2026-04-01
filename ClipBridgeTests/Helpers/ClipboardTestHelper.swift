//
//  ClipboardTestHelper.swift
//  ClipBridgeTests
//
//  Created by TDD on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import XCTest
import AppKit
@testable import ClipBridge

/// Helper class for simulating clipboard operations in tests
class ClipboardTestHelper {

    /// Simulates a clipboard content change
    /// - Parameter content: The new clipboard content
    static func simulateClipboardChange(to content: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(content, forType: .string)

        // Allow time for the clipboard monitor to detect the change
        Thread.sleep(forTimeInterval: 0.1)
    }

    /// Simulates a clipboard image change
    /// - Parameter image: The NSImage to set as clipboard content
    static func simulateClipboardImageChange(to image: NSImage) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        // Set the image to clipboard
        pasteboard.setData(image.tiffRepresentation, forType: .tiff)

        // Allow time for the clipboard monitor to detect the change
        Thread.sleep(forTimeInterval: 0.1)
    }

    /// Clears the clipboard
    static func clearClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
    }

    /// Waits for a clipboard change to occur (for async testing)
    /// - Parameter timeout: Maximum time to wait in seconds (default: 1.0)
    /// - Returns: true if content changed within timeout
    static func waitForChange(timeout: TimeInterval = 1.0) -> Bool {
        let pasteboard = NSPasteboard.general
        let startTime = Date()

        while Date().timeIntervalSince(startTime) < timeout {
            if let currentContent = pasteboard.string(forType: .string) {
                // Check if content exists (non-empty)
                if !currentContent.isEmpty {
                    return true
                }
            }
            Thread.sleep(forTimeInterval: 0.05)
        }

        return false
    }

    /// Gets the current clipboard content
    /// - Returns: Current string content or empty string if not available
    static func getCurrentContent() -> String {
        let pasteboard = NSPasteboard.general
        return pasteboard.string(forType: .string) ?? ""
    }

    /// Simulates copying multiple items in sequence
    /// - Parameter contents: Array of content strings to copy sequentially
    static func simulateMultipleCopies(contents: [String]) {
        for content in contents {
            simulateClipboardChange(to: content)
            // Small delay between copies to simulate real usage
            Thread.sleep(forTimeInterval: 0.05)
        }
    }
}
