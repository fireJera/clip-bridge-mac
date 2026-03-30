# ClipBridge 测试检查清单

## ✅ 准备工作

- [ ] 停止所有运行中的ClipBridge实例
  ```bash
  killall ClipBridge
  ```

- [ ] 清理旧数据库
  ```bash
  rm -f ~/Documents/ClipBridge.sqlite
  ```

- [ ] 确认项目已编译
  ```bash
  swift build
  ```

## 📝 Xcode调试模式

### 在Xcode中打开

- [ ] 在Finder中找到 `Package.swift`
- [ ] 双击在Xcode中打开
- [ ] 等待Xcode加载项目

### 运行配置

- [ ] 选择Scheme: "ClipBridge"
- [ ] 确认运行目标是 "My Mac"
- [ ] 打开Debug Area (Cmd+Shift+Y)
- [ ] 打开Console (Cmd+Shift+C)

### 设置断点（可选）

- [ ] 在 `ClipboardMonitor.swift:19` 设置断点
  - 位置: `startMonitoring()` 函数开始
- [ ] 在 `ClipboardMonitor.swift:43` 设置断点
  - 位置: `checkForChanges()` 函数开始
- [ ] 在 `ClipboardMonitor.swift:66` 设置断点
  - 位置: `handleNewContent()` 函数开始

## ▶️ 运行测试

### 启动应用

- [ ] 在Xcode中按 `Cmd+R` 运行
- [ ] 观察Console输出

**预期看到的日志:**
```
[ClipBridge] Starting clipboard monitoring...
[ClipBridge] Clipboard monitor started. Initial change count: X
[ClipBridge] Timer added to RunLoop
```

- [ ] 确认应用在运行
  - Xcode顶部显示Running状态
  - 菜单栏显示剪贴板图标

### 测试剪贴板监控

**测试1: 普通文本**
- [ ] 打开TextEdit
- [ ] 输入: `Hello World 测试文本`
- [ ] 选择文本
- [ ] 按 `Cmd+C` 复制
- [ ] 等待2-3秒

**预期Console输出:**
```
[ClipBridge] Checking clipboard - current: X+1, last: X
[ClipBridge] ✓ Clipboard changed! Old: X, New: X+1
[ClipBridge] Detected text: Hello World 测试文本...
[ClipBridge] Processing text content...
[ClipBridge] Type: text, App: TextEdit
[ClipBridge] ✓ Saved to database: Hello World 测试文本
```

**测试2: URL**
- [ ] 在浏览器地址栏复制: `https://github.com`
- [ ] 按 `Cmd+C`
- [ ] 等待2-3秒

**预期Console输出:**
```
[ClipBridge] Detected text: https://github.com...
[ClipBridge] Type: url, App: Safari
[ClipBridge] ✓ Saved to database: https://github.com
```

**测试3: 邮箱**
- [ ] 复制: `test@example.com`
- [ ] 等待2-3秒

**预期Console输出:**
```
[ClipBridge] Type: email, App: ...
[ClipBridge] ✓ Saved to database: test@example.com
```

**测试4: 颜色代码**
- [ ] 复制: `#FF5733`
- [ ] 等待2-3秒

**预期Console输出:**
```
[ClipBridge] Type: color, App: ...
[ClipBridge] ✓ Saved to database: #FF5733
```

## 🔍 检查结果

### 在终端运行检查脚本

```bash
cd /Users/jeremy/workspace/clip-bridge/clip-bridge-mac/ClipBridge
./check_results.sh
```

- [ ] 脚本显示记录总数 > 0
- [ ] 显示最近的剪贴板记录
- [ ] 类型识别正确 (text, url, email, color)
- [ ] 来源应用正确显示
- [ ] 时间戳正确

### 手动检查数据库

```bash
sqlite3 ~/Documents/ClipBridge.sqlite \
  "SELECT content_type, preview, source_app,
          datetime(created_at, 'unixepoch', 'localtime')
   FROM clipboard_items
   ORDER BY created_at DESC;"
```

- [ ] 查询返回结果
- [ ] 内容与复制的一致
- [ ] 字段值正确

## 🐛 调试问题

### 如果看不到启动日志

**检查项:**
- [ ] 确认Console已打开 (Cmd+Shift+C)
- [ ] 确认选择了正确的scheme
- [ ] 尝试Clean Build (Cmd+Shift+K)
- [ ] 检查`applicationDidFinishLaunching`是否被调用

**解决方法:**
- 在 `AppDelegate.swift:25` 设置断点
- 检查应用是否正常启动

### 如果看到"Checking clipboard"但从不检测到变化

**检查项:**
- [ ] 在GUI应用中复制（不是终端）
- [ ] 确认复制操作成功（Cmd+V验证）
- [ ] 查看changeCount值是否改变

**解决方法:**
- 在 `checkForChanges()` 设置断点
- 查看 `currentChangeCount` 和 `lastChangeCount` 的值
- 尝试在不同应用中复制

### 如果检测到变化但数据库为空

**检查项:**
- [ ] 查看是否有"Saved to database"日志
- [ ] 检查数据库文件是否存在
  ```bash
  ls -la ~/Documents/ClipBridge.sqlite
  ```
- [ ] 检查文件权限

**解决方法:**
- 在 `DatabaseService.insertItem()` 设置断点
- 检查SQLite错误
- 查看返回值

### 如果看到两个菜单栏图标

**原因:** 多个实例在运行

**解决方法:**
```bash
# 停止所有实例
killall ClipBridge

# 在Xcode中点击Stop按钮

# 确认只有一个实例
ps aux | grep ClipBridge | grep -v grep
```

## 📊 性能检查

在测试过程中注意：

- [ ] 内存占用 < 30MB
  - 在Xcode中使用Instruments工具检查

- [ ] 监控延迟 < 100ms
  - 查看"Checking clipboard"日志间隔

- [ ] 数据库查询 < 500ms
  - 观察保存操作的响应时间

## ✨ 成功标准

测试成功的标志：

✅ **应用启动**
- Console显示启动日志
- 菜单栏显示图标

✅ **剪贴板监控**
- 每次复制后Console显示检测日志
- changeCount正确递增

✅ **内容保存**
- 数据库记录增加
- 类型识别正确
- 来源应用记录正确

✅ **无错误**
- Console无错误或警告
- 应用稳定运行

## 🎯 下一步

测试通过后，可以继续实施：

1. 完善菜单栏UI - 显示真实数据
2. 实现固定/取消固定功能
3. 添加全局快捷键
4. 实现搜索和过滤功能
5. 实现隐私控制功能

## 📝 记录测试结果

测试日期: ___________

测试者: ___________

macOS版本: `sw_vers`

结果:
- [ ] 通过 - 所有功能正常
- [ ] 部分通过 - 列出问题: ___________________
- [ ] 未通过 - 需要修复

备注:
_____________________________________________
_____________________________________________
_____________________________________________
