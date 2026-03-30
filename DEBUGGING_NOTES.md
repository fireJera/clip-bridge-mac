# ClipBridge - 调试版本说明

## 🎉 最新改进

### 代码改进

1. **修复了Timer创建方式**
   - 使用RunLoop.main.add()确保Timer正常运行
   - 添加@objc方法用于Timer回调
   - 改进日志输出，使用NSLog代替print

2. **改进的日志系统**
   - 所有日志使用`[ClipBridge]`前缀
   - 使用NSLog确保在Xcode Console中可见
   - 添加详细的调试信息

3. **清理了重复的进程**
   - 停止所有旧实例
   - 确保只有一个实例运行

### 当前项目状态

✅ **已完成:**
- 基础项目架构
- 数据模型和数据库（SQLite + FTS5）
- 剪贴板监控服务
- 内容类型检测
- 菜单栏基础UI
- 改进的日志系统

⚠️ **待测试:**
- 剪贴板监控在Xcode中是否正常工作
- 数据库保存是否成功
- 菜单栏UI是否正确显示

📝 **待实现:**
- 菜单栏显示真实数据
- 固定/取消固定功能
- 全局快捷键
- 搜索和过滤UI
- 隐私控制功能

## 📚 文档说明

项目包含以下文档：

1. **README.md** - 项目概述
2. **TESTING.md** - 手动测试指南
3. **XCODE_GUIDE.md** - Xcode调试详细说明
4. **CHECKLIST.md** - 测试检查清单
5. **DEBUGGING_NOTES.md** - 本文档

## 🚀 在Xcode中开始调试

### 快速步骤：

1. **打开项目**
   ```bash
   cd /Users/jeremy/workspace/clip-bridge/clip-bridge-mac/ClipBridge
   open Package.swift
   ```
   或直接在Finder中双击 `Package.swift`

2. **运行应用**
   - 在Xcode中按 `Cmd+R`
   - 等待应用启动
   - 查看Console输出 (Cmd+Shift+C)

3. **测试剪贴板**
   - 打开TextEdit
   - 输入文本并按 `Cmd+C`
   - 查看Xcode Console是否显示检测日志

4. **检查结果**
   ```bash
   ./check_results.sh
   ```

## 🔍 关键调试点

### ClipboardMonitor.swift

**行19-28**: `startMonitoring()`
```swift
NSLog("[ClipBridge] Starting clipboard monitoring...")
// 设置断点这里，查看监控是否启动
```

**行43**: `checkForChanges()`
```swift
NSLog("[ClipBridge] Checking clipboard - current: \(currentChangeCount), last: \(lastChangeCount)")
// 设置断点这里，查看Timer是否触发
```

**行66**: `handleNewContent()`
```swift
NSLog("[ClipBridge] Processing text content...")
// 设置断点这里，查看内容处理逻辑
```

### DatabaseService.swift

**行~140**: `insertItem()`
```swift
// 设置断点查看数据库插入是否成功
```

## 📊 预期的日志输出

### 应用启动时：
```
[ClipBridge] Starting clipboard monitoring...
[ClipBridge] Clipboard monitor started. Initial change count: 123
[ClipBridge] Timer added to RunLoop
```

### 每次检查时（每0.5秒）：
```
[ClipBridge] Checking clipboard - current: 123, last: 123
```

### 复制内容时：
```
[ClipBridge] Checking clipboard - current: 124, last: 123
[ClipBridge] ✓ Clipboard changed! Old: 123, New: 124
[ClipBridge] Detected text: Hello World...
[ClipBridge] Processing text content...
[ClipBridge] Type: text, App: TextEdit
[ClipBridge] ✓ Saved to database: Hello World
```

## ⚠️ 常见问题

### Q1: 看不到任何日志

**解决方法:**
1. 确认Console已打开 (Cmd+Shift+C)
2. 检查scheme是否正确
3. 在`applicationDidFinishLaunching`设置断点

### Q2: 看到启动日志但没有"Checking clipboard"

**可能原因:**
- Timer没有创建成功
- RunLoop没有正常运行

**解决方法:**
1. 在`startMonitoring()`设置断点
2. 逐步执行，检查Timer对象
3. 查看RunLoop.current()的状态

### Q3: 看到"Checking clipboard"但changeCount从不改变

**可能原因:**
- 在终端中使用pbcopy，不会触发真实的剪贴板事件
- 需要在GUI应用中复制

**解决方法:**
1. 使用TextEdit、Safari等GUI应用
2. 确认复制操作成功
3. 尝试不同的内容

### Q4: changeCount改变但没有"Detected text"日志

**可能原因:**
- NSPasteboard.string(forType:) 返回nil
- 复制的内容不是文本类型

**解决方法:**
1. 在`checkForChanges()`设置断点
2. 检查pasteboard的内容类型
3. 尝试复制纯文本

## 🎯 调试策略

### 第一步: 确认应用启动

在以下位置设置断点：
- `AppDelegate.swift:25` - `applicationDidFinishLaunching`
- `ClipboardMonitor.swift:19` - `startMonitoring`

运行应用，确认断点被命中。

### 第二步: 确认Timer运行

在`ClipboardMonitor.swift:43`设置断点：
- 复制一些内容
- 观察断点是否被命中

### 第三步: 确认内容检测

如果断点命中，检查：
- `currentChangeCount` vs `lastChangeCount`
- `pasteboard.string(forType:)` 的返回值
- 内容类型是否正确

### 第四步: 确认数据库保存

在`DatabaseService.insertItem()`设置断点：
- 检查SQL语句是否正确
- 检查返回值
- 使用SQLite命令行查看数据

## 📁 项目文件

```
ClipBridge/
├── Package.swift              # Swift Package配置（在Xcode中打开这个）
├── ClipBridge/
│   ├── main.swift            # 应用入口
│   ├── AppDelegate.swift     # 应用委托
│   ├── Models/
│   │   └── ClipboardItem.swift
│   ├── Views/
│   │   └── MenuBarView.swift
│   ├── Services/
│   │   ├── ClipboardMonitor.swift    # 🔍 关键调试文件
│   │   └── DatabaseService.swift
│   └── Utils/
│       └── ContentHelper.swift
├── .build/                   # 编译输出
├── check_results.sh          # 结果检查脚本
├── manual_test.sh            # 手动测试脚本
├── XCODE_GUIDE.md            # Xcode使用指南
├── CHECKLIST.md              # 测试清单
└── README.md                 # 项目说明
```

## 🎓 学习资源

### Swift Timer相关:
- [Timer - Apple Developer](https://developer.apple.com/documentation/foundation/timer)
- [RunLoop - Apple Developer](https://developer.apple.com/documentation/foundation/runloop)

### NSPasteboard相关:
- [NSPasteboard - Apple Developer](https://developer.apple.com/documentation/appkit/nspasteboard)
- [Clipboard Programming Guide](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Clipboard/)

### SQLite相关:
- [SQLite FTS5 Documentation](https://www.sqlite.org/fts5.html)

## 📞 获取帮助

如果遇到问题：

1. 查看Console中的完整日志
2. 检查CHECKLIST.md中的常见问题
3. 使用断点逐步调试
4. 查看数据库是否有数据
5. 检查系统日志: `log show --predicate 'process == "ClipBridge"'`

## ✨ 下一步

**测试成功后:**
- 继续实施菜单栏UI显示真实数据
- 添加固定功能
- 实现全局快捷键

**如果测试失败:**
- 使用Xcode调试工具
- 添加更多日志
- 检查系统权限
- 查看macOS剪贴板权限设置

---

**最后更新**: 2026-03-30
**版本**: 0.2.0 (调试版本)
