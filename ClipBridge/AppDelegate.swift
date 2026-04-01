//
//  AppDelegate.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Cocoa
import SwiftUI
import os.log

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    var mainWindow: NSWindow?
    var settingsWindow: NSWindow?
    var clipboardMonitor: ClipboardMonitor?
    private let logger = OSLog(subsystem: "com.clipbridge.app", category: "ClipboardMonitor")
    private var mainWindowLastShownTime: Date?

    override init() {
        super.init()
        print("[ClipBridge] AppDelegate initializing...")
    }

    private func log(_ message: String) {
        os_log("%{public}@", log: logger, type: .info, message)
        print("[ClipBridge] \(message)")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        log("ClipBridge starting...")

        // Initialize localization manager first (before any UI)
        _ = LocalizationManager.shared
        log("Localization initialized: \(LocalizationManager.shared.currentLanguage.nativeName)")

        // Set app to run as menu bar app (no dock icon)
        NSApp.setActivationPolicy(.accessory)
        log("Activation policy set to accessory")

        // 1. 初始化状态栏对象
        // 使用固定的 24 像素宽度 (略大于 squareLength)，这是防止多屏幕偏移最有效的方法
        statusItem = NSStatusBar.system.statusItem(withLength: 24.0)
        
        if let button = statusItem?.button {
            if let iconImage = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "ClipBridge") {
                iconImage.isTemplate = true
                button.image = iconImage
                // 禁止图标任何自动拉伸，强制保持居中
                button.imageScaling = .scaleProportionallyDown
                button.imagePosition = .imageOnly
            }
            button.action = #selector(statusBarButtonClicked)
            button.target = self
        }

        // 2. 初始化剪贴板监控
        clipboardMonitor = ClipboardMonitor()
        clipboardMonitor?.startMonitoring()
        log("Clipboard monitor started")

        // 3. 配置弹窗 (Popover)
        let contentView = MenuBarView()
        popover = NSPopover()
        popover?.contentSize = NSSize(width: 350, height: 450)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(rootView: contentView)

        // 4. Setup global shortcuts
        setupGlobalShortcuts()

        // 5. Show privacy first launch alert if needed
        PrivacyManager.shared.showFirstLaunchPrivacyAlert()

        // 6. Setup notification observers for opening windows
        setupNotificationObservers()

        log("Popover configured")
    }

    // MARK: - Notification Observers
    private func setupNotificationObservers() {
        // Open main window notification
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(openMainWindowNotification),
            name: Notification.Name("OpenMainWindow"),
            object: nil
        )

        // Open preferences notification
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(openPreferencesNotification),
            name: Notification.Name("OpenPreferences"),
            object: nil
        )
    }

    @objc private func openMainWindowNotification() {
        // Always show/bring to front the main window (not toggle)
        log("=== openMainWindowNotification called ===")

        if let window = mainWindow {
            log("Main window exists, forcing to show")

            // Activate app first
            NSApp.setActivationPolicy(.regular)
            NSApp.activate(ignoringOtherApps: true)

            // Force window to show and be key window
            window.setIsVisible(true)
            window.makeKeyAndOrderFront(nil)
            window.orderFrontRegardless()
            window.level = .floating

            // Reset level after a delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                window.level = .normal
            }

            mainWindowLastShownTime = Date()
            log("Main window forced to show from status bar")
        } else {
            log("Main window doesn't exist, creating new window")
            showMainWindow()
        }
    }

    @objc private func openPreferencesNotification() {
        openPreferences()
    }

    // MARK: - Global Shortcuts Setup
    private func setupGlobalShortcuts() {
        // Check accessibility permission first
        let hasPermission = PrivacyManager.shared.checkAccessibilityPermission()

        if !hasPermission {
            log("⚠️ Accessibility permission not granted")
            log("Global shortcuts won't work without accessibility permission")

            // Show permission dialog (only once)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                PrivacyManager.shared.showAccessibilityPermissionRequiredAlert()
            }
        }

        let shortcutManager = GlobalShortcutManager.shared

        // Show/hide main window (9.2)
        shortcutManager.onShowHideToggle = { [weak self] in
            self?.toggleMainWindow()
        }

        // Quick paste (9.3)
        shortcutManager.onQuickPaste = { [weak self] index in
            self?.quickPasteItem(at: index)
        }

        // Number key shortcuts (9.4)
        shortcutManager.onNumberKeyPressed = { [weak self] index in
            self?.quickPasteItem(at: index)
        }

        // Clear history (9.5)
        shortcutManager.onClearHistory = { [weak self] in
            self?.clearAllHistory()
        }

        // Privacy mode toggle (9.6)
        shortcutManager.onPrivacyModeToggle = { [weak self] in
            self?.togglePrivacyMode()
        }

        shortcutManager.registerAllShortcuts()
        log("Global shortcuts registered")
    }

    // MARK: - Shortcut Actions
    @objc func toggleMainWindow() {
        if let window = mainWindow {
            if window.isVisible {
                window.orderOut(nil)
                log("Main window hidden")
            } else {
                // Activate app BEFORE showing window
                NSApp.setActivationPolicy(.regular)
                NSApp.activate(ignoringOtherApps: true)
                window.makeKeyAndOrderFront(nil)

                DispatchQueue.main.async {
                    NSApp.activate(ignoringOtherApps: true)
                }

                log("Main window shown with menu")
            }
        } else {
            showMainWindow()
        }
    }

    private func showMainWindow() {
        // Activate app BEFORE creating window to show menu
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        let mainWindowView = MainWindowView()
        let hostingController = NSHostingController(rootView: mainWindowView)

        // Create a larger window (1200x800) and center it on screen
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1200, height: 800),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "ClipBridge"
        window.contentViewController = hostingController

        // Center the window on the main screen
        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            window.setFrame(
                NSRect(
                    x: screenFrame.origin.x + (screenFrame.width - 1200) / 2,
                    y: screenFrame.origin.y + (screenFrame.height - 800) / 2,
                    width: 1200,
                    height: 800
                ),
                display: true
            )
        }

        // Show window and force activation
        window.makeKeyAndOrderFront(nil)

        // Additional activation attempt
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            if let app = NSRunningApplication.runningApplications(withBundleIdentifier: "com.clipbridge.app").first {
                app.activate(options: [.activateAllWindows])
            }
        }

        // 8.10 Hide on deactivate (click outside)
        window.delegate = self

        mainWindow = window
        log("Main window created with menu")
    }

    private func openPreferences() {
        if let window = settingsWindow {
            NSApp.setActivationPolicy(.regular)
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            log("Settings window shown")
        } else {
            let settingsView = SettingsView()
            let hostingController = NSHostingController(rootView: settingsView)

            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 650, height: 450),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "ClipBridge Preferences"
            window.contentViewController = hostingController
            window.center()

            NSApp.setActivationPolicy(.regular)
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)

            settingsWindow = window
            log("Settings window created")
        }
    }

    // Helper to bring window to front
    private func bringToFront(_ window: NSWindow) {
        // Activate the application to bring it to front
        NSApplication.shared.activate(ignoringOtherApps: true)

        // Set window level to floating to ensure it's on top
        window.level = .floating

        // Make key and order front
        window.makeKeyAndOrderFront(nil)

        // Small delay to ensure window is fully displayed
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            window.level = .normal
        }
    }

    private func quickPasteItem(at index: Int?) {
        let items = DatabaseService.shared.fetchItems(limit: 9)

        if let index = index, index <= items.count {
            let item = items[index - 1]
            pasteItem(item)
        } else if let firstItem = items.first {
            pasteItem(firstItem)
        }
    }

    private func pasteItem(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        log("Quick pasted: \(item.preview)")

        // Optionally simulate Cmd+V to paste
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let source = CGEventSource(stateID: .combinedSessionState)
            let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true)
            let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)

            keyDown?.flags = .maskCommand
            keyUp?.flags = .maskCommand

            keyDown?.post(tap: .cgSessionEventTap)
            keyUp?.post(tap: .cgSessionEventTap)
        }
    }

    private func clearAllHistory() {
        // Show main window first, then trigger bulk clear confirmation flow
        showMainWindow()

        // Post notification to trigger bulk clear confirmation in main window
        // The WelcomePanel will handle the two-step confirmation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            NotificationCenter.default.post(name: Notification.Name("TriggerBulkClear"), object: nil)
        }
    }

    private func togglePrivacyMode() {
        PrivacyManager.shared.togglePrivacyMode()
    }

    // MARK: - Menu Actions
    @objc func showPreferences() {
        openPreferences()
    }

    @objc func openMainWindowFromMenu() {
        log("=== openMainWindowFromMenu called ===")

        // Always show/bring to front the main window
        if let window = mainWindow {
            log("Main window exists, isVisible: \(window.isVisible)")

            // Activate app first
            NSApp.setActivationPolicy(.regular)
            NSApp.activate(ignoringOtherApps: true)

            // Force window to show and be key window
            window.setIsVisible(true)
            window.makeKeyAndOrderFront(nil)
            window.orderFrontRegardless()
            window.level = .floating

            // Reset level after a delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                window.level = .normal
            }

            mainWindowLastShownTime = Date()
            log("Main window forced to show")
        } else {
            log("Main window doesn't exist, creating new window")
            showMainWindow()
        }
    }

    @objc func togglePrivacyModeFromMenu() {
        PrivacyManager.shared.togglePrivacyMode()
        log("Privacy mode toggled from menu")
    }

    @objc func clearHistoryFromMenu() {
        let itemCount = DatabaseService.shared.fetchItems(limit: 1).count

        if itemCount == 0 {
            let alert = NSAlert()
            alert.messageText = "No History to Clear"
            alert.informativeText = "There are no clipboard items to delete."
            alert.alertStyle = .informational
            alert.addButton(withTitle: "OK")
            alert.runModal()
            return
        }

        let alert = NSAlert()
        alert.messageText = "Clear All Clipboard History?"
        alert.informativeText = "This will delete all unpinned clipboard items. This action cannot be undone."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Cancel")
        alert.addButton(withTitle: "Clear")

        let response = alert.runModal()
        if response == .alertSecondButtonReturn {
            let deletedCount = DatabaseService.shared.deleteAllUnpinnedItems()
            log("Cleared \(deletedCount) items from menu")
        }
    }

    @objc func showShortcutsHelp() {
        // Show shortcuts help sheet
        let alert = NSAlert()
        alert.messageText = "Keyboard Shortcuts"
        alert.informativeText = """
        ⌘⇧V - Show/Hide Main Window
        ⌘⇧C - Quick Paste Latest
        ⌘⇧1-9 - Quick Paste Item 1-9
        ⌘⇧K - Clear History
        ⌘⇧P - Toggle Privacy Mode
        ⌘W - Close Window
        ⌘Q - Quit ClipBridge
        """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc func statusBarButtonClicked() {
        if let popover = popover {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                if let button = statusItem?.button {
                    popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                }
            }
        }
    }
}

