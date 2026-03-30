//
//  MenuBarView.swift
//  ClipBridge
//
//  Created by Claude on 2026-03-30.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

struct MenuBarView: View {
    @State private var clipboardItems: [ClipboardItem] = []
    @State private var searchText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("ClipBridge")
                    .font(.headline)
                    .padding(.leading, 16)
                    .padding(.top, 12)

                Spacer()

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

            Divider()

            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .padding(.leading, 12)

                TextField("Search...", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(.vertical, 8)
                    .onChange(of: searchText) { newValue in
                        if newValue.isEmpty {
                            loadItems()
                        } else {
                            searchItems(query: newValue)
                        }
                    }
            }
            .padding(8)
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Recent items list
            if filteredItems.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent Items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    Text("No clipboard history yet")
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Recent Items (\(filteredItems.count))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)

                        ForEach(filteredItems) { item in
                            ClipboardItemRow(item: item)
                                .onTapGesture {
                                    copyToClipboard(item)
                                }
                        }
                    }
                }
            }

            Divider()

            // Action buttons
            VStack(spacing: 0) {
                Button(action: {
                    loadItems()
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Refresh")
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
                        Text("Check for Updates...")
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())

                Divider()

                Button(action: {
                    // Open settings
                }) {
                    HStack {
                        Image(systemName: "gear")
                        Text("Preferences...")
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .frame(minWidth: 350, maxWidth: 350, minHeight: 300, maxHeight: 600)
        .onAppear {
            loadItems()
        }
    }

    private var filteredItems: [ClipboardItem] {
        if searchText.isEmpty {
            return clipboardItems
        }
        return clipboardItems.filter { item in
            item.preview.localizedCaseInsensitiveContains(searchText) ||
            item.content.localizedCaseInsensitiveContains(searchText)
        }
    }

    private func loadItems() {
        clipboardItems = DatabaseService.shared.fetchItems(limit: 50)
    }

    private func searchItems(query: String) {
        clipboardItems = DatabaseService.shared.searchItems(query, limit: 50)
    }

    private func copyToClipboard(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        NSLog("[ClipBridge] ✓ Copied to clipboard: \(item.preview)")
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: iconForContentType(item.contentType))
                    .foregroundColor(.accentColor)
                    .frame(width: 16)

                Text(item.preview)
                    .font(.body)
                    .lineLimit(2)
                    .truncationMode(.tail)

                Spacer()

                if item.isPinned {
                    Image(systemName: "pin.fill")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }

            HStack {
                Text(item.sourceApp)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Text(timeAgoString(from: item.createdAt))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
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

    private func timeAgoString(from date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))
        if seconds < 60 { return "Just now" }
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes)m ago" }
        let hours = minutes / 60
        if hours < 24 { return "\(hours)h ago" }
        let days = hours / 24
        return "\(days)d ago"
    }
}

struct SettingsView: View {
    var body: some View {
        Text("Settings")
            .frame(minWidth: 400, minHeight: 300)
    }
}

struct MenuBarView_Previews: PreviewProvider {
    static var previews: some View {
        MenuBarView()
    }
}
