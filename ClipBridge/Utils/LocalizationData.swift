//
//  LocalizationData.swift
//  ClipBridge
//
//  Created by Claude on 2026-04-01.
//  Copyright © 2026 ClipBridge. All rights reserved.
//

import Foundation

// MARK: - Localization Key Naming Convention
/*
 STRING KEY NAMING CONVENTION:

 We use a hierarchical dot-separated notation: `<feature>.<component>.<property>`

 **Key Categories:**

 1. **common.*** - Reusable UI elements across the app
    - common.ok, common.cancel, common.delete, common.copy, etc.

 2. **app.*** - Application-level strings
    - app.name, app.tagline

 3. **menu.*** - Menu bar specific UI
    - menu.search.placeholder
    - menu.action.openMainWindow, menu.action.refresh
    - menu.privacy.enabled

 4. **main.*** - Main window UI
    - main.search.placeholder, main.filter.allTypes
    - main.empty.noHistory, main.detail.title
    - main.welcome.statistics, main.welcome.shortcuts

 5. **settings.*** - Settings window
    - settings.title, settings.language, settings.about.version

 6. **context.*** - Context menu items
    - context.copy, context.pin, context.delete

 7. **tooltip.*** - Help tooltips
    - tooltip.copy, tooltip.pin, tooltip.delete

 8. **clear.*** - Clear history dialog
    - clear.title, clear.message, clear.success.title

 9. **restart.*** - Application restart prompts
    - restart.title, restart.message, restart.now

 10. **time.*** - Time ago format strings
     - time.justNow, time.minutesAgo (use %d for number)

 11. **shortcut.*** - Keyboard shortcut display text
      - shortcut.showHide, shortcut.quickPaste

 **GUIDELINES:**

 - Use lowercase letters, numbers, and dots only
 - Be descriptive but concise
 - Group related features under the same prefix
 - Follow existing patterns when adding new keys
 - Test strings in the actual UI to ensure they fit

 **WHEN ADDING NEW KEYS:**

 1. Choose an appropriate category prefix
 2. Use descriptive component and property names
 3. Add the key to ALL language dictionaries (zhHans, en, zhHant, ja)
 4. Update this comment if adding a new category
 5. Test with the longest expected string to ensure UI handles it

 See docs/LOCALIZATION.md for detailed instructions on adding translations.
 */

/// Centralized localization data for all supported languages
enum LocalizationData {
    static func strings(for language: AppLanguage) -> [String: String] {
        switch language {
        case .simplifiedChinese:
            return zhHans
        case .english:
            return en
        case .traditionalChinese:
            return zhHant
        case .japanese:
            return ja
        }
    }

