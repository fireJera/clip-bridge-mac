//
//  MainWindowView.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-31.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

// MARK: - Main Window View
struct MainWindowView: View {
    // Use ClipboardManager for reactive data updates
    @ObservedObject var clipboardManager = ClipboardManager.shared
    @StateObject private var categoryManager = UserCategoryManager.shared

    @State private var searchText = ""
    @State private var selectedContentType: ContentType?
    @State private var selectedSourceApp: String?
    @State private var selectedItem: ClipboardItem?
    @State private var showDetailPanel = true
    @State private var selectedCategoryIds: Set<UUID> = []

    // Clear history state
    @State private var showingFirstAlert = false
    @State private var showingSecondConfirmation = false
    @State private var confirmationText = ""
    @State private var isClearing = false
    @State private var clearError: String?
    @State private var showSuccessAlert = false
    @State private var clearResult: ClearResult?

    // 8.8 Window show/hide animation state
    @State private var isVisible = false
    @Namespace private var animationNamespace

    var body: some View {
        mainContent
            .onAppear {
                // 8.8 Animate in
                withAnimation(.easeInOut(duration: 0.2)) {
                    isVisible = true
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: Notification.Name("TriggerBulkClear"))) { _ in
                showingFirstAlert = true
            }
    }

    private var mainContent: some View {
        alerts(
            HSplitView {
                // Left: Item list
                leftPanel

                // Right: Detail preview (8.7) or Welcome panel
                rightPanel
            }
            .frame(minWidth: 1000, idealWidth: 1200, minHeight: 700, idealHeight: 800)
        )
    }

    private var leftPanel: some View {
        VStack(spacing: 0) {
            // 8.2 Search bar and filters
            searchAndFilterBar

            Divider()

            // 8.3, 8.5 History list with virtual scrolling support
            itemList
        }
        .frame(minWidth: 350, maxWidth: 700)
    }

    @ViewBuilder
    private var rightPanel: some View {
        if showDetailPanel {
            if let selectedItem = selectedItem {
                DetailPanel(item: selectedItem, onClose: {
                    self.selectedItem = nil
                })
                .frame(minWidth: 350, maxWidth: .infinity)
            } else {
                WelcomePanel(onRefresh: {
                    clipboardManager.refresh()
                })
                    .frame(minWidth: 350, maxWidth: .infinity)
            }
        }
    }

    private func alerts<Content: View>(_ content: Content) -> some View {
        content
            .alert(isPresented: $showingFirstAlert) {
                Alert(
                    title: Text(localized: "clear.title"),
                    message: Text(localized: "clear.message"),
                    primaryButton: .destructive(Text(localized: "common.continue")) {
                        showingFirstAlert = false
                        showingSecondConfirmation = true
                    },
                    secondaryButton: .cancel(Text(localized: "common.cancel")) {
                        showingFirstAlert = false
                    }
                )
            }
            .sheet(isPresented: $showingSecondConfirmation) {
                confirmationSheet
            }
            .alert(isPresented: $showSuccessAlert) {
                Alert(
                    title: Text(localized: "clear.success.title"),
                    message: Text(clearSuccessMessage),
                    dismissButton: .default(Text(localized: "common.ok")) {
                        showSuccessAlert = false
                    }
                )
            }
            .alert(isPresented: Binding<Bool>(
                get: { clearError != nil },
                set: { if !$0 { clearError = nil } }
            )) {
                Alert(
                    title: Text(localized: "clear.error.title"),
                    message: Text(clearError ?? LocalizationManager.shared.localizedString("clear.error.message")),
                    dismissButton: .default(Text(localized: "common.ok")) {
                        clearError = nil
                    }
                )
            }
    }

    private var clearSuccessMessage: String {
        guard let result = clearResult else { return "" }
        return localizedString("clear.success.message", result.deletedCount, result.preservedCount)
    }

    // MARK: - Search and Filter Bar (8.2)
    private var searchAndFilterBar: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .padding(.leading, 12)

