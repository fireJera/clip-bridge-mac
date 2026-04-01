//
//  MenuBarView.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI
import AppKit
import Combine

struct MenuBarView: View {
    // Use ClipboardManager for reactive data updates
    @ObservedObject var clipboardManager = ClipboardManager.shared

    @State private var searchText = ""
    @State private var privacyModeEnabled = false

    private let privacyManager = PrivacyManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "doc.on.clipboard")
                        .foregroundColor(.accentColor)
                    Text(localized: "app.name")
                        .font(.headline)
                }
                .padding(.leading, 16)
                .padding(.top, 12)

                Spacer()

                // Privacy mode toggle button
                Button(action: {
                    togglePrivacyMode()
                }) {
                    Image(systemName: privacyModeEnabled ? "eye.slash.fill" : "eye")
                        .foregroundColor(privacyModeEnabled ? .red : .secondary)
                }
                .buttonStyle(PlainButtonStyle())
                .help(Text(localized: privacyModeEnabled ? "menu.privacy.disable" : "menu.privacy.enable"))
                .padding(.top, 12)

                Button(action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    Image(systemName: "power")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.trailing, 16)
                .padding(.top, 12)
            }

            // Search bar
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                        .padding(.leading, 12)

                    TextField(NSLocalizedString("menu.search.placeholder", comment: ""), text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .padding(.vertical, 4)
                        .onChange(of: searchText) { newValue in
                            if newValue.isEmpty {
                                loadItems()
                            } else {
                                searchItems(query: newValue)
                            }
                        }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .background(Color(NSColor.controlBackgroundColor))
            }
            .padding(.top, 6)

            Divider()

            // Combined clipboard items view with single scroll area
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if privacyModeEnabled {
                        // Privacy mode message
                        Text(localized: "menu.privacy.enabled")
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    } else if filteredItems.isEmpty {
                        // Empty state
                        Text(localized: "menu.empty.title")
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    } else {
                        // Display all items in a single list
                        ForEach(filteredItems) { item in
                            ClipboardItemRow(item: item)
                                .onTapGesture {
                                    copyToClipboard(item)
                                }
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
            .frame(maxHeight: 300) // Single scroll area with limited height

            Divider()

            // Action buttons
            VStack(spacing: 0) {
                Button(action: {
                    openMainWindow()
                }) {
                    HStack {
                        Image(systemName: "rectangle.on.rectangle")
                        Text(localized: "menu.action.openMainWindow")
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())

                Divider()

                Button(action: {
                    loadItems()
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text(localized: "menu.action.refresh")
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())

                Divider()

                Button(action: {
                    openPreferences()
                }) {
                    HStack {
                        Image(systemName: "gear")
                        Text(localized: "menu.action.preferences")
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())

                Divider()

                Button(action: {
                    UpdateManager.shared.checkForUpdates()
                }) {
                    HStack {
                        Image(systemName: "arrow.down.circle")
                        Text(localized: "menu.action.checkUpdates")
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())

                Divider()

                Button(action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    HStack {
                        Image(systemName: "power")
                        Text(localized: "menu.action.quit")
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .frame(minWidth: 350, maxWidth: 350, minHeight: 300, maxHeight: 700)
        .onAppear {
            // Sync privacy mode state
            privacyModeEnabled = privacyManager.privacyModeEnabled
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("PrivacyModeChanged"))) { _ in
            privacyModeEnabled = privacyManager.privacyModeEnabled
        }
    }

    private var filteredItems: [ClipboardItem] {
        if searchText.isEmpty {
            return clipboardManager.clipboardItems
        }
        return clipboardManager.clipboardItems.filter { item in
            item.preview.localizedCaseInsensitiveContains(searchText) ||
            item.content.localizedCaseInsensitiveContains(searchText)
        }
    }

    private func loadItems() {
        clipboardManager.loadItems(limit: 50)
    }

    private func searchItems(query: String) {
        clipboardManager.searchItems(query: query, limit: 50)
    }

    private func copyToClipboard(_ item: ClipboardItem) {
        clipboardManager.copyToClipboard(item)
    }

    // 7.5, 7.8 Helper functions
    private func togglePin(_ item: ClipboardItem) {
        clipboardManager.togglePin(item)
    }

    private func deleteItem(_ item: ClipboardItem) {
        clipboardManager.deleteItem(item)
    }

    // 7.9 Privacy mode toggle
    private func togglePrivacyMode() {
        privacyManager.togglePrivacyMode()
        privacyModeEnabled = privacyManager.privacyModeEnabled
    }

    // Helper functions to open windows
    private func openMainWindow() {
        NotificationCenter.default.post(name: Notification.Name("OpenMainWindow"), object: nil)
    }

    private func openPreferences() {
        NotificationCenter.default.post(name: Notification.Name("OpenPreferences"), object: nil)
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem

    var body: some View {
        HStack {
            Image(systemName: iconForContentType(item.contentType))
                .foregroundColor(.accentColor)
                .frame(width: 16)

            Text(item.preview)
                .font(.body)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer()

            if item.isPinned {
                Image(systemName: "pin.fill")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(Color(NSColor.controlBackgroundColor).opacity(rowHover ? 0.5 : 0))
        .contentShape(Rectangle())
        .onHover { hovering in
            rowHover = hovering
        }
    }

    @State private var rowHover = false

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

struct MenuBarView_Previews: PreviewProvider {
    static var previews: some View {
        MenuBarView()
    }
}
