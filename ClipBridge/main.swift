//
//  main.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Cocoa

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate

// Setup main menu bar
setupMainMenu()

// 使用手动 run() 模式，完全控制应用生命周期，防止双重实例化
app.run()

// MARK: - Setup Main Menu
func setupMainMenu() {
    let mainMenu = NSMenu()

    // App Menu
    let appMenuItem = NSMenuItem()
    appMenuItem.submenu = NSMenu(title: "ClipBridge")

    // About
    let aboutItem = NSMenuItem(
        title: "About ClipBridge",
        action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
        keyEquivalent: ""
    )
    appMenuItem.submenu?.addItem(aboutItem)

    appMenuItem.submenu?.addItem(NSMenuItem.separator())

    // Preferences
    let prefsItem = NSMenuItem(
        title: "Preferences...",
        action: #selector(AppDelegate.showPreferences),
        keyEquivalent: ","
    )
    prefsItem.keyEquivalentModifierMask = .command
    appMenuItem.submenu?.addItem(prefsItem)

    appMenuItem.submenu?.addItem(NSMenuItem.separator())

    // Open Main Window
    let openWindowItem = NSMenuItem(
        title: "Open Main Window",
        action: #selector(AppDelegate.openMainWindowFromMenu),
        keyEquivalent: ""
    )
    appMenuItem.submenu?.addItem(openWindowItem)

    // Toggle Privacy Mode
    let privacyItem = NSMenuItem(
        title: "Toggle Privacy Mode",
        action: #selector(AppDelegate.togglePrivacyModeFromMenu),
        keyEquivalent: ""
    )
    appMenuItem.submenu?.addItem(privacyItem)

    // Clear History
    let clearItem = NSMenuItem(
        title: "Clear History...",
        action: #selector(AppDelegate.clearHistoryFromMenu),
        keyEquivalent: ""
    )
    appMenuItem.submenu?.addItem(clearItem)

    appMenuItem.submenu?.addItem(NSMenuItem.separator())

    // Services menu - not available in this API version
    // appMenuItem.submenu?.addItem(NSMenuItem.servicesMenuItem(in: mainMenu))

    appMenuItem.submenu?.addItem(NSMenuItem.separator())

    // Hide
    let hideItem = NSMenuItem(
        title: "Hide ClipBridge",
        action: #selector(NSApplication.hide(_:)),
        keyEquivalent: "h"
    )
    hideItem.keyEquivalentModifierMask = .command
    appMenuItem.submenu?.addItem(hideItem)

    // Hide Others
    let hideOthersItem = NSMenuItem(
        title: "Hide Others",
        action: #selector(NSApplication.hideOtherApplications(_:)),
        keyEquivalent: "h"
    )
    hideOthersItem.keyEquivalentModifierMask = [.command, .option]
    appMenuItem.submenu?.addItem(hideOthersItem)

    // Show All
    let showAllItem = NSMenuItem(
        title: "Show All",
        action: #selector(NSApplication.unhideAllApplications(_:)),
        keyEquivalent: ""
    )
    appMenuItem.submenu?.addItem(showAllItem)

    appMenuItem.submenu?.addItem(NSMenuItem.separator())

    // Quit
    let quitItem = NSMenuItem(
        title: "Quit ClipBridge",
        action: #selector(NSApplication.terminate(_:)),
        keyEquivalent: "q"
    )
    quitItem.keyEquivalentModifierMask = .command
    appMenuItem.submenu?.addItem(quitItem)

    mainMenu.addItem(appMenuItem)

    // Window Menu (for Cmd+W)
    let windowMenuItem = NSMenuItem()
    windowMenuItem.submenu = NSMenu(title: "Window")

    // Close
    let closeItem = NSMenuItem(
        title: "Close",
        action: #selector(NSWindow.performClose(_:)),
        keyEquivalent: "w"
    )
    closeItem.keyEquivalentModifierMask = .command
    windowMenuItem.submenu?.addItem(closeItem)

    mainMenu.addItem(windowMenuItem)

    // Help Menu
    let helpMenuItem = NSMenuItem()
    helpMenuItem.submenu = NSMenu(title: "Help")

    let shortcutsHelp = NSMenuItem(
        title: "Keyboard Shortcuts",
        action: #selector(AppDelegate.showShortcutsHelp),
        keyEquivalent: "?"
    )
    helpMenuItem.submenu?.addItem(shortcutsHelp)

    mainMenu.addItem(helpMenuItem)

    app.mainMenu = mainMenu
}