                TextField(LocalizationManager.shared.localizedString("main.search.placeholder"), text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(.vertical, 8)
                    .onChange(of: searchText) { newValue in
                        performSearch()
                    }

                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                        clipboardManager.refresh()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.trailing, 8)
                }
            }
            .padding(8)
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Filter bar (8.4, 8.5, 8.6)
            VStack(alignment: .leading, spacing: 8) {
                // First row: Content type and source app filters
                HStack(spacing: 8) {
                    // Content type filter
                    FilterChip(
                        title: contentTypeFilterTitle,
                        isSelected: selectedContentType != nil,
                        action: { toggleContentTypeFilter() }
                    )

                    // Source app filter
                    if !sourceApps.isEmpty {
                        Menu(sourceAppFilterTitle) {
                            Button {
                                selectedSourceApp = nil
                                applyFilters()
                            } label: {
                                Text(localized: "main.filter.allApps")
                            }
                            Divider()
                            ForEach(sourceApps, id: \.self) { app in
                                Button(app) {
                                    selectedSourceApp = app
                                    applyFilters()
                                }
                            }
                        }
                        .menuStyle(.borderlessButton)
                        .controlSize(.small)
                    }

                    Spacer()

                    // Clear filters button
                    if selectedContentType != nil || selectedSourceApp != nil || !selectedCategoryIds.isEmpty {
                        Button(action: {
                            selectedContentType = nil
                            selectedSourceApp = nil
                            selectedCategoryIds.removeAll()
                            applyFilters()
                        }) {
                            Text(localized: "main.filter.clearFilters")
                                .font(.caption)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }

                    // Clear All History button
                    Button(action: {
                        showingFirstAlert = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "trash")
                                .font(.caption)
                            Text(localized: "main.button.clearAll")
                                .font(.caption)
                            if isClearing {
                                ProgressView()
                                    .controlSize(.mini)
                            }
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(4)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(isClearing)
                    .help(Text(localized: "main.button.clearAll.help"))
                }

                // Second row: Category filters
                if !categoryManager.categories.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categoryManager.categories) { category in
                                CategoryChipView(
                                    category: category,
                                    isSelected: selectedCategoryIds.contains(category.id),
                                    action: {
                                        if selectedCategoryIds.contains(category.id) {
                                            selectedCategoryIds.remove(category.id)
                                        } else {
                                            selectedCategoryIds.insert(category.id)
                                        }
                                        applyFilters()
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(NSColor.textBackgroundColor))
        }
    }

    // MARK: - Item List (8.3)
    private var itemList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if filteredItems.isEmpty {
                    emptyStateView
                } else {
                    ForEach(filteredItems) { item in
                        ItemListRow(
                            item: item,
                            isSelected: selectedItem?.id == item.id,
                            onSelect: { selectedItem = item },
                            onCopy: { copyToClipboard(item) },
                            onPin: { togglePin(item) },
                            onDelete: { deleteItem(item) }
                        )
                        .contextMenu {
                            Button {
                                copyToClipboard(item)
                            } label: {
                                Text(localized: "context.copy")
                            }
                            Divider()
                            Button {
                                togglePin(item)
                            } label: {
                                Text(localized: item.isPinned ? "context.unpin" : "context.pin")
                            }
                            Divider()
                            Button(role: .destructive) {
                                deleteItem(item)
                            } label: {
                                Text(localized: "context.delete")
                            }
                        }
                    }
                }
            }
        }
        .background(Color(NSColor.textBackgroundColor))
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text(localized: searchText.isEmpty ? "main.empty.noHistory" : "main.empty.noResults")
                .font(.headline)
                .foregroundColor(.secondary)

            if searchText.isEmpty {
                Text(localized: "main.empty.getStart")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }

    // MARK: - Computed Properties
    private var filteredItems: [ClipboardItem] {
        clipboardManager.clipboardItems
    }

    private var unpinnedCount: Int {
        clipboardManager.unpinnedCount
    }

    private var pinnedCount: Int {
        clipboardManager.pinnedCount
    }

    private var contentTypeFilterTitle: String {
        if let type = selectedContentType {
            return type.displayName
        }
        return LocalizationManager.shared.localizedString("main.filter.allTypes")
    }

    private var sourceAppFilterTitle: String {
        if let app = selectedSourceApp {
            return app
        }
        return LocalizationManager.shared.localizedString("main.filter.allApps")
    }

    private var sourceApps: [String] {
        Set(clipboardManager.clipboardItems.map { $0.sourceApp })
            .filter { $0 != "Unknown" }
            .sorted()
    }

    // MARK: - Actions
    private func performSearch() {
        if searchText.isEmpty {
            applyFilters()
        } else {
            clipboardManager.searchItems(
                query: searchText,
                contentType: selectedContentType,
                sourceApp: selectedSourceApp,
                limit: 500
            )
        }
    }

    private func applyFilters() {
        clipboardManager.filterItems(
            query: searchText.isEmpty ? nil : searchText,
            contentType: selectedContentType,
            sourceApp: selectedSourceApp,
            categoryIds: Array(selectedCategoryIds),
            limit: 500
        )
    }

    private func toggleContentTypeFilter() {
        if selectedContentType == nil {
            // Cycle through content types
            let types: [ContentType] = [.text, .url, .image, .email, .phoneNumber, .color, .file]
            if let currentIndex = types.firstIndex(where: { $0 == selectedContentType }) {
                selectedContentType = types[(currentIndex + 1) % types.count]
            } else {
                selectedContentType = .text
            }
        } else {
            selectedContentType = nil
        }
        applyFilters()
    }

    private func copyToClipboard(_ item: ClipboardItem) {
        clipboardManager.copyToClipboard(item)
    }

    private func togglePin(_ item: ClipboardItem) {
        clipboardManager.togglePin(item)
    }

    private func deleteItem(_ item: ClipboardItem) {
        if selectedItem?.id == item.id {
            selectedItem = nil
        }
        clipboardManager.deleteItem(item)
    }

    // MARK: - Bulk Clear Confirmation
    private var confirmationSheet: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(localized: "clear.confirmSheet.title")
                .font(.headline)

            Text(localizedString("clear.confirmSheet.message", unpinnedCount, pinnedCount))
                .font(.body)
                .foregroundColor(.secondary)

            Text(localized: "clear.confirmSheet.instruction")
                .font(.caption)
                .foregroundColor(.secondary)

            TextField(LocalizationManager.shared.localizedString("clear.confirmSheet.typeDelete"), text: $confirmationText)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            HStack {
                Button {
                    showingSecondConfirmation = false
                    confirmationText = ""
                } label: {
                    Text(localized: "common.cancel")
                }
                .keyboardShortcut(.cancelAction)

                Button(role: .destructive) {
                    Task {
                        await performBulkClear()
                    }
                } label: {
                    Text(localized: "main.button.clearAll")
                }
                .keyboardShortcut(.defaultAction)
                .disabled(confirmationText.uppercased() != "DELETE")
            }
        }
        .padding(24)
        .frame(width: 400)
    }

    private func performBulkClear() async {
        isClearing = true
        showingSecondConfirmation = false
        confirmationText = ""

        do {
            let result = try await PrivacyManager.shared.clearAllHistoryWithConfirmation()
            clearResult = result
            showSuccessAlert = true
            // Refresh the item list after successful deletion
            clipboardManager.refresh()
        } catch {
            clearError = LocalizationManager.shared.localizedString("clear.error.message")
            NSLog("[ClipBridge] ✗ Bulk clear error: \(error)")
        }

        isClearing = false
    }
}

