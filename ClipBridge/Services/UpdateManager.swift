//
//  UpdateManager.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
import Sparkle

class UpdateManager {
    static let shared = UpdateManager()

    private let updaterController: SPUStandardUpdaterController

    init() {
        // Initialize Sparkle updater controller
        updaterController = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )

        NSLog("[ClipBridge] ✓ Update manager initialized")
    }

    /// Manually check for updates (triggered by user)
    func checkForUpdates() {
        NSLog("[ClipBridge] Checking for updates...")
        updaterController.checkForUpdates(nil)
    }

    /// Whether updates can be checked
    var canCheckForUpdates: Bool {
        updaterController.updater.canCheckForUpdates
    }

    /// The updater controller (for advanced configuration)
    var updater: SPUUpdater? {
        updaterController.updater
    }
}
