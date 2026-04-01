//
//  UserCategory.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation

/// User-defined category for organizing clipboard items
/// Unlike content types (text, image, etc.), these are manually created by users
struct UserCategory: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var colorHex: String // Format: "#RRGGBB"
    let createdAt: Date
    var order: Int // Display order in the UI

    init(id: UUID = UUID(),
         name: String,
         colorHex: String,
         createdAt: Date = Date(),
         order: Int = 0) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.createdAt = createdAt
        self.order = order
    }

    // MARK: - Equatable

    static func == (lhs: UserCategory, rhs: UserCategory) -> Bool {
        return lhs.id == rhs.id
    }
}
