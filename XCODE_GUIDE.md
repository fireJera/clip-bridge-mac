# 在Xcode中打开和调试 ClipBridge

## 方法1: 直接打开Package.swift (推荐)

1. 在Finder中打开项目文件夹：
   ```bash
   cd /Users/jeremy/workspace/clip-bridge/clip-bridge-mac/ClipBridge
   open .
   ```

2. 双击 `Package.swift` 文件
   - Xcode会自动打开Swift Package

3. 在Xcode中运行：
   - 点击scheme选择器（左上角）
   - 选择 "ClipBridge"
   - 点击 ▶️ Run按钮或按 `Cmd+R`

4. 查看日志输出：
   - 在Xcode底部，点击控制台图标 (或按 `Cmd+Shift+C`)
   - 所有NSLog输出会显示在这里

## 方法2: 使用命令行从Xcode运行

1. 打开终端，进入项目目录：
   ```bash
   cd /Users/jeremy/workspace/clip-bridge/clip-bridge-mac/ClipBridge
   ```

2. 运行应用：
   ```bash
   swift run ClipBridge
   ```

3. 在Console.app中查看日志：
   - 打开Console.app
   - 在搜索框输入: `ClipBridge`
   - 选择 "任何" 或 "调试" 级别

## Xcode调试技巧

### 设置断点

1. 打开想要调试的文件（例如 `ClipboardMonitor.swift`）
2. 点击行号左侧设置断点
3. 运行应用，当执行到断点时会暂停
4. 查看变量值在左侧的调试面板

### 查看NSLog输出

在Xcode中：
- 打开Debug Area (按 `Cmd+Shift+Y`)
- 在Console区域查看所有NSLog输出

### 常用断点位置

**ClipboardMonitor.swift:**
- `startMonitoring()` - 查看监控是否启动
- `checkForChanges()` - 查看剪贴板检查是否执行
- `handleNewContent()` - 查看内容处理逻辑

**DatabaseService.swift:**
- `insertItem()` - 查看数据库插入

### 当前应用的日志标识

所有日志都以 `[ClipBridge]` 开头，包括：
- `[ClipBridge] Starting clipboard monitoring...`
- `[ClipBridge] Checking clipboard - current: X, last: Y`
- `[ClipBridge] ✓ Clipboard changed!`
- `[ClipBridge] Detected text: ...`
- `[ClipBridge] Processing text content...`
- `[ClipBridge] Type: text, App: TextEdit`
- `[ClipBridge] ✓ Saved to database`

## 常见问题

### Q: Xcode提示"No such module 'XXX'"
**A**: 运行 `swift build` 重新编译

### Q: 应用启动但看不到日志
**A**:
1. 确保Console区域已打开 (`Cmd+Shift+C`)
2. 检查scheme是否正确
3. 尝试Clean Build Folder (`Cmd+Shift+K`)

### Q: 剪贴板变化没有被检测到
**A**:
1. 在 `checkForChanges()` 开始处设置断点
2. 复制一些文本
3. 检查断点是否命中
4. 查看Timer是否正常创建

### Q: 菜单栏没有显示图标
**A**:
1. 检查应用是否在运行 (查看Xcode顶部状态条)
2. 检查 `applicationDidFinishLaunching` 是否被调用
3. 查看Console中的错误信息

## 测试剪贴板功能

在Xcode中运行后：

1. 查看Console是否看到：
   ```
   [ClipBridge] Starting clipboard monitoring...
   [ClipBridge] Clipboard monitor started. Initial change count: X
   [ClipBridge] Timer added to RunLoop
   ```

2. 如果看到上述日志，应用已正常启动

3. 现在测试复制：
   - 打开TextEdit
   - 输入文本并按 `Cmd+C`
   - 查看Console是否出现：
     ```
     [ClipBridge] Checking clipboard - current: X+1, last: X
     [ClipBridge] ✓ Clipboard changed!
     [ClipBridge] Detected text: ...
     ```

4. 检查数据库：
   ```bash
   sqlite3 ~/Documents/ClipBridge.sqlite \
     "SELECT * FROM clipboard_items ORDER BY created_at DESC LIMIT 5;"
   ```

## 调试复选框问题

如果您在菜单栏看到**两个图标**，说明有多个实例在运行。

解决方法：
```bash
# 停止所有实例
killall ClipBridge

# 在Xcode中点击Stop按钮 (◼️)

# 确认只有一个实例
ps aux | grep ClipBridge | grep -v grep
```

然后重新在Xcode中运行。

## 项目文件位置

- **源代码**: `/Users/jeremy/workspace/clip-bridge/clip-bridge-mac/ClipBridge/`
- **数据库**: `~/Documents/ClipBridge.sqlite`
- **构建输出**: `.build/arm64-apple-macosx/debug/`

## 下一步

1. ✅ 在Xcode中打开项目
2. ✅ 运行并查看Console输出
3. ✅ 测试剪贴板复制功能
4. ✅ 设置断点调试

如果Timer仍然不工作，可能需要：
- 检查RunLoop是否正常运行
- 使用DispatchQueue替代Timer
- 添加更多调试日志