    // MARK: - Simplified Chinese (zh-Hans)
    static let zhHans: [String: String] = [
        // Common
        "common.ok": "确定",
        "common.cancel": "取消",
        "common.delete": "删除",
        "common.copy": "复制",
        "common.pin": "固定",
        "common.unpin": "取消固定",
        "common.refresh": "刷新",
        "common.close": "关闭",
        "common.continue": "继续",
        "common.button.save": "保存",
        "common.button.done": "完成",

        // App Name
        "app.name": "ClipBridge",
        "app.tagline": "剪贴板历史管理器",

        // Restart
        "restart.title": "需要重启应用",
        "restart.message": "语言更改将在应用重启后生效。是否立即重启？",
        "restart.now": "立即重启",
        "restart.later": "稍后",

        // Menu Bar
        "menu.search.placeholder": "搜索...",
        "menu.empty.title": "暂无剪贴板历史",
        "menu.privacy.enabled": "隐私模式已启用",
        "menu.privacy.disable": "禁用隐私模式",
        "menu.privacy.enable": "启用隐私模式",
        "menu.action.openMainWindow": "打开主窗口",
        "menu.action.refresh": "刷新",
        "menu.action.preferences": "偏好设置...",
        "menu.action.checkUpdates": "检查更新...",
        "menu.action.quit": "退出 ClipBridge",

        // Main Window
        "main.search.placeholder": "搜索剪贴板历史...",
        "main.filter.allTypes": "所有类型",
        "main.filter.allApps": "所有应用",
        "main.filter.clearFilters": "清除筛选",
        "main.contentType.text": "文本",
        "main.contentType.image": "图片",
        "main.contentType.url": "链接",
        "main.contentType.email": "邮件",
        "main.contentType.file": "文件",
        "main.button.clearAll": "全部清除",
        "main.button.clearAll.help": "清除所有剪贴板历史（保留已固定项）",
        "main.empty.noHistory": "暂无剪贴板历史",
        "main.empty.noResults": "未找到结果",
        "main.empty.getStart": "复制一些内容来开始使用",
        "main.detail.title": "详情",
        "main.detail.content": "内容",
        "main.detail.source": "来源",
        "main.detail.created": "创建时间",
        "main.detail.status": "状态",
        "main.detail.status.pinned": "已固定",
        "main.detail.hash": "哈希",
        "main.detail.loadImageFailed": "无法加载图片",
        "main.welcome.statistics": "统计",
        "main.welcome.totalItems": "总项目数",
        "main.welcome.shortcuts": "键盘快捷键",
        "main.welcome.shortcut.showHide": "显示/隐藏窗口",
        "main.welcome.shortcut.quickPaste": "快速粘贴最新项",
        "main.welcome.shortcut.quickPasteItem": "快速粘贴项目 1-9",
        "main.welcome.shortcut.clearHistory": "清除历史",
        "main.welcome.shortcut.togglePrivacy": "切换隐私模式",
        "main.welcome.tips": "提示",
        "main.welcome.tip.clickItem": "点击任意项目查看详情",
        "main.welcome.tip.pinImportant": "固定重要项目以保留",
        "main.welcome.tip.useClearHistory": "使用清除历史按钮清理",
        "main.welcome.tip.pinnedPreserved": "清除时已固定项目会被保留",
        "main.welcome.tip.rightClickOptions": "右键点击查看更多选项",

        // Context Menu
        "context.copy": "复制",
        "context.pin": "固定",
        "context.unpin": "取消固定",
        "context.delete": "删除",

        // Tooltips
        "tooltip.copy": "复制",
        "tooltip.pin": "固定",
        "tooltip.unpin": "取消固定",
        "tooltip.delete": "删除",

        // Clear History
        "clear.title": "清除所有历史？",
        "clear.message": "这将删除所有未固定的剪贴板项目。此操作无法撤销。",
        "clear.confirmSheet.title": "确认删除",
        "clear.confirmSheet.message": "%d 个项目将被删除，保留 %d 个已固定项目。",
        "clear.confirmSheet.instruction": "输入 DELETE 以确认清除所有历史。",
        "clear.confirmSheet.typeDelete": "输入 DELETE",
        "clear.success.title": "成功",
        "clear.success.message": "已从历史中清除 %d 个项目。\n保留了 %d 个已固定项目。",
        "clear.error.title": "错误",
        "clear.error.message": "清除历史失败。请重试。",

        // Settings
        "settings.title": "偏好设置",
        "settings.general": "通用",
        "settings.language": "语言",
        "settings.language.description": "选择应用显示语言",
        "settings.about": "关于",
        "settings.about.version": "版本",

        // Category Management
        "category.title": "分类管理",
        "category.add": "添加分类",
        "category.edit": "编辑分类",
        "category.delete": "删除分类",
        "category.name": "分类名称",
        "category.color": "颜色",
        "category.assign": "分配",
        "category.noCategories": "暂无分类",
        "category.createFirst": "创建分类来组织剪贴板项",
        "category.maxLimit": "已达到最大分类数量（20个）",
        "category.name.empty": "分类名称不能为空",
        "category.name.exists": "分类名称已存在",
        "category.delete.confirm": "删除分类",
        "category.delete.confirm.message": "分类'%@'被%d个项目使用，删除后将从这些项目中移除此分类。确定要删除吗？",
        "category.delete.confirm.simple": "确定要删除分类'%@'吗？",
        "category.assigned.none": "未分配分类",
        "category.dialog.add": "添加分类",
        "category.dialog.edit": "编辑分类",
        "category.dialog.select": "选择分类",
        "category.dialog.assign": "分配分类",
        "category.noItemsInCategories": "分类中暂无项目",

        // Time Ago
        "time.justNow": "刚刚",
        "time.minutesAgo": "%d分钟",
        "time.hoursAgo": "%d小时",
        "time.daysAgo": "%d天",

        // Keyboard Shortcuts
        "shortcut.showHide": "⌘⇧V",
        "shortcut.quickPaste": "⌘⇧C",
        "shortcut.quickPasteItem": "⌘⇧1-9",
        "shortcut.clearHistory": "⌘⇧K",
        "shortcut.togglePrivacy": "⌘⇧P",
    ]

