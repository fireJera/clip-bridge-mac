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
    var clipboardMonitor: ClipboardMonitor?
    private let logger = OSLog(subsystem: "com.clipbridge.app", category: "ClipboardMonitor")

    private func log(_ message: String) {
        os_log("%{public}@", log: logger, type: .info, message)
        print("[ClipBridge] \(message)")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        log("ClipBridge starting...")

        // Set app to run as menu bar app (no dock icon)
        NSApp.setActivationPolicy(.accessory)
        log("Activation policy set to accessory")

        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        log("Status item created")

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "ClipBridge")
            button.action = #selector(statusBarButtonClicked)
            button.target = self
        }

        // Initialize clipboard monitor
        clipboardMonitor = ClipboardMonitor()
        clipboardMonitor?.startMonitoring()
        log("Clipboard monitor started")

        // Setup popover
        popover = NSPopover()
        popover?.contentViewController = NSHostingController(rootView: MenuBarView())
        popover?.behavior = .transient

        // Set popover size
        popover?.contentSize = NSSize(width: 350, height: 450)

        log("Popover configured")
    }

    @objc func statusBarButtonClicked() {
        if let popover = popover {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                if let button = statusItem?.button {
                    // Show popover below the menu bar icon
                    popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                }
            }
        }
    }
}
