# TDD Testing Framework

## Overview

建立完整的测试基础设施，包括测试工具类、mock 对象、测试数据工厂，为遵循 TDD 开发流程提供基础支持。

## Requirements

### 1. 测试辅助工具

#### 1.1 ClipboardTestHelper

提供一个测试辅助类，用于模拟剪贴板操作：

```swift
class ClipboardTestHelper {
    // 模拟剪贴板内容变化
    static func simulateClipboardChange(to content: String)

    // 模拟剪贴板图片变化
    static func simulateClipboardImageChange(to image: NSImage)

    // 清空剪贴板
    static func clearClipboard()

    // 等待剪贴板变化（异步测试用）
    static func waitForChange(timeout: TimeInterval) -> Bool
}
```

**WHY**: 真实剪贴板操作需要模拟，避免测试互相干扰。

#### 1.2 TestDataManager

提供测试专用的数据管理：

```swift
class TestDataManager {
    // 创建内存数据库实例
    static func createInMemoryDatabase() -> DatabaseService

    // 清空所有数据
    static func clearAllData()

    // 插入测试数据
    static func insertTestItems(count: Int) -> [ClipboardItem]
}
```

**WHY**: 测试应该使用独立的内存数据库，不影响真实数据。

#### 1.3 AwaitHelper

异步测试辅助：

```swift
class AwaitHelper {
    // 等待通知
    static func waitForNotification(
        _ name: Notification.Name,
        timeout: TimeInterval = 1.0
    ) throws

    // 等待条件满足
    static func waitFor(
        _ condition: @escaping () -> Bool,
        timeout: TimeInterval = 1.0
    ) throws

    // 等待异步操作完成
    static func waitForAsync(
        _ block: (@escaping () -> Void)?
    )
}
```

**WHY**: 剪贴板监控和通知是异步的，需要等待机制。

### 2. Mock 和协议抽象

#### 2.1 数据库协议

定义数据库协议以支持 mock：

```swift
protocol DatabaseServiceProtocol {
    func saveItem(_ item: ClipboardItem) -> Bool
    func fetchItems(limit: Int) -> [ClipboardItem]
    func searchItems(_ query: String, limit: Int) -> [ClipboardItem]
    func updateItemPinned(id: Int64, isPinned: Bool) -> Bool
    func deleteItem(id: Int64) -> Bool
    func deleteAllUnpinnedItems() -> Int
}
```

**WHY**: 使 DatabaseService 可替换为测试替身。

#### 2.2 Mock 数据库

```swift
class MockDatabaseService: DatabaseServiceProtocol {
    var savedItems: [ClipboardItem] = []
    var shouldReturnError = false

    func saveItem(_ item: ClipboardItem) -> Bool {
        if shouldReturnError { return false }
        savedItems.append(item)
        return true
    }
    // ... 其他方法
}
```

**WHY**: 单元测试需要可控的依赖，避免真实数据库操作。

#### 2.3 监控器协议

```swift
protocol ClipboardMonitorDelegate: AnyObject {
    func clipboardDidChange(_ content: String, sourceApp: String)
}
```

**WHY**: 使 ClipboardMonitor 可测试，注入测试 delegate。

### 3. 测试数据工厂

#### 3.1 ClipboardItemFactory

```swift
class ClipboardItemFactory {
    static func create(
        content: String = "test content",
        contentType: ContentType = .text,
        sourceApp: String = "TestApp",
        preview: String? = nil,
        isPinned: Bool = false
    ) -> ClipboardItem

    static func createBatch(
        count: Int,
        startingFrom: Int = 1
    ) -> [ClipboardItem]

    static func createPinned() -> ClipboardItem

    static func createWithTimestamp(
        daysAgo: Int
    ) -> ClipboardItem
}
```

**WHY**: 快速创建测试数据，保持测试简洁。

### 4. 测试配置

#### 4.1 测试超时配置

- 单元测试超时: 1 秒
- 集成测试超时: 3 秒
- 异步等待超时: 2 秒

**WHY**: 避免测试无限等待，快速失败。

#### 4.2 测试数据库配置

- 使用内存 SQLite 数据库 (`:memory:`)
- 每个测试前清空数据
- 不写入真实数据库文件

**WHY**: 测试隔离，速度快。

### 5. TDD 工作流指导

#### 5.1 红绿重构循环

1. **红**: 编写失败的测试，描述期望行为
2. **绿**: 编写最少代码使测试通过
3. **重构**: 优化代码，保持测试通过

**REQUIREMENT**: 所有新功能必须先编写测试。

#### 5.2 测试命名规范

```swift
func test_<功能>_<场景>_<期望结果>()

// 示例
func test_saveItem_withValidContent_returnsTrue()
func test_fetchItems_withLimit_returnsCorrectCount()
func test_deleteItem_withInvalidId_returnsFalse()
```

**WHY**: 清晰的测试命名既是文档也是规范。

### 6. 测试组织结构

```
ClipBridgeTests/
├── Helpers/
│   ├── ClipboardTestHelper.swift
│   ├── TestDataManager.swift
│   ├── AwaitHelper.swift
│   └── ClipboardItemFactory.swift
├── Mocks/
│   ├── MockDatabaseService.swift
│   ├── MockPrivacyManager.swift
│   └── MockNotificationCenter.swift
├── Services/
│   ├── DatabaseServiceTests.swift
│   ├── ClipboardMonitorTests.swift
│   ├── ContentHelperTests.swift
│   ├── GlobalShortcutManagerTests.swift
│   └── PrivacyManagerTests.swift
└── Integration/
    ├── ClipboardToDatabaseTests.swift
    └── ShortcutTriggerTests.swift
```

**WHY**: 清晰的目录结构，易于维护。

## Acceptance Criteria

- [ ] 所有测试工具类创建完成
- [ ] Mock 对象通过协议定义
- [ ] 测试数据工厂支持快速创建测试数据
- [ ] 异步测试辅助工具正常工作
- [ ] 测试使用内存数据库，不影响真实数据
- [ ] TDD 工作流文档建立
- [ ] 测试目录结构清晰
