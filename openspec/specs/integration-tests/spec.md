# Integration Tests

## Overview

为关键的用户流程编写集成测试，验证多个组件协作是否正常。

## Requirements

### 1. 剪贴板监控到数据库流程

测试完整的剪贴板捕获和保存流程：

```swift
class ClipboardToDatabaseIntegrationTests: XCTestCase {
    var monitor: ClipboardMonitor!
    var db: DatabaseService!
    var privacy: PrivacyManager!

    override func setUp() {
        super.setUp()
        db = TestDataManager.createInMemoryDatabase()
        privacy = PrivacyManager.shared
        privacy.excludedApps = []
        privacy.sensitiveKeywords = []
        privacy.privacyModeEnabled = false

        monitor = ClipboardMonitor(database: db, privacy: privacy)
        monitor.startMonitoring()
    }

    override func tearDown() {
        monitor.stopMonitoring()
        TestDataManager.clearAllData()
        super.tearDown()
    }

    // MARK: - Complete Flow Tests
    func test_clipboardChangeToDatabase_contentSaved() {
        // 1. 模拟剪贴板变化
        ClipboardTestHelper.simulateClipboardChange(to: "test content")

        // 2. 等待监控器处理
        try? AwaitHelper.waitFor({ self.db.fetchItems(limit: 1).count > 0 }, timeout: 2.0)

        // 3. 验证数据保存
        let items = db.fetchItems(limit: 10)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.content, "test content")
    }

    func test_duplicateContent_notSavedTwice() {
        // 1. 第一次复制
        ClipboardTestHelper.simulateClipboardChange(to: "test")

        // 2. 等待保存
        try? AwaitHelper.waitFor({ self.db.fetchItems(limit: 1).count > 0 })

        // 3. 第二次复制相同内容
        ClipboardTestHelper.simulateClipboardChange(to: "test")

        // 4. 验证只保存了一次
        let items = db.fetchItems(limit: 10)
        XCTAssertEqual(items.count, 1)
    }

    func test_privacyMode_contentNotSaved() {
        // 1. 启用隐私模式
        privacy.privacyModeEnabled = true

        // 2. 模拟剪贴板变化
        ClipboardTestHelper.simulateClipboardChange(to: "sensitive content")

        // 3. 等待并验证未保存
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let items = self.db.fetchItems(limit: 10)
            XCTAssertEqual(items.count, 0)
        }
    }
}
```

**ACCEPTANCE**: 剪贴板到数据库的完整流程有集成测试验证。

### 2. 快捷键触发流程

测试全局快捷键触发到操作执行：

```swift
class ShortcutTriggerIntegrationTests: XCTestCase {
    var manager: GlobalShortcutManager!
    var windowShown = false
    var pastedItem: ClipboardItem?

    override func setUp() {
        super.setUp()
        manager = GlobalShortcutManager.shared

        // 设置回调
        manager.onShowHideToggle = {
            self.windowShown.toggle()
        }

        manager.onQuickPaste = { index in
            let db = TestDataManager.createInMemoryDatabase()
            let items = db.fetchItems(limit: 9)
            if let index = index, index <= items.count {
                self.pastedItem = items[index - 1]
            }
        }

        manager.registerAllShortcuts()
    }

    override func tearDown() {
        manager.unregisterAllShortcuts()
        super.tearDown()
    }

    // MARK: - Shortcut Trigger Tests
    func test_cmdShiftV_togglesMainWindow() {
        // 模拟快捷键事件
        // (需要手动触发或使用 CGEvent)
        // 验证回调被调用
    }

    func test_quickPasteWithDatabase_pastesCorrectItem() {
        // 1. 准备测试数据
        let db = TestDataManager.createInMemoryDatabase()
        let items = ClipboardItemFactory.createBatch(count: 5)
        items.forEach { db.saveItem($0) }

        // 2. 触发快捷键
        // (需要实际的事件模拟)

        // 3. 验证粘贴了正确的项目
        XCTAssertNotNil(pastedItem)
    }
}
```

**ACCEPTANCE**: 快捷键到操作的流程有测试覆盖。

**NOTE**: 快捷键集成测试可能需要在真实环境中运行，因为涉及系统事件。

### 3. 内容处理到数据库流程

测试内容检测、预览生成到保存：

