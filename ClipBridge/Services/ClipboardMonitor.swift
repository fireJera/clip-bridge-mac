//
//  ClipboardMonitor.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Cocoa
import Foundation

class ClipboardMonitor {
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let pasteboard = NSPasteboard.general
    private var monitoringInterval: TimeInterval = 0.5 // 0.5 seconds

    func startMonitoring() {
        lastChangeCount = pasteboard.changeCount
        timer = Timer(timeInterval: monitoringInterval, target: self, selector: #selector(checkForChangesTimer), userInfo: nil, repeats: true)
        RunLoop.main.add(timer!, forMode: .common)
        NSLog("[ClipBridge] ✓ Clipboard monitoring started")
    }

    @objc private func checkForChangesTimer() {
        checkForChanges()
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func checkForChanges() {
        let currentChangeCount = pasteboard.changeCount

        if currentChangeCount != lastChangeCount {
            lastChangeCount = currentChangeCount

            if let content = pasteboard.string(forType: .string) {
                handleNewContent(content)
                return
            }

            if let imageData = pasteboard.data(forType: .tiff) {
                handleNewImage(imageData)
                return
            }
        }
    }

    private func handleNewContent(_ content: String) {
        // Check for sensitive content
        if ContentHelper.containsSensitiveKeywords(content) {
            return
        }

        let hash = ContentHelper.generateHash(for: content)
        let contentType = ContentHelper.detectContentType(for: content)
        let preview = ContentHelper.generatePreview(for: content, maxLength: 100)
        let sourceApp = ContentHelper.getCurrentAppName()

        let item = ClipboardItem(
            contentType: contentType,
            content: content,
            preview: preview,
            sourceApp: sourceApp,
            isPinned: false,
            hash: hash
        )

        let success = DatabaseService.shared.insertItem(item)

        if success {
            NSLog("[ClipBridge] ✓ Saved: \(preview)")
        }

        _ = DatabaseService.shared.deleteOldItems(keepingMaxItems: 500)
    }

    private func handleNewImage(_ imageData: Data) {
        // Check size limit (10MB)
        if imageData.count > 10_000_000 {
            return
        }

        let base64String = imageData.base64EncodedString()
        let hash = ContentHelper.generateHash(for: base64String)
        let preview = "Image (\(imageData.count) bytes)"
        let sourceApp = ContentHelper.getCurrentAppName()

        let item = ClipboardItem(
            contentType: .image,
            content: base64String,
            preview: preview,
            sourceApp: sourceApp,
            isPinned: false,
            hash: hash
        )

        let success = DatabaseService.shared.insertItem(item)

        if success {
            NSLog("[ClipBridge] ✓ Saved image")
        }

        _ = DatabaseService.shared.deleteOldItems(keepingMaxItems: 500)
    }

    func setMonitoringInterval(_ interval: TimeInterval) {
        monitoringInterval = interval
        if timer != nil {
            stopMonitoring()
            startMonitoring()
        }
    }
}
