# Changelog

All notable changes to ClipBridge will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Full clipboard monitoring with automatic capture
- Menu bar dropdown for quick access
- Main window with history view and search
- Global keyboard shortcuts for power users
- Privacy mode to pause monitoring
- Excluded applications support (password managers)
- Sensitive content filtering
- Pin/favorite important items
- Export history to JSON/CSV
- Content type detection (text, URLs, images, emails, phone numbers, colors)
- Advanced filters (by type, source app, date range)
- Automatic image compression for large images
- Configurable storage limits
- First-launch privacy guide

### Changed
- Improved UI responsiveness with SwiftUI
- Better multi-monitor support for status bar
- Enhanced search with full-text indexing

### Fixed
- Status bar icon position across multiple displays
- Memory leaks in clipboard monitoring
- Database connection management
- Proper cleanup on app termination

## [1.0.0] - TBD

### Features
- ✅ Automatic clipboard monitoring (0.5s interval)
- ✅ Full-text search across history
- ✅ Menu bar integration with quick access
- ✅ Main window with detailed view
- ✅ Global shortcuts:
  - ⌘⇧V: Show/Hide window
  - ⌘⇧C: Quick paste
  - ⌘⇧1-9: Quick paste items 1-9
  - ⌘⇧Delete: Clear history
  - ⌘⇧P: Privacy mode
- ✅ Privacy controls:
  - Excluded applications (password managers)
  - Sensitive keyword filtering
  - Privacy mode toggle
- ✅ Pin important items
- ✅ Export to JSON/CSV
- ✅ Smart content type detection
- ✅ Image compression (>1MB)
- ✅ Configurable limits and filters
- ✅ System theme (light/dark) support

### Technical
- SQLite database with FTS5 search
- SwiftUI interface
- Carbon API for global shortcuts
- UserDefaults for settings persistence
- No network access required
- All data stored locally

### Known Limitations
- Custom shortcuts UI not yet implemented (shortcuts hardcoded)
- VoiceOver accessibility needs improvement
- Performance optimization pending
- No iCloud sync

### Minimum Requirements
- macOS 11.0 (Big Sur) or later
- 50MB disk space
- Clipboard access permission

---

## Version History Format

### Added
- New features

### Changed
- Changes in existing functionality

### Deprecated
- Soon-to-be removed features

### Removed
- Removed features

### Fixed
- Bug fixes

### Security
- Security vulnerability fixes
