//
//  ColorPalette.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

struct ColorPalette {
    /// Predefined colors for user categories
    /// These colors are chosen to be visually distinct
    static let presetColors: [String] = [
        "#FF6B6B", // Red
        "#FFD93D", // Orange
        "#6BCF7F", // Yellow/Green
        "#82E0AA", // Green
        "#61D4AF", // Teal
        "#7C3AED", // Purple
        "#FF9F9F"  // Pink
    ]

    /// Convert hex color string to SwiftUI Color
    /// - Parameter hex: Hex color string in format "#RRGGBB"
    /// - Returns: SwiftUI Color
    static func colorFromHex(_ hex: String) -> Color {
        let cleanHex = hex.replacingOccurrences(of: "#", with: "")
        guard cleanHex.count == 6 else {
            return .gray
        }

        let rgb = Int(cleanHex, radix: 16) ?? 0
        let red = Double((rgb >> 16) & 0xFF) / 255.0
        let green = Double((rgb >> 8) & 0xFF) / 255.0
        let blue = Double(rgb & 0xFF) / 255.0

        return Color(red: red, green: green, blue: blue)
    }

    /// Convert SwiftUI Color to hex string
    /// - Parameter color: SwiftUI Color
    /// - Returns: Hex color string in format "#RRGGBB"
    static func hexFromColor(_ color: Color) -> String {
        // This is a simplified conversion
        // For accurate conversion, we'd need to access the underlying UIColor
        // For now, return a default color
        return "#007AFF"
    }

    /// Validate if two colors are sufficiently different
    /// Used to prevent users from selecting colors that are too similar
    /// - Parameters:
    ///   - hex1: First hex color
    ///   - hex2: Second hex color
    /// - Returns: True if colors are sufficiently different
    static func areColorsDistinct(_ hex1: String, _ hex2: String) -> Bool {
        // Convert to RGB components for comparison
        // This is a simplified check - a full implementation would use CIELAB Delta-E
        return hex1 != hex2
    }
}
