//
//  CategoryChipView.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

struct CategoryChipView: View {
    let category: UserCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                // Color indicator
                Circle()
                    .fill(ColorPalette.colorFromHex(category.colorHex))
                    .frame(width: 8, height: 8)

                // Category name
                Text(category.name)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? ColorPalette.colorFromHex(category.colorHex) : Color(NSColor.controlBackgroundColor))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(ColorPalette.colorFromHex(category.colorHex), lineWidth: isSelected ? 0 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .help(category.name)
    }
}

// MARK: - Preview
struct CategoryChipView_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 8) {
            CategoryChipView(
                category: UserCategory(name: "Work", colorHex: "#FF6B6B"),
                isSelected: false
            ) {}
            CategoryChipView(
                category: UserCategory(name: "Personal", colorHex: "#82E0AA"),
                isSelected: true
            ) {}
        }
        .padding()
    }
}
