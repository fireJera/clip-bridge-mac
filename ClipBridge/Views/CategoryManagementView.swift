//
//  CategoryManagementView.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

struct CategoryManagementView: View {
    @StateObject private var categoryManager = UserCategoryManager.shared
    @State private var showingAddDialog = false
    @State private var editingCategory: UserCategory?
    @State private var categoryToDelete: UserCategory?
    @State private var showingDeleteAlert = false
    @State private var affectedItemsCount = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            HStack {
                Image(systemName: "folder.badge.plus")
                    .foregroundColor(.accentColor)
                Text(localized: "category.title")
                    .font(.headline)
            }

            // Category list and controls
            VStack(alignment: .leading, spacing: 16) {
                // Add button and count
                HStack {
                    Text("\(categoryManager.categories.count)/20")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()

                    Button(action: { showingAddDialog = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text(localized: "category.add")
                        }
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                    }
                    .disabled(categoryManager.categories.count >= 20)
                }

                // Category list
                if categoryManager.categories.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "folder.badge.questionmark")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text(localized: "category.noCategories")
                            .font(.headline)
                        Text(localized: "category.createFirst")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    VStack(spacing: 8) {
                        ForEach(categoryManager.categories) { category in
                            CategoryRowView(
                                category: category,
                                onEdit: { editingCategory = category },
                                onDelete: {
                                    categoryToDelete = category
                                    affectedItemsCount = categoryManager.getCategoryStatistics()
                                        .first(where: { $0.category.id == category.id })?.count ?? 0
                                    showingDeleteAlert = true
                                }
                            )
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddDialog) {
            AddCategoryDialog()
        }
        .sheet(item: $editingCategory) { category in
            EditCategoryDialog(category: category)
        }
        .alert(isPresented: $showingDeleteAlert) {
            Alert(
                title: Text(localized: "category.delete.confirm"),
                message: Text(affectedItemsCount > 0
                    ? localizedString("category.delete.confirm.message", categoryToDelete?.name ?? "", affectedItemsCount)
                    : localizedString("category.delete.confirm.simple", categoryToDelete?.name ?? "")),
                primaryButton: .destructive(Text(localized: "common.delete")) {
                    if let category = categoryToDelete {
                        _ = categoryManager.deleteCategory(id: category.id)
                        categoryToDelete = nil
                    }
                },
                secondaryButton: .cancel(Text(localized: "common.cancel")) {
                    categoryToDelete = nil
                }
            )
        }
    }
}

// MARK: - Category Row View
struct CategoryRowView: View {
    let category: UserCategory
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Color indicator
            Circle()
                .fill(ColorPalette.colorFromHex(category.colorHex))
                .frame(width: 12, height: 12)

            // Category name
            Text(category.name)
                .font(.body)

            Spacer()

            // Action buttons
            HStack(spacing: 8) {
                Button(action: {
                    onEdit()
                }) {
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
                .help(Text(localized: "category.edit"))

                Button(action: {
                    onDelete()
                }) {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                .help(Text(localized: "category.delete"))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(6)
    }
}

// MARK: - Add Category Dialog
struct AddCategoryDialog: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var categoryManager = UserCategoryManager.shared

    @State private var categoryName = ""
    @State private var selectedColor = ColorPalette.presetColors[0]
    @State private var errorMessage = ""

    var body: some View {
        VStack(spacing: 16) {
            Text(localized: "category.dialog.add")
                .font(.headline)

            // Name input
            VStack(alignment: .leading, spacing: 4) {
                Text(localized: "category.name")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField(LocalizationManager.shared.localizedString("category.name"), text: $categoryName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }

            // Color selection
            VStack(alignment: .leading, spacing: 8) {
                Text(localized: "category.color")
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack(spacing: 8) {
                    ForEach(ColorPalette.presetColors, id: \.self) { color in
                        Button(action: { selectedColor = color }) {
                            Circle()
                                .fill(ColorPalette.colorFromHex(color))
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: selectedColor == color ? 2 : 0)
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }

            // Error message
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
            }

            // Buttons
            HStack(spacing: 12) {
                Button(LocalizationManager.shared.localizedString("common.cancel")) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button(LocalizationManager.shared.localizedString("common.button.save")) {
                    addCategory()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(categoryName.isEmpty)
            }

            Spacer()
        }
        .padding(20)
        .frame(width: 300, height: 250)
    }

    private func addCategory() {
        let result = categoryManager.createCategory(name: categoryName, colorHex: selectedColor)

        switch result {
        case .success:
            dismiss()
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Edit Category Dialog
struct EditCategoryDialog: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var categoryManager = UserCategoryManager.shared

    let category: UserCategory

    @State private var categoryName: String
    @State private var selectedColor: String
    @State private var errorMessage = ""

    init(category: UserCategory) {
        self.category = category
        _categoryName = State(initialValue: category.name)
        _selectedColor = State(initialValue: category.colorHex)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(localized: "category.dialog.edit")
                .font(.headline)

            // Name input
            VStack(alignment: .leading, spacing: 4) {
                Text(localized: "category.name")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField(LocalizationManager.shared.localizedString("category.name"), text: $categoryName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }

            // Color selection
            VStack(alignment: .leading, spacing: 8) {
                Text(localized: "category.color")
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack(spacing: 8) {
                    ForEach(ColorPalette.presetColors, id: \.self) { color in
                        Button(action: { selectedColor = color }) {
                            Circle()
                                .fill(ColorPalette.colorFromHex(color))
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: selectedColor == color ? 2 : 0)
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }

            // Error message
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
            }

            // Buttons
            HStack(spacing: 12) {
                Button(LocalizationManager.shared.localizedString("common.cancel")) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button(LocalizationManager.shared.localizedString("common.button.save")) {
                    saveCategory()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(categoryName.isEmpty)
            }

            Spacer()
        }
        .padding(20)
        .frame(width: 300, height: 250)
    }

    private func saveCategory() {
        if categoryManager.updateCategory(id: category.id, name: categoryName, colorHex: selectedColor) {
            dismiss()
        } else {
            errorMessage = LocalizationManager.shared.localizedString("category.name.exists")
        }
    }
}

// MARK: - Preview
struct CategoryManagementView_Previews: PreviewProvider {
    static var previews: some View {
        CategoryManagementView()
    }
}
