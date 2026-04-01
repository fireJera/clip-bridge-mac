//
//  SettingsView.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var localizationManager = LocalizationManager.shared
    @State private var showingRestartAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Image(systemName: "gear")
                    .font(.title2)
                    .foregroundColor(.accentColor)

                Text(localized: "settings.title")
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()
            }
            .padding(20)
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // Settings content
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Category management section
                    categoryManagementSection

                    Divider()

                    // Language section
                    languageSection

                    Divider()

                    // About section
                    aboutSection
                }
                .padding(20)
            }
        }
        .frame(minWidth: 500, minHeight: 400)
        .alert(isPresented: $showingRestartAlert) {
            Alert(
                title: Text(localized: "restart.title"),
                message: Text(localized: "restart.message"),
                primaryButton: .default(Text(localized: "restart.now")) {
                    LocalizationManager.shared.restartApp()
                },
                secondaryButton: .cancel(Text(localized: "restart.later"))
            )
        }
    }

    private var categoryManagementSection: some View {
        CategoryManagementView()
    }

    private var languageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            HStack {
                Image(systemName: "globe")
                    .foregroundColor(.accentColor)
                Text(localized: "settings.language")
                    .font(.headline)
            }

            // Language description
            Text(localized: "settings.language.description")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.leading, 24)

            // Language options
            VStack(alignment: .leading, spacing: 8) {
                ForEach(AppLanguage.allCases) { language in
                    LanguageOptionRow(
                        language: language,
                        isSelected: localizationManager.currentLanguage == language,
                        action: {
                            if language != localizationManager.currentLanguage {
                                selectLanguage(language)
                            }
                        }
                    )
                }
            }
            .padding(.leading, 24)
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            HStack {
                Image(systemName: "info.circle")
                    .foregroundColor(.accentColor)
                Text(localized: "settings.about")
                    .font(.headline)
            }

            // Version info
            HStack(spacing: 8) {
                Text(localized: "settings.about.version")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .padding(.leading, 24)
        }
    }

    private func selectLanguage(_ language: AppLanguage) {
        // Save the language preference
        if LocalizationManager.shared.changeLanguage(to: language) {
            // Show restart alert
            showingRestartAlert = true
        }
    }
}

// MARK: - Language Option Row
struct LanguageOptionRow: View {
    let language: AppLanguage
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(language.nativeName)
                    .font(.body)
                    .foregroundColor(.primary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.accentColor)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
            .cornerRadius(6)
        }
        .buttonStyle(PlainButtonStyle())
        .help(language.nativeName)
    }
}

// MARK: - Preview
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
