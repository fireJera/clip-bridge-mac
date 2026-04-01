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
    private weak var delegate: ClipboardMonitorDelegate?

    init(delegate: ClipboardMonitorDelegate? = nil) {
        self.delegate = delegate
        // Register for application lifecycle notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillTerminate),
            name: NSApplication.willTerminateNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillResignActive),
            name: NSApplication.willResignActiveNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidBecomeActive),
            name: NSApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func startMonitoring() {
        lastChangeCount = pasteboard.changeCount
        timer = Timer(timeInterval: monitoringInterval, target: self, selector: #selector(checkForChangesTimer), userInfo: nil, repeats: true)
        RunLoop.main.add(timer!, forMode: .common)
        NSLog("[ClipBridge] ✓ Clipboard monitoring started")
    }

    @objc private func applicationWillTerminate(_ notification: Notification) {
        NSLog("[ClipBridge] Application will terminate - stopping clipboard monitoring")
        stopMonitoring()
        // Save any pending state
        DatabaseService.shared.close()
    }

    @objc private func applicationWillResignActive(_ notification: Notification) {
        NSLog("[ClipBridge] Application will resign active")
        // Continue monitoring in background
    }

    @objc private func applicationDidBecomeActive(_ notification: Notification) {
        NSLog("[ClipBridge] Application became active")
        // Optionally refresh clipboard state
        lastChangeCount = pasteboard.changeCount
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
        let sourceApp = ContentHelper.getCurrentAppName()

        // Notify delegate if set
        delegate?.clipboardDidChange(content, sourceApp: sourceApp)

        // 10.2 Check if app is excluded
        if PrivacyManager.shared.isAppExcluded(sourceApp) {
            NSLog("[ClipBridge] ⚠️ Excluded app: \(sourceApp)")
            return
        }

        // 10.4, 10.5, 10.6 Check privacy mode and sensitive content
        if PrivacyManager.shared.shouldFilterContent(content) {
            NSLog("[ClipBridge] ⚠️ Content filtered by privacy settings")
            return
        }

        // Check size limit (10MB)
        if ContentHelper.isContentTooLarge(content) {
            NSLog("[ClipBridge] ⚠️ Content too large, skipping")
            return
        }

        let hash = ContentHelper.generateHash(for: content)
        let contentType = ContentHelper.detectContentType(for: content)
        let preview = ContentHelper.generateOptimizedPreview(for: content)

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

            // Post notification to update UI
            NotificationCenter.default.post(name: Notification.Name("ClipboardItemsDidChange"), object: nil)
        }

        _ = DatabaseService.shared.deleteOldItems(keepingMaxItems: 500)
    }

    private func handleNewImage(_ imageData: Data) {
        let sourceApp = ContentHelper.getCurrentAppName()

        // 10.2 Check if app is excluded
        if PrivacyManager.shared.isAppExcluded(sourceApp) {
            NSLog("[ClipBridge] ⚠️ Excluded app: \(sourceApp)")
            return
        }

        // 10.6 Check privacy mode
        if PrivacyManager.shared.privacyModeEnabled {
            NSLog("[ClipBridge] ⚠️ Privacy mode enabled")
            return
        }

        // Check size limit (10MB)
        if ContentHelper.isImageTooLarge(imageData) {
            NSLog("[ClipBridge] ⚠️ Image too large, skipping")
            return
        }

        // Compress if needed (>1MB)
        let processedImageData = ContentHelper.compressImageIfNeeded(imageData)

        guard let finalImageData = processedImageData else {
            NSLog("[ClipBridge] ⚠️ Image compression failed, skipping")
            return
        }

        let base64String = finalImageData.base64EncodedString()
        let hash = ContentHelper.generateHash(for: base64String)
        let preview = "Image (\(finalImageData.count) bytes)"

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

            // Post notification to update UI
            NotificationCenter.default.post(name: Notification.Name("ClipboardItemsDidChange"), object: nil)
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