// MARK: - NSWindowDelegate
extension AppDelegate: NSWindowDelegate {
    func windowDidResignKey(_ notification: Notification) {
        // Don't auto-hide window when it loses focus
        // User can manually close with Cmd+W or close button
        log("Main window lost focus (not auto-hiding)")
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        // Handle Cmd+W or close button - just hide, don't close
        log("Main window close requested")
        if sender == mainWindow {
            sender.orderOut(nil)
            log("Main window hidden (not closed)")
            return false // Prevent actual close
        }
        return true // Allow other windows to close
    }
}

// MARK: - Application Termination
extension AppDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        // Cmd+Q or Quit menu item
        log("Application termination requested")

        // Show confirmation if there's unsaved work (clipboard history)
        let itemCount = DatabaseService.shared.fetchItems(limit: 1).count

        if itemCount > 0 {
            let alert = NSAlert()
            alert.messageText = "Quit ClipBridge?"
            alert.informativeText = "Your clipboard history will be saved and available next time."
            alert.alertStyle = .informational
            alert.addButton(withTitle: "Quit")
            alert.addButton(withTitle: "Cancel")

            let response = alert.runModal()
            return response == .alertFirstButtonReturn ? .terminateNow : .terminateCancel
        }

        return .terminateNow
    }

    func applicationWillTerminate(_ notification: Notification) {
        log("Application will terminate")
        // Clean up resources
        clipboardMonitor?.stopMonitoring()
        DatabaseService.shared.close()
        GlobalShortcutManager.shared.unregisterAllShortcuts()
    }
}