    // MARK: - English (en)
    static let en: [String: String] = [
        // Common
        "common.ok": "OK",
        "common.cancel": "Cancel",
        "common.delete": "Delete",
        "common.copy": "Copy",
        "common.pin": "Pin",
        "common.unpin": "Unpin",
        "common.refresh": "Refresh",
        "common.close": "Close",
        "common.continue": "Continue",
        "common.button.save": "Save",
        "common.button.done": "Done",

        // App Name
        "app.name": "ClipBridge",
        "app.tagline": "Clipboard History Manager",

        // Restart
        "restart.title": "Application Restart Required",
        "restart.message": "The language change will take effect after restarting the application. Restart now?",
        "restart.now": "Restart Now",
        "restart.later": "Later",

        // Menu Bar
        "menu.search.placeholder": "Search...",
        "menu.empty.title": "No clipboard history yet",
        "menu.privacy.enabled": "Privacy mode is enabled",
        "menu.privacy.disable": "Disable privacy mode",
        "menu.privacy.enable": "Enable privacy mode",
        "menu.action.openMainWindow": "Open Main Window",
        "menu.action.refresh": "Refresh",
        "menu.action.preferences": "Preferences...",
        "menu.action.checkUpdates": "Check for Updates...",
        "menu.action.quit": "Quit ClipBridge",

        // Main Window
        "main.search.placeholder": "Search clipboard history...",
        "main.filter.allTypes": "All Types",
        "main.filter.allApps": "All Apps",
        "main.filter.clearFilters": "Clear Filters",
        "main.contentType.text": "Text",
        "main.contentType.image": "Image",
        "main.contentType.url": "URL",
        "main.contentType.email": "Email",
        "main.contentType.file": "File",
        "main.button.clearAll": "Clear All",
        "main.button.clearAll.help": "Clear all clipboard history (except pinned items)",
        "main.empty.noHistory": "No clipboard history",
        "main.empty.noResults": "No results found",
        "main.empty.getStart": "Copy something to get started",
        "main.detail.title": "Details",
        "main.detail.content": "Content",
        "main.detail.source": "Source",
        "main.detail.created": "Created",
        "main.detail.status": "Status",
        "main.detail.status.pinned": "Pinned",
        "main.detail.hash": "Hash",
        "main.detail.loadImageFailed": "Unable to load image",
        "main.welcome.statistics": "Statistics",
        "main.welcome.totalItems": "Total Items",
        "main.welcome.shortcuts": "Keyboard Shortcuts",
        "main.welcome.shortcut.showHide": "Show/Hide Window",
        "main.welcome.shortcut.quickPaste": "Quick Paste Latest",
        "main.welcome.shortcut.quickPasteItem": "Quick Paste Item 1-9",
        "main.welcome.shortcut.clearHistory": "Clear History",
        "main.welcome.shortcut.togglePrivacy": "Toggle Privacy Mode",
        "main.welcome.tips": "Tips",
        "main.welcome.tip.clickItem": "Click on any item to view details",
        "main.welcome.tip.pinImportant": "Pin important items to keep them",
        "main.welcome.tip.useClearHistory": "Use Clear History button to clean up",
        "main.welcome.tip.pinnedPreserved": "Pinned items are preserved during clear",
        "main.welcome.tip.rightClickOptions": "Right-click for more options",

        // Context Menu
        "context.copy": "Copy",
        "context.pin": "Pin",
        "context.unpin": "Unpin",
        "context.delete": "Delete",

        // Tooltips
        "tooltip.copy": "Copy",
        "tooltip.pin": "Pin",
        "tooltip.unpin": "Unpin",
        "tooltip.delete": "Delete",

        // Clear History
        "clear.title": "Clear All History?",
        "clear.message": "This will delete all unpinned clipboard items. This action cannot be undone.",
        "clear.confirmSheet.title": "Confirm Deletion",
        "clear.confirmSheet.message": "%d items will be deleted, %d pinned items will be preserved.",
        "clear.confirmSheet.instruction": "Type DELETE to confirm you want to clear all history.",
        "clear.confirmSheet.typeDelete": "Type DELETE",
        "clear.success.title": "Success",
        "clear.success.message": "Cleared %d items from history.\\n%d pinned items preserved.",
        "clear.error.title": "Error",
        "clear.error.message": "Failed to clear history. Please try again.",

        // Settings
        "settings.title": "Preferences",
        "settings.general": "General",
        "settings.language": "Language",
        "settings.language.description": "Choose the display language for the app",
        "settings.about": "About",
        "settings.about.version": "Version",

        // Category Management
        "category.title": "Category Management",
        "category.add": "Add Category",
        "category.edit": "Edit Category",
        "category.delete": "Delete Category",
        "category.name": "Category Name",
        "category.color": "Color",
        "category.assign": "Assign",
        "category.noCategories": "No categories",
        "category.createFirst": "Create categories to organize clipboard items",
        "category.maxLimit": "Maximum number of categories (20) reached",
        "category.name.empty": "Category name cannot be empty",
        "category.name.exists": "Category name already exists",
        "category.delete.confirm": "Delete Category",
        "category.delete.confirm.message": "Category '%@' is used by %d items. It will be removed from these items. Delete anyway?",
        "category.delete.confirm.simple": "Delete category '%@'?",
        "category.assigned.none": "No categories assigned",
        "category.dialog.add": "Add Category",
        "category.dialog.edit": "Edit Category",
        "category.dialog.select": "Select Categories",
        "category.dialog.assign": "Assign Categories",
        "category.noItemsInCategories": "No items in categories yet",

        // Time Ago
        "time.justNow": "Just now",
        "time.minutesAgo": "%dm",
        "time.hoursAgo": "%dh",
        "time.daysAgo": "%dd",

        // Keyboard Shortcuts
        "shortcut.showHide": "⌘⇧V",
        "shortcut.quickPaste": "⌘⇧C",
        "shortcut.quickPasteItem": "⌘⇧1-9",
        "shortcut.clearHistory": "⌘⇧K",
        "shortcut.togglePrivacy": "⌘⇧P",
    ]

