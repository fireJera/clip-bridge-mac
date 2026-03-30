# ClipBridge 手动测试指南

## 快速开始

### 1. 启动应用测试模式

```bash
./manual_test.sh
```

这个脚本会：
- ✅ 清理旧数据
- ✅ 启动 ClipBridge 应用
- ✅ 显示详细的测试步骤
- ✅ 提供实时日志监控

### 2. 测试剪贴板监控

应用启动后，按照以下步骤测试：

#### 测试 A: 普通文本
1. 打开 TextEdit (Spotlight搜索 "TextEdit")
2. 输入一些文本，例如：`Hello World 这是测试`
3. 选择文本，按 `Cmd+C` 复制
4. 等待 2 秒

#### 测试 B: URL
1. 打开 Safari 或 Chrome
2. 在地址栏复制一个 URL (例如 `https://github.com`)
3. 按 `Cmd+C`
4. 等待 2 秒

#### 测试 C: 邮箱地址
1. 复制这个邮箱：`test@example.com`
2. 按 `Cmd+C`
3. 等待 2 秒

#### 测试 D: 颜色代码
1. 复制这个颜色代码：`#FF5733`
2. 按 `Cmd+C`
3. 等待 2 秒

### 3. 检查结果

在新终端窗口运行：

```bash
./check_results.sh
```

或者使用 SQLite 命令：

```bash
sqlite3 ~/Documents/ClipBridge.sqlite "SELECT * FROM clipboard_items;"
```

## 预期结果

### 如果一切正常：

✅ **菜单栏图标**: 菜单栏右上角应该显示剪贴板图标 📋

✅ **数据库记录**: 每次复制后，数据库应该增加一条记录

✅ **内容类型识别**:
- 普通文本 → `text`
- URL (https://...) → `url`
- 邮箱 (xxx@xxx) → `email`
- 颜色代码 (#XXX) → `color`

✅ **来源应用**: 记录显示来源应用名称

### 如果没有记录：

🔍 **检查项**:

1. **应用是否在运行？**
   ```bash
   ps aux | grep ClipBridge | grep -v grep
   ```

2. **查看应用日志**:
   ```bash
   tail -f /tmp/clipbridge_stdout.log
   ```

3. **查看系统日志**:
   ```bash
   log stream --predicate 'process == "ClipBridge"' --level debug
   ```

4. **数据库文件是否存在？**
   ```bash
   ls -la ~/Documents/ClipBridge.sqlite
   ```

## 菜单栏测试

点击菜单栏的剪贴板图标，应该看到：
- 快速访问菜单
- 搜索框
- "打开主界面" 和 "偏好设置" 按钮

## 调试技巧

### 查看实时日志
```bash
# 方法 1: 查看标准输出
tail -f /tmp/clipbridge_stdout.log

# 方法 2: 查看系统日志
log stream --predicate 'subsystem == "com.clipbridge.app"'
```

### 查看数据库原始数据
```bash
sqlite3 ~/Documents/ClipBridge.sqlite

# 在 SQLite 提示符下：
.tables
SELECT * FROM clipboard_items ORDER BY created_at DESC LIMIT 5;
SELECT COUNT(*) FROM clipboard_items;
.schema clipboard_items
.quit
```

### 重启应用
```bash
# 停止应用
pkill ClipBridge

# 重新启动
./manual_test.sh
```

## 已知限制

当前版本的限制：
- ⚠️ 需要手动粘贴到应用（Cmd+V）功能未实现
- ⚠️ 菜单栏显示最近记录功能待完善
- ⚠️ 全局快捷键未实现
- ⚠️ 固定功能未实现

## 测试检查清单

- [ ] 应用成功启动
- [ ] 菜单栏图标显示
- [ ] 点击图标可以看到菜单
- [ ] 复制文本后有数据库记录
- [ ] URL 被正确识别为 `url` 类型
- [ ] 邮箱被正确识别为 `email` 类型
- [ ] 颜色代码被正确识别为 `color` 类型
- [ ] 来源应用被正确记录
- [ ] 时间戳正确
- [ ] 可以点击菜单栏图标

## 报告问题

如果遇到问题，请收集以下信息：

1. 应用日志: `/tmp/clipbridge_stdout.log`
2. 系统日志: `log show --predicate 'process == "ClipBridge"' --last 5m`
3. 数据库导出:
   ```bash
   cp ~/Documents/ClipBridge.sqlite ~/Desktop/clipbridge_debug.sqlite
   ```
4. 系统版本: `sw_vers`

## 下一步

测试成功后，可以继续实施：
- 完善菜单栏UI显示真实数据
- 实现固定/取消固定功能
- 添加全局快捷键
- 实现搜索和过滤UI
