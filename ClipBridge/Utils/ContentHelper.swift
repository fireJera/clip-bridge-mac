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
import UniformTypeIdentifiers

class ContentHelper {
    // Maximum size limits
    static let maxContentSize = 10_000_000 // 10MB
    static let compressionThreshold = 1_000_000 // 1MB
    static let maxTextPreviewLength = 500

    static func generateHash(for content: String) -> String {
        let data = content.data(using: .utf8) ?? Data()
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }

    // MARK: - 4.5 Rich text vs plain text priority handling

    /// Detects clipboard content type with priority for plain text over rich text
    static func detectClipboardContentType(pasteboard: NSPasteboard) -> (content: String?, type: ContentType, isRichText: Bool) {
        // Priority 1: Plain text (most compatible)
        if let plainText = pasteboard.string(forType: .string) {
            return (plainText, detectContentType(for: plainText), false)
        }

        // Priority 2: Rich text (RTF)
        if let rtfData = pasteboard.data(forType: .rtfd),
           let rtfString = NSAttributedString(rtf: rtfData, documentAttributes: nil)?.string {
            return (rtfString, .text, true)
        }

        if let htmlData = pasteboard.data(forType: .html),
           let htmlString = String(data: htmlData, encoding: .utf8) {
            // Strip HTML tags to get plain text
            let plainText = htmlString.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            return (plainText, .text, true)
        }

        return (nil, .text, false)
    }

    // MARK: - 4.6 Content size limits and compression

    /// Checks if content exceeds maximum size
    static func isContentTooLarge(_ content: String) -> Bool {
        return content.data(using: .utf8)?.count ?? 0 > maxContentSize
    }

    /// Checks if image data exceeds maximum size
    static func isImageTooLarge(_ imageData: Data) -> Bool {
        return imageData.count > maxContentSize
    }

    /// Compresses image data if it exceeds compression threshold
    static func compressImageIfNeeded(_ imageData: Data) -> Data? {
        // If under threshold, return as-is
        if imageData.count < compressionThreshold {
            return imageData
        }

        guard let image = NSImage(data: imageData) else {
            return imageData
        }

        // Convert to bitmap representation for compression
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData) else {
            return imageData
        }

        // Try JPEG compression with progressively higher quality until under threshold
        let compressionFactors: [CGFloat] = [0.7, 0.5, 0.3]

        for factor in compressionFactors {
            if let compressedData = bitmap.representation(using: .jpeg, properties: [.compressionFactor: factor]) {
                if compressedData.count < compressionThreshold {
                    NSLog("[ClipBridge] ✓ Compressed image from \(imageData.count) to \(compressedData.count) bytes")
                    return compressedData
                }
            } else {
                // Try next compression factor
                continue
            }
        }

        NSLog("[ClipBridge] ⚠️ Image could not be compressed below threshold")
        return nil // Signal that image should be rejected
    }

    /// Generates optimized preview for content
    static func generateOptimizedPreview(for content: String) -> String {
        return generatePreview(for: content, maxLength: maxTextPreviewLength)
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
