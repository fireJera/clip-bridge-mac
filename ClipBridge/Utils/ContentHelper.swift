//
//  ContentHelper.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation
import CryptoKit
import AppKit

class ContentHelper {
    static func generateHash(for content: String) -> String {
        let data = content.data(using: .utf8) ?? Data()
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }

    static func detectContentType(for content: String) -> ContentType {
        // Check for URL
        if let url = URL(string: content), (url.scheme == "http" || url.scheme == "https") {
            return .url
        }

        // Check for email
        if content.contains("@") && !content.contains(" ") {
            let emailPattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
            if let regex = try? NSRegularExpression(pattern: emailPattern),
               regex.firstMatch(in: content, options: [], range: NSRange(location: 0, length: content.utf16.count)) != nil {
                return .email
            }
        }

        // Check for color code (hex)
        let colorPattern = "^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$"
        if let regex = try? NSRegularExpression(pattern: colorPattern),
           regex.firstMatch(in: content.trimmingCharacters(in: .whitespaces), options: [], range: NSRange(location: 0, length: content.utf16.count)) != nil {
            return .color
        }

        // Check for phone number
        let phonePattern = #"^[\d\s\-\+\(\)]{7,15}$"#
        if let regex = try? NSRegularExpression(pattern: phonePattern),
           regex.firstMatch(in: content.trimmingCharacters(in: .whitespaces), options: [], range: NSRange(location: 0, length: content.utf16.count)) != nil {
            return .phoneNumber
        }

        // Default to text
        return .text
    }

    static func generatePreview(for content: String, maxLength: Int = 100) -> String {
        if content.count <= maxLength {
            return content
        }

        let index = content.index(content.startIndex, offsetBy: maxLength)
        return String(content[..<index]) + "..."
    }

    static func getCurrentAppName() -> String {
        let workspace = NSWorkspace.shared
        let runningApps = workspace.runningApplications

        for app in runningApps {
            if app.isActive {
                return app.localizedName ?? "Unknown"
            }
        }

        return "Unknown"
    }

    static func containsSensitiveKeywords(_ content: String) -> Bool {
        let sensitiveKeywords = [
            "password", "passwd", "pwd",
            "token", "api_key", "apikey", "secret",
            "ssn", "credit card", "cvv"
        ]

        let lowercased = content.lowercased()
        return sensitiveKeywords.contains { lowercased.contains($0) }
    }
}