// MARK: - Detail Panel (8.7)
struct DetailPanel: View {
    let item: ClipboardItem
    let onClose: () -> Void

    @StateObject private var categoryManager = UserCategoryManager.shared
    @State private var showingCategoryDialog = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text(localized: "main.detail.title")
                    .font(.headline)
                    .padding(.leading, 16)

                Spacer()

                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.trailing, 16)
            }
            .padding(.vertical, 12)
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Content type badge
                    HStack {
                        Image(systemName: iconForContentType(item.contentType))
                            .foregroundColor(.accentColor)
                        Text(item.contentType.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.1))
                    .cornerRadius(6)

                    // Metadata
                    VStack(alignment: .leading, spacing: 8) {
                        metadataRow(label: LocalizationManager.shared.localizedString("main.detail.source"), value: item.sourceApp, icon: "app")
                        metadataRow(label: LocalizationManager.shared.localizedString("main.detail.created"), value: formatDate(item.createdAt), icon: "calendar")
                        if item.isPinned {
                            metadataRow(label: LocalizationManager.shared.localizedString("main.detail.status"), value: LocalizationManager.shared.localizedString("main.detail.status.pinned"), icon: "pin.fill")
                        }
                        metadataRow(label: LocalizationManager.shared.localizedString("main.detail.hash"), value: String(item.hash.prefix(16)), icon: "number")
                    }
                    .padding(.vertical, 8)

                    Divider()

                    // Categories section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(localized: "category.title")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)

                            Spacer()

                            Button(action: { showingCategoryDialog = true }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "plus.circle")
                                    Text(localized: "category.assign")
                                }
                                .font(.caption)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }

                        if !item.userCategoryIds.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(categoryIdsForItem, id: \.self) { categoryId in
                                    if let category = categoryManager.categories.first(where: { $0.id == categoryId }) {
                                        HStack(spacing: 8) {
                                            Circle()
                                                .fill(ColorPalette.colorFromHex(category.colorHex))
                                                .frame(width: 8, height: 8)

                                            Text(category.name)
                                                .font(.caption)
                                                .foregroundColor(.primary)

                                            Spacer()
                                        }
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color(NSColor.controlBackgroundColor))
                                        .cornerRadius(4)
                                    }
                                }
                            }
                        } else {
                            Text(localized: "category.assigned.none")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .italic()
                        }
                    }
                    .padding(.vertical, 8)

                    Divider()

                    // Content preview
                    VStack(alignment: .leading, spacing: 8) {
                        Text(localized: "main.detail.content")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)

                        if item.contentType == .image {
                            imageView
                        } else {
                            Text(item.content)
                                .font(.system(.body, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(Color(NSColor.textBackgroundColor))
        .sheet(isPresented: $showingCategoryDialog) {
            CategorySelectionDialog(item: item) { newCategoryIds in
                DatabaseService.shared.updateUserCategoryIds(itemId: item.id, categoryIds: newCategoryIds)
                ClipboardManager.shared.refresh()
            }
        }
    }

    private var imageView: some View {
        Group {
            if let imageData = Data(base64Encoded: item.content),
               let nsImage = NSImage(data: imageData) {
                Image(nsImage: nsImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
            } else {
                Text(localized: "main.detail.loadImageFailed")
                    .foregroundColor(.secondary)
            }
        }
    }

    private func metadataRow(label: String, value: String, icon: String? = nil) -> some View {
        HStack(spacing: 8) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(.secondary)
                    .frame(width: 16)
            }
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .leading)
            Spacer()
            Text(value)
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.primary)
                .lineLimit(2)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            // Copy value to clipboard when tapped
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.setString(value, forType: .string)
            NSLog("[ClipBridge] ✓ Copied metadata: \(label) = \(value)")
        }
        .help(Text(localized: "tooltip.copy"))
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private var categoryIdsForItem: [UUID] {
        item.userCategoryIds
    }

    private func iconForContentType(_ type: ContentType) -> String {
        switch type {
        case .text: return "doc.text"
        case .image: return "photo"
        case .url: return "link"
        case .email: return "envelope"
        case .file: return "doc"
        default: return "doc"
        }
    }
}