```swift
class ContentProcessingIntegrationTests: XCTestCase {
    var db: DatabaseService!
    var privacy: PrivacyManager!

    override func setUp() {
        super.setUp()
        db = TestDataManager.createInMemoryDatabase()
        privacy = PrivacyManager.shared
    }

    func test_urlContent_typeDetectedAndSaved() {
        // 1. 模拟复制 URL
        let url = "https://example.com"
        ClipboardTestHelper.simulateClipboardChange(to: url)

        // 2. 等待保存
        try? AwaitHelper.waitFor({ self.db.fetchItems(limit: 1).count > 0 })

        // 3. 验证类型和预览
        let item = db.fetchItems(limit: 1).first
        XCTAssertEqual(item?.contentType, .url)
        XCTAssertEqual(item?.preview, url)
    }

    func test_largeContent_previewTruncated() {
        // 1. 模拟复制大段文本
        let largeText = String(repeating: "a", count: 1000)
        ClipboardTestHelper.simulateClipboardChange(to: largeText)

        // 2. 验证预览被截断
        let item = db.fetchItems(limit: 1).first
        XCTAssertTrue(item?.preview.count ?? 0 < 1000)
    }

    func test_sensitiveContent_filtered() {
        // 1. 添加敏感关键词
        privacy.sensitiveKeywords = ["password", "token"]

        // 2. 模拟复制敏感内容
        ClipboardTestHelper.simulateClipboardChange(to: "my password is 123")

        // 3. 验证被过滤
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let items = self.db.fetchItems(limit: 10)
            XCTAssertEqual(items.count, 0)
        }
    }
}
```

**ACCEPTANCE**: 内容处理和过滤有集成测试验证。

### 4. 通知流程测试

测试组件间通过通知通信：

```swift
class NotificationIntegrationTests: XCTestCase {
    func test_openMainWindowNotification_showsWindow() {
        // 1. 注册观察者
        var windowShown = false
        let observer = NotificationCenter.default.addObserver(
            forName: Notification.Name("TestWindowShown"),
            object: nil
        ) { _ in windowShown = true }

        // 2. 发送通知
        NotificationCenter.default.post(
            name: Notification.Name("OpenMainWindow"),
            object: nil
        )

        // 3. 验证窗口显示
        XCTAssertTrue(windowShown)

        NotificationCenter.default.removeObserver(observer)
    }

    func test_privacyModeChanged_notificationSent() {
        // 测试隐私模式切换通知
    }
}
```

**ACCEPTANCE**: 通知流程有测试验证。

### 5. 清除历史流程

测试批量清除和确认流程：

```swift
class BulkClearIntegrationTests: XCTestCase {
    var db: DatabaseService!
    var privacy: PrivacyManager!

    override func setUp() {
        super.setUp()
        db = TestDataManager.createInMemoryDatabase()
        privacy = PrivacyManager.shared

        // 准备测试数据（混合固定和非固定）
        let items = ClipboardItemFactory.createBatch(count: 10)
        items.forEach { item in
            var newItem = item
            if item.id % 2 == 0 {
                newItem.isPinned = true
            }
            _ = db.saveItem(newItem)
        }
    }

    func test_bulkClear_deletesOnlyUnpinned() async throws {
        // 1. 执行清除
        let result = try await privacy.clearAllHistoryWithConfirmation()

        // 2. 验证结果
        XCTAssertEqual(result.deletedCount, 5) // 10个中5个未固定
        XCTAssertEqual(result.preservedCount, 5) // 5个被保留

        // 3. 验证数据库状态
        let remaining = db.fetchItems(limit: 100)
        XCTAssertEqual(remaining.count, 5)
        XCTAssertTrue(remaining.allSatisfy { $0.isPinned })
    }
}
```

**ACCEPTANCE**: 批量清除流程有集成测试验证。

### 6. 测试执行要求

#### 6.1 测试隔离

- 每个集成测试使用独立的内存数据库
- 测试后清理所有状态
- 不依赖特定执行顺序

#### 6.2 异步测试

- 使用 XCTestExpectation 等待异步操作
- 设置合理的超时时间（1-3秒）
- 避免使用强制 sleep

#### 6.3 测试稳定性

- 集成测试应该稳定可重复
- 对依赖系统资源的功能添加重试
- 允许在 CI 中跳过不稳定的测试

### 7. 集成测试覆盖范围

必须覆盖的关键流程：
1. 剪贴板捕获 → 内容检测 → 数据库保存
2. 快捷键触发 → 回调执行 → 操作完成
3. 隐私过滤 → 内容被拒绝
4. 批量清除 → 确认 → 数据库更新

可选流程：
- UI 交互流程（建议手动测试）
- 性能相关测试（单独的性能测试套件）

## Acceptance Criteria

- [ ] 剪贴板到数据库流程有集成测试
- [ ] 快捷键触发流程有集成测试
- [ ] 内容处理和过滤有集成测试
- [ ] 通知流程有测试验证
- [ ] 批量清除流程有集成测试
- [ ] 所有集成测试使用内存数据库
- [ ] 集成测试可以独立运行
