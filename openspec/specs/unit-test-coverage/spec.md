# Unit Test Coverage

## Overview

为所有核心服务类编写完整的单元测试，确保每个类和关键方法都有测试覆盖。

## Requirements

### 1. DatabaseService 测试

覆盖所有数据库操作：

```swift
class DatabaseServiceTests: XCTestCase {
    var db: DatabaseService!

    override func setUp() {
        super.setUp()
        db = TestDataManager.createInMemoryDatabase()
    }

    override func tearDown() {
        TestDataManager.clearAllData()
        super.tearDown()
    }

    // MARK: - Save Tests
    func test_saveItem_withValidData_returnsTrue()
    func test_saveItem_withDuplicateContent_savesNewItem()
    func test_saveItem_withEmptyContent_returnsFalse()

    // MARK: - Fetch Tests
    func test_fetchItems_withNoData_returnsEmpty()
    func test_fetchItems_withLimit_returnsCorrectCount()
    func test_fetchItems_respectsPinnedItemsOrder()
    func test_fetchItems_withLargeLimit_returnsAllItems()

    // MARK: - Search Tests
    func test_searchItems_withMatchingContent_returnsResults()
    func test_searchItems_withNoMatch_returnsEmpty()
    func test_searchItems_caseInsensitive_worksCorrectly()

    // MARK: - Update Tests
    func test_updateItemPinned_withValidId_returnsTrue()
    func test_updateItemPinned_withInvalidId_returnsFalse()
    func test_updateItemPinned_togglesPinState()

    // MARK: - Delete Tests
    func test_deleteItem_withValidId_returnsTrue()
    func test_deleteItem_withInvalidId_returnsFalse()
    func test_deleteItem_removesFromDatabase()

    // MARK: - Bulk Delete Tests
    func test_deleteAllUnpinnedItems_withMixedItems_deletesUnpinnedOnly()
    func test_deleteAllUnpinnedItems_withOnlyPinned_deletesNothing()
    func test_deleteAllUnpinnedItems_returnsCorrectCount()
}
```

**ACCEPTANCE**: 所有 CRUD 操作有测试覆盖，包括成功和失败场景。

### 2. ClipboardMonitor 测试

测试剪贴板监控逻辑：

```swift
class ClipboardMonitorTests: XCTestCase {
    var monitor: ClipboardMonitor!
    var mockDb: MockDatabaseService!
    var mockPrivacy: MockPrivacyManager!

    override func setUp() {
        super.setUp()
        mockDb = MockDatabaseService()
        mockPrivacy = MockPrivacyManager()
        monitor = ClipboardMonitor(database: mockDb, privacy: mockPrivacy)
    }

    // MARK: - Monitoring Tests
    func test_startMonitoring_beginsPolling()
    func test_stopMonitoring_stopsPolling()
    func test_monitoringInterval_respectsSettings()

    // MARK: - Change Detection Tests
    func test_onClipboardChange_withNewContent_savesToDatabase()
    func test_onClipboardChange_withDuplicateContent_doesNotSave()
    func test_onClipboardChange_withEmptyContent_doesNotSave()

    // MARK: - Privacy Tests
    func test_onClipboardChange_inPrivacyMode_doesNotSave()
    func test_onClipboardChange_withExcludedApp_doesNotSave()
    func test_onClipboardChange_withSensitiveKeyword_doesNotSave()

    // MARK: - Source App Detection Tests
    func test_detectSourceApp_returnsAppName()
    func test_detectSourceApp_withUnknownApp_returnsUnknown()
}
```

**ACCEPTANCE**: 监控逻辑、隐私过滤、来源检测都有测试。

### 3. ContentHelper 测试

测试内容处理和类型检测：

```swift
class ContentHelperTests: XCTestCase {
    let helper = ContentHelper()

    // MARK: - Type Detection Tests
    func test_detectType_withURL_returnsURLType()
    func test_detectType_withEmail_returnsEmailType()
    func test_detectType_withFilePath_returnsFileType()
    func test_detectType_withPlainText_returnsTextType()
    func test_detectType_withLargeText_returnsTextType()

    // MARK: - Preview Generation Tests
    func test_generatePreview_withShortText_returnsFullText()
    func test_generatePreview_withLongText_truncates()
    func test_generatePreview_withURL_returnsURL()
    func test_generatePreview_withFilePath_returnsFileName()

    // MARK: - Content Validation Tests
    func test_shouldAcceptContent_withText_returnsTrue()
    func test_shouldAcceptContent_withLargeContent_returnsFalse()
    func test_shouldAcceptContent_withEmptyContent_returnsFalse()

    // MARK: - Hash Generation Tests
    func test_generateHash_withSameContent_returnsSameHash()
    func test_generateHash_withDifferentContent_returnsDifferentHash()
}
```