    // MARK: - Traditional Chinese (zh-Hant)
    static let zhHant: [String: String] = [
        // Common
        "common.ok": "確定",
        "common.cancel": "取消",
        "common.delete": "刪除",
        "common.copy": "複製",
        "common.pin": "固定",
        "common.unpin": "取消固定",
        "common.refresh": "重新整理",
        "common.close": "關閉",
        "common.continue": "繼續",
        "common.button.save": "儲存",
        "common.button.done": "完成",

        // App Name
        "app.name": "ClipBridge",
        "app.tagline": "剪貼簿歷程記錄管理器",

        // Restart
        "restart.title": "需要重新啟動應用程式",
        "restart.message": "語言變更將在應用程式重新啟動後生效。是否立即重新啟動？",
        "restart.now": "立即重新啟動",
        "restart.later": "稍後",

        // Menu Bar
        "menu.search.placeholder": "搜尋...",
        "menu.empty.title": "暫無剪貼簿歷程",
        "menu.privacy.enabled": "隱私模式已啟用",
        "menu.privacy.disable": "停用隱私模式",
        "menu.privacy.enable": "啟用隱私模式",
        "menu.action.openMainWindow": "開啟主視窗",
        "menu.action.refresh": "重新整理",
        "menu.action.preferences": "偏好設定...",
        "menu.action.checkUpdates": "檢查更新...",
        "menu.action.quit": "結束 ClipBridge",

        // Main Window
        "main.search.placeholder": "搜尋剪貼簿歷程...",
        "main.filter.allTypes": "所有類型",
        "main.filter.allApps": "所有應用程式",
        "main.filter.clearFilters": "清除篩選",
        "main.contentType.text": "文字",
        "main.contentType.image": "圖片",
        "main.contentType.url": "連結",
        "main.contentType.email": "電子郵件",
        "main.contentType.file": "檔案",
        "main.button.clearAll": "全部清除",
        "main.button.clearAll.help": "清除所有剪貼簿歷程（保留已固定項目）",
        "main.empty.noHistory": "暫無剪貼簿歷程",
        "main.empty.noResults": "未找到結果",
        "main.empty.getStart": "複製一些內容來開始使用",
        "main.detail.title": "詳細資訊",
        "main.detail.content": "內容",
        "main.detail.source": "來源",
        "main.detail.created": "建立時間",
        "main.detail.status": "狀態",
        "main.detail.status.pinned": "已固定",
        "main.detail.hash": "雜湊值",
        "main.detail.loadImageFailed": "無法載入圖片",
        "main.welcome.statistics": "統計",
        "main.welcome.totalItems": "總項目數",
        "main.welcome.shortcuts": "鍵盤快捷鍵",
        "main.welcome.shortcut.showHide": "顯示/隱藏視窗",
        "main.welcome.shortcut.quickPaste": "快速貼上最新項目",
        "main.welcome.shortcut.quickPasteItem": "快速貼上項目 1-9",
        "main.welcome.shortcut.clearHistory": "清除歷程",
        "main.welcome.shortcut.togglePrivacy": "切換隱私模式",
        "main.welcome.tips": "提示",
        "main.welcome.tip.clickItem": "點擊任意項目查看詳細資訊",
        "main.welcome.tip.pinImportant": "固定重要項目以保留",
        "main.welcome.tip.useClearHistory": "使用清除歷程按鈕清理",
        "main.welcome.tip.pinnedPreserved": "清除時已固定項目會被保留",
        "main.welcome.tip.rightClickOptions": "右鍵點擊查看更多選項",

        // Context Menu
        "context.copy": "複製",
        "context.pin": "固定",
        "context.unpin": "取消固定",
        "context.delete": "刪除",

        // Tooltips
        "tooltip.copy": "複製",
        "tooltip.pin": "固定",
        "tooltip.unpin": "取消固定",
        "tooltip.delete": "刪除",

        // Clear History
        "clear.title": "清除所有歷程？",
        "clear.message": "這將刪除所有未固定的剪貼簿項目。此操作無法復原。",
        "clear.confirmSheet.title": "確認刪除",
        "clear.confirmSheet.message": "將刪除 %d 個項目，保留 %d 個已固定項目。",
        "clear.confirmSheet.instruction": "輸入 DELETE 以確認清除所有歷程。",
        "clear.confirmSheet.typeDelete": "輸入 DELETE",
        "clear.success.title": "成功",
        "clear.success.message": "已從歷程中清除 %d 個項目。\\n保留了 %d 個已固定項目。",
        "clear.error.title": "錯誤",
        "clear.error.message": "清除歷程失敗。請重試。",

        // Settings
        "settings.title": "偏好設定",
        "settings.general": "一般",
        "settings.language": "語言",
        "settings.language.description": "選擇應用程式顯示語言",
        "settings.about": "關於",
        "settings.about.version": "版本",

        // Time Ago
        "time.justNow": "剛剛",
        "time.minutesAgo": "%d分鐘",
        "time.hoursAgo": "%d小時",
        "time.daysAgo": "%d天",

        // Keyboard Shortcuts
        "shortcut.showHide": "⌘⇧V",
        "shortcut.quickPaste": "⌘⇧C",
        "shortcut.quickPasteItem": "⌘⇧1-9",
        "shortcut.clearHistory": "⌘⇧K",
        "shortcut.togglePrivacy": "⌘⇧P",
    ]

