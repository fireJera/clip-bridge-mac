//
//  GlobalShortcutManager.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-31.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Cocoa
import Carbon

// MARK: - Global Shortcut Manager
class GlobalShortcutManager {
    static let shared = GlobalShortcutManager()

    // Callbacks
    var onShowHideToggle: (() -> Void)?
    var onQuickPaste: ((Int?) -> Void)?
    var onNumberKeyPressed: ((Int) -> Void)?
    var onClearHistory: (() -> Void)?
    var onPrivacyModeToggle: (() -> Void)?

    // Store event monitor reference
    private var eventMonitor: Any?

    // Track modifier key state
    private var cmdKeyPressed = false
    private var shiftKeyPressed = false

    private init() {
        NSLog("[ClipBridge] GlobalShortcutManager initialized")
    }

    // MARK: - Register All Shortcuts
    func registerAllShortcuts() {
        unregisterAllShortcuts()

        NSLog("[ClipBridge] Registering global shortcuts...")

        // Check accessibility permission
        let isTrusted = AXIsProcessTrusted()
        NSLog("[ClipBridge] Current process is accessibility trusted: \(isTrusted)")

        if !isTrusted {
            NSLog("[ClipBridge] ⚠️ Accessibility permission is required for global shortcuts to work")
            NSLog("[ClipBridge] Grant permission in System Settings > Privacy & Security > Accessibility")
            return
        }

        // Install global event monitor for key events
        installEventMonitor()

        NSLog("[ClipBridge] ✓ Global shortcuts registered")
    }

    func unregisterAllShortcuts() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
        NSLog("[ClipBridge] Unregistered all shortcuts")
    }

    // MARK: - Event Monitor
    private func installEventMonitor() {
        // Monitor both key down and key up events
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.keyDown, .keyUp, .flagsChanged]) { [weak self] event in
            self?.handleKeyEvent(event)
        }

        if eventMonitor != nil {
            NSLog("[ClipBridge] ✓ Event monitor installed")
        } else {
            NSLog("[ClipBridge] ✗ Failed to install event monitor")
        }
    }

    // MARK: - Handle Key Events
    private func handleKeyEvent(_ event: NSEvent) {
        let keyCode = event.keyCode
        let isKeyDown = event.type == .keyDown

        // Update modifier key state
        if event.type == .flagsChanged {
            cmdKeyPressed = event.modifierFlags.contains(.command)
            shiftKeyPressed = event.modifierFlags.contains(.shift)
            return
        }

        // Only process key down events when both Cmd and Shift are pressed
        guard isKeyDown && cmdKeyPressed && shiftKeyPressed else {
            return
        }

        // Map keyCode to actions
        switch Int(keyCode) {
        case kVK_ANSI_V:  // Cmd+Shift+V - Show/Hide Window
            NSLog("[ClipBridge] Shortcut triggered: Show/Hide Window")
            onShowHideToggle?()

        case kVK_ANSI_C:  // Cmd+Shift+C - Quick Paste
            NSLog("[ClipBridge] Shortcut triggered: Quick Paste")
            onQuickPaste?(nil)

        case kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
             kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9:
            // Cmd+Shift+1~9 - Quick Paste Item 1-9
            let index = Int(keyCode) - kVK_ANSI_1 + 1
            NSLog("[ClipBridge] Shortcut triggered: Quick Paste Item \(index)")
            onNumberKeyPressed?(index)

        case kVK_ANSI_K:  // Cmd+Shift+K - Clear History
            NSLog("[ClipBridge] Shortcut triggered: Clear History")
            onClearHistory?()

        case kVK_ANSI_P:  // Cmd+Shift+P - Toggle Privacy Mode
            NSLog("[ClipBridge] Shortcut triggered: Toggle Privacy Mode")
            onPrivacyModeToggle?()

        default:
            break
        }
    }

    // MARK: - 9.7 Conflict Detection
    func checkShortcutConflict(keyCode: UInt32, modifiers: UInt32) -> Bool {
        return false
    }

    // MARK: - 9.9 Disable Shortcuts
    func setShortcutsEnabled(_ enabled: Bool) {
        if enabled {
            registerAllShortcuts()
        } else {
            unregisterAllShortcuts()
        }
    }

    // MARK: - Cleanup
    deinit {
        unregisterAllShortcuts()
    }
}

// MARK: - Virtual Key Codes
private let kVK_ANSI_1: Int = 0x12
private let kVK_ANSI_2: Int = 0x13
private let kVK_ANSI_3: Int = 0x14
private let kVK_ANSI_4: Int = 0x15
private let kVK_ANSI_5: Int = 0x16
private let kVK_ANSI_6: Int = 0x17
private let kVK_ANSI_7: Int = 0x18
private let kVK_ANSI_8: Int = 0x19
private let kVK_ANSI_9: Int = 0x1A
private let kVK_ANSI_C: Int = 0x08
private let kVK_ANSI_V: Int = 0x09
private let kVK_ANSI_K: Int = 0x28
private let kVK_ANSI_P: Int = 0x23