**ACCEPTANCE**: 内容类型检测和验证逻辑完整测试。

### 4. GlobalShortcutManager 测试

测试快捷键管理：

```swift
class GlobalShortcutManagerTests: XCTestCase {
    var manager: GlobalShortcutManager!

    override func setUp() {
        super.setUp()
        manager = GlobalShortcutManager.shared
    }

    override func tearDown() {
        manager.unregisterAllShortcuts()
        super.tearDown()
    }

    // MARK: - Registration Tests
    func test_registerAllShortcuts_registersAllCallbacks()
    func test_registerAllShortcuts_withAccessibilityPermission_succeeds()
    func test_unregisterAllShortcuts_removesAllShortcuts()

    // MARK: - Key Handling Tests
    func test_handleKeyEvent_withCmdShiftV_callsShowHideToggle()
    func test_handleKeyEvent_withCmdShiftC_callsQuickPaste()
    func test_handleKeyEvent_withCmdShift1_callsNumberKey()
    func test_handleKeyEvent_withoutModifiers_doesNothing()

    // MARK: - Callback Tests
    func test_onShowHideToggle_canBeSet()
    func test_onQuickPaste_canBeSet()
    func test_onNumberKeyPressed_canBeSet()
}
```

**ACCEPTANCE**: 快捷键注册和事件处理有测试覆盖。

### 5. PrivacyManager 测试

测试隐私控制功能：

```swift
class PrivacyManagerTests: XCTestCase {
    var manager: PrivacyManager!

    override func setUp() {
        super.setUp()
        manager = PrivacyManager.shared
        manager.excludedApps = []
        manager.sensitiveKeywords = []
    }

    // MARK: - Privacy Mode Tests
    func test_togglePrivacyMode_changesState()
    func test_shouldMonitor_withPrivacyModeDisabled_returnsTrue()
    func test_shouldMonitor_withPrivacyModeEnabled_returnsFalse()

    // MARK: - Excluded Apps Tests
    func test_shouldMonitor_withExcludedApp_returnsFalse()
    func test_addExcludedApp_addsToList()
    func test_removeExcludedApp_removesFromList()
    func test_excludedApps_defaultsIncludePasswordManagers()

    // MARK: - Sensitive Content Tests
    func test_shouldSave_withSensitiveKeyword_returnsFalse()
    func test_shouldSave_withCleanContent_returnsTrue()
    func test_addSensitiveKeyword_addsToList()
    func test_sensitiveKeywords_caseInsensitive()

    // MARK: - Data Export Tests
    func test_exportToJSON_createsValidFile()
    func test_exportToCSV_createsValidFile()

    // MARK: - Bulk Clear Tests
    func test_clearAllHistoryWithConfirmation_deletesUnpinnedItems()
    func test_clearAllHistoryWithConfirmation_preservesPinnedItems()
}
```

**ACCEPTANCE**: 隐私模式、排除应用、敏感内容过滤有完整测试。

### 6. 测试覆盖率目标

- **DatabaseService**: 90%+（核心数据操作）
- **ClipboardMonitor**: 85%+（监控逻辑）
- **ContentHelper**: 80%+（内容处理）
- **GlobalShortcutManager**: 75%+（快捷键）
- **PrivacyManager**: 85%+（隐私控制）
- **整体覆盖率**: 80%+

### 7. 测试质量标准

每个测试必须：
1. 独立运行，不依赖其他测试
2. 使用 setUp/tearDown 正确清理资源
3. 有清晰的测试文档注释
4. 测试命名遵循规范
5. 使用 mock 对象隔离外部依赖

## Acceptance Criteria

- [ ] 所有核心服务类有完整的单元测试
- [ ] 测试覆盖所有公共方法
- [ ] 测试覆盖成功和失败场景
- [ ] 测试覆盖边界条件
- [ ] 测试使用 mock 对象隔离依赖
- [ ] 整体测试覆盖率达到 80%+