// MARK: - Item List Row (8.4)
struct ItemListRow: View {
    let item: ClipboardItem
    let isSelected: Bool
    let onSelect: () -> Void
    let onCopy: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void

    @StateObject private var categoryManager = UserCategoryManager.shared
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 12) {
            // Category color dots
            if !item.userCategoryIds.isEmpty {
                HStack(spacing: 2) {
                    ForEach(categoryIdsForItem, id: \.self) { categoryId in
                        if let category = categoryManager.categories.first(where: { $0.id == categoryId }) {
                            Circle()
                                .fill(ColorPalette.colorFromHex(category.colorHex))
                                .frame(width: 6, height: 6)
                        }
                    }
                }
                .frame(width: 20, alignment: .leading)
            }

            // Icon
            Image(systemName: iconForContentType(item.contentType))
                .foregroundColor(.accentColor)
                .frame(width: 20)

            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(item.preview)
                    .font(.body)
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .foregroundColor(.primary)

                HStack(spacing: 8) {
                    Text(item.sourceApp)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("•")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(timeAgoString(from: item.createdAt))
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if item.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            // Action buttons (show on hover) - fixed width to prevent text reflow
            HStack(spacing: 4) {
                if isHovered {
                    Button(action: onCopy) {
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help(Text(localized: "tooltip.copy"))

                    Button(action: onPin) {
                        Image(systemName: item.isPinned ? "pin.slash" : "pin")
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help(Text(localized: item.isPinned ? "tooltip.unpin" : "tooltip.pin"))

                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help(Text(localized: "tooltip.delete"))
                }
            }
            .frame(width: 80, alignment: .trailing)
            .opacity(isHovered ? 1 : 0)
            .allowsHitTesting(isHovered)  // Disable hit testing when not hovered
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
        .background(isHovered ? Color(NSColor.controlBackgroundColor).opacity(0.5) : Color.clear)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
        .contentShape(Rectangle())  // Make entire row clickable, not just text
        .onTapGesture {
            onSelect()
        }
    }

    private var categoryIdsForItem: [UUID] {
        item.userCategoryIds
    }

    private func iconForContentType(_ type: ContentType) -> String {
        switch type {
        case .text: return "doc.text"
        case .image: return "photo"
        case .url: return "link"
        case .email: return "envelope"
        case .file: return "doc"
        default: return "doc"
        }
    }

    private func timeAgoString(from date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))
        if seconds < 60 { return LocalizationManager.shared.localizedString("time.justNow") }
        let minutes = seconds / 60
        if minutes < 60 { return localizedString("time.minutesAgo", minutes) }
        let hours = minutes / 60
        if hours < 24 { return localizedString("time.hoursAgo", hours) }
        let days = hours / 24
        return localizedString("time.daysAgo", days)
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(isSelected ? Color.accentColor : Color(NSColor.controlBackgroundColor))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - ContentType Extension
extension ContentType {
    var displayName: String {
        switch self {
        case .text: return "Text"
        case .image: return "Image"
        case .url: return "URL"
        case .email: return "Email"
        case .file: return "File"
        case .phoneNumber: return "Phone"
        case .color: return "Color"
        case .unknown: return "Unknown"
        }
    }
}

// MARK: - Welcome Panel
struct WelcomePanel: View {
    var onRefresh: (() -> Void)? = nil
    @StateObject private var categoryManager = UserCategoryManager.shared

    private var totalItems: Int {
        DatabaseService.shared.fetchItems(limit: 1000).count
    }

    private var categoryStatistics: [(category: UserCategory, count: Int)] {
        categoryManager.getCategoryStatistics().filter { $0.count > 0 }
    }

    var body: some View {
        content
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                appHeaderSection
                statisticsSection
                Divider()
                keyboardShortcutsSection
                tipsSection
                Spacer()
            }
            .padding(20)
        }
        .background(Color(NSColor.textBackgroundColor))
    }

    private var appHeaderSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: "doc.on.clipboard.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.accentColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(localized: "app.name")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(localized: "app.tagline")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Divider()
                .padding(.vertical, 8)
        }
    }

    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(localized: "main.welcome.statistics")
                .font(.headline)
                .foregroundColor(.secondary)

            StatRow(icon: "doc.text", label: LocalizationManager.shared.localizedString("main.welcome.totalItems"), value: "\(totalItems)")

            // Category statistics
            if !categoryStatistics.isEmpty {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text(localized: "category.title")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)

                    ForEach(categoryStatistics, id: \.category.id) { stat in
                        CategoryStatRowView(category: stat.category, count: stat.count)
                    }
                }
            } else if !categoryManager.categories.isEmpty {
                // Has categories but no items in them
                Divider()
                Text(localized: "category.noItemsInCategories")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider()
        }
    }

    private var keyboardShortcutsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(localized: "main.welcome.shortcuts")
                .font(.headline)
                .foregroundColor(.secondary)

            WelcomeShortcutRow(
                shortcut: LocalizationManager.shared.localizedString("shortcut.showHide"),
                title: LocalizationManager.shared.localizedString("main.welcome.shortcut.showHide"),
                icon: "rectangle.on.rectangle"
            )

            WelcomeShortcutRow(
                shortcut: LocalizationManager.shared.localizedString("shortcut.quickPaste"),
                title: LocalizationManager.shared.localizedString("main.welcome.shortcut.quickPaste"),
                icon: "doc.on.doc"
            )

            WelcomeShortcutRow(
                shortcut: LocalizationManager.shared.localizedString("shortcut.quickPasteItem"),
                title: LocalizationManager.shared.localizedString("main.welcome.shortcut.quickPasteItem"),
                icon: "list.number"
            )

            WelcomeShortcutRow(
                shortcut: LocalizationManager.shared.localizedString("shortcut.clearHistory"),
                title: LocalizationManager.shared.localizedString("main.welcome.shortcut.clearHistory"),
                icon: "trash"
            )

            WelcomeShortcutRow(
                shortcut: LocalizationManager.shared.localizedString("shortcut.togglePrivacy"),
                title: LocalizationManager.shared.localizedString("main.welcome.shortcut.togglePrivacy"),
                icon: "lock.shield"
            )

            Divider()
        }
    }

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(localized: "main.welcome.tips")
                .font(.headline)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 6) {
                TipRow(text: LocalizationManager.shared.localizedString("main.welcome.tip.clickItem"))
                TipRow(text: LocalizationManager.shared.localizedString("main.welcome.tip.pinImportant"))
                TipRow(text: LocalizationManager.shared.localizedString("main.welcome.tip.useClearHistory"))
                TipRow(text: LocalizationManager.shared.localizedString("main.welcome.tip.pinnedPreserved"))
                TipRow(text: LocalizationManager.shared.localizedString("main.welcome.tip.rightClickOptions"))
            }
        }
    }
}

// MARK: - Stat Row
struct StatRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 20)

            Text(label)
                .font(.body)

            Spacer()

            Text(value)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Welcome Shortcut Row
struct WelcomeShortcutRow: View {
    let shortcut: String
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 20)

            Text(title)
                .font(.body)

            Spacer()

            Text(shortcut)
                .font(.system(.body, design: .monospaced))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(4)
        }
    }
}

// MARK: - Tip Row
struct TipRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.accentColor)

            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Category Stat Row View
struct CategoryStatRowView: View {
    let category: UserCategory
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            // Color indicator
            Circle()
                .fill(ColorPalette.colorFromHex(category.colorHex))
                .frame(width: 10, height: 10)

            // Category name
            Text(category.name)
                .font(.caption)
                .foregroundColor(.primary)

            Spacer()

            // Count
            Text("\(count)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(4)
    }
}

// MARK: - Preview
struct MainWindowView_Previews: PreviewProvider {
    static var previews: some View {
        MainWindowView()
    }
}