    // MARK: - Japanese (ja)
    static let ja: [String: String] = [
        // Common
        "common.ok": "OK",
        "common.cancel": "キャンセル",
        "common.delete": "削除",
        "common.copy": "コピー",
        "common.pin": "ピン留め",
        "common.unpin": "ピン留め解除",
        "common.refresh": "更新",
        "common.close": "閉じる",
        "common.continue": "続行",
        "common.button.save": "保存",
        "common.button.done": "完了",

        // App Name
        "app.name": "ClipBridge",
        "app.tagline": "クリップボード履歴マネージャー",

        // Restart
        "restart.title": "アプリケーションの再起動が必要です",
        "restart.message": "言語の変更は、アプリケーションの再起動後に有効になります。今すぐ再起動しますか？",
        "restart.now": "今すぐ再起動",
        "restart.later": "後で",

        // Menu Bar
        "menu.search.placeholder": "検索...",
        "menu.empty.title": "クリップボード履歴はまだありません",
        "menu.privacy.enabled": "プライベートモードが有効です",
        "menu.privacy.disable": "プライベートモードを無効にする",
        "menu.privacy.enable": "プライベートモードを有効にする",
        "menu.action.openMainWindow": "メインウィンドウを開く",
        "menu.action.refresh": "更新",
        "menu.action.preferences": "環境設定...",
        "menu.action.checkUpdates": "アップデートを確認...",
        "menu.action.quit": "ClipBridgeを終了",

        // Main Window
        "main.search.placeholder": "クリップボード履歴を検索...",
        "main.filter.allTypes": "すべてのタイプ",
        "main.filter.allApps": "すべてのアプリ",
        "main.filter.clearFilters": "フィルタをクリア",
        "main.contentType.text": "テキスト",
        "main.contentType.image": "画像",
        "main.contentType.url": "URL",
        "main.contentType.email": "メール",
        "main.contentType.file": "ファイル",
        "main.button.clearAll": "すべてクリア",
        "main.button.clearAll.help": "すべてのクリップボード履歴をクリア（ピン留めされたアイテムを除く）",
        "main.empty.noHistory": "クリップボード履歴はありません",
        "main.empty.noResults": "結果が見つかりません",
        "main.empty.getStart": "何かをコピーして開始してください",
        "main.detail.title": "詳細",
        "main.detail.content": "コンテンツ",
        "main.detail.source": "ソース",
        "main.detail.created": "作成日時",
        "main.detail.status": "ステータス",
        "main.detail.status.pinned": "ピン留め済み",
        "main.detail.hash": "ハッシュ",
        "main.detail.loadImageFailed": "画像を読み込めません",
        "main.welcome.statistics": "統計",
        "main.welcome.totalItems": "総アイテム数",
        "main.welcome.shortcuts": "キーボードショートカット",
        "main.welcome.shortcut.showHide": "ウィンドウの表示/非表示",
        "main.welcome.shortcut.quickPaste": "最新のアイテムをクイックペースト",
        "main.welcome.shortcut.quickPasteItem": "アイテム1-9をクイックペースト",
        "main.welcome.shortcut.clearHistory": "履歴をクリア",
        "main.welcome.shortcut.togglePrivacy": "プライベートモードの切り替え",
        "main.welcome.tips": "ヒント",
        "main.welcome.tip.clickItem": "アイテムをクリックして詳細を表示",
        "main.welcome.tip.pinImportant": "重要なアイテムをピン留めして保持",
        "main.welcome.tip.useClearHistory": "履歴をクリアボタンを使用してクリア",
        "main.welcome.tip.pinnedPreserved": "ピン留めされたアイテムはクリア時に保持されます",
        "main.welcome.tip.rightClickOptions": "右クリックでその他のオプションを表示",

        // Context Menu
        "context.copy": "コピー",
        "context.pin": "ピン留め",
        "context.unpin": "ピン留め解除",
        "context.delete": "削除",

        // Tooltips
        "tooltip.copy": "コピー",
        "tooltip.pin": "ピン留め",
        "tooltip.unpin": "ピン留め解除",
        "tooltip.delete": "削除",

        // Clear History
        "clear.title": "すべての履歴をクリアしますか？",
        "clear.message": "ピン留めされていないすべてのクリップボードアイテムが削除されます。この操作は元に戻せません。",
        "clear.confirmSheet.title": "削除の確認",
        "clear.confirmSheet.message": "%d個のアイテムが削除され、%d個のピン留めされたアイテムが保持されます。",
        "clear.confirmSheet.instruction": "すべての履歴をクリアすることを確認するにはDELETEと入力してください。",
        "clear.confirmSheet.typeDelete": "DELETEと入力",
        "clear.success.title": "成功",
        "clear.success.message": "履歴から%d個のアイテムをクリアしました。\\n%d個のピン留めされたアイテムが保持されました。",
        "clear.error.title": "エラー",
        "clear.error.message": "履歴のクリアに失敗しました。もう一度お試しください。",

        // Settings
        "settings.title": "環境設定",
        "settings.general": "一般",
        "settings.language": "言語",
        "settings.language.description": "アプリの表示言語を選択",
        "settings.about": "について",
        "settings.about.version": "バージョン",

        // Time Ago
        "time.justNow": "たった今",
        "time.minutesAgo": "%d分",
        "time.hoursAgo": "%d時間",
        "time.daysAgo": "%d日",

        // Keyboard Shortcuts
        "shortcut.showHide": "⌘⇧V",
        "shortcut.quickPaste": "⌘⇧C",
        "shortcut.quickPasteItem": "⌘⇧1-9",
        "shortcut.clearHistory": "⌘⇧K",
        "shortcut.togglePrivacy": "⌘⇧P",
    ]
}
