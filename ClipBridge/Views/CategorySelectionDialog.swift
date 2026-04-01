//
//  CategorySelectionDialog.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

struct CategorySelectionDialog: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var categoryManager = UserCategoryManager.shared

    let item: ClipboardItem
    let onSave: ([UUID]) -> Void

    @State private var selectedCategoryIds: Set<UUID>

    init(item: ClipboardItem, onSave: @escaping ([UUID]) -> Void) {
        self.item = item
        self.onSave = onSave
        _selectedCategoryIds = State(initialValue: Set(item.userCategoryIds))
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(localized: "category.dialog.assign")
                .font(.headline)

            // Category list
            ScrollView {
                VStack(spacing: 8) {
                    if categoryManager.categories.isEmpty {
                        Text(localized: "category.noCategories")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 20)
                    } else {
                        ForEach(categoryManager.categories) { category in
                            CategorySelectionRow(
                                category: category,
                                isSelected: selectedCategoryIds.contains(category.id),
                                onToggle: {
                                    if selectedCategoryIds.contains(category.id) {
                                        selectedCategoryIds.remove(category.id)
                                    } else {
                                        selectedCategoryIds.insert(category.id)
                                    }
                                }
                            )
                        }
                    }
                }
            }
            .frame(height: 200)

            // Buttons
            HStack(spacing: 12) {
                Button(LocalizationManager.shared.localizedString("common.cancel")) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button(LocalizationManager.shared.localizedString("common.button.save")) {
                    onSave(Array(selectedCategoryIds))
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }

            Spacer()
        }
        .padding(20)
        .frame(width: 350, height: 300)
    }
}

// MARK: - Category Selection Row
struct CategorySelectionRow: View {
    let category: UserCategory
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                // Color indicator
                Circle()
                    .fill(ColorPalette.colorFromHex(category.colorHex))
                    .frame(width: 12, height: 12)

                // Category name
                Text(category.name)
                    .font(.body)
                    .foregroundColor(.primary)

                Spacer()

                // Checkmark
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.accentColor)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
            .cornerRadius(6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
struct CategorySelectionDialog_Previews: PreviewProvider {
    static var previews: some View {
        CategorySelectionDialog(item: ClipboardItem(
            contentType: .text,
            content: "Test content",
            preview: "Test",
            hash: "test123"
        )) { _ in }
    }
}
