# Localization Guide

This guide explains how to add a new language or update translations for ClipBridge.

## String Key Naming Convention

We use a hierarchical dot-separated notation for localization keys:

```
<feature>.<component>.<property>
```

### Examples

- `menu.action.copy` - Menu bar action for copying
- `main.search.placeholder` - Main window search placeholder text
- `settings.language` - Settings section title
- `common.ok` - Common UI button text

### Key Categories

1. **Common** - Reusable UI elements
   - `common.ok`, `common.cancel`, `common.delete`
   - `common.copy`, `common.pin`, `common.refresh`

2. **Menu Bar** - Menu bar specific UI
   - `menu.search.placeholder`
   - `menu.action.*` - Menu actions
   - `menu.privacy.*` - Privacy mode related

3. **Main Window** - Main window UI
   - `main.search.placeholder`
   - `main.filter.*` - Filter options
   - `main.empty.*` - Empty state messages
   - `main.detail.*` - Detail panel
   - `main.welcome.*` - Welcome panel

4. **Settings** - Settings window
   - `settings.title`
   - `settings.language`
   - `settings.about.*`

5. **Context** - Context menu items
   - `context.copy`
   - `context.pin` / `context.unpin`
   - `context.delete`

6. **Tooltip** - Help tooltips
   - `tooltip.copy`
   - `tooltip.pin` / `tooltip.unpin`

7. **Clear** - Clear history dialog
   - `clear.title`
   - `clear.message`
   - `clear.success.*`
   - `clear.error.*`

8. **Restart** - Application restart prompt
   - `restart.title`
   - `restart.message`

## Adding a New Language

### Step 1: Define the Language

Edit `ClipBridge/Utils/LocalizationManager.swift` and add the new language to the `AppLanguage` enum:

```swift
enum AppLanguage: String, CaseIterable, Identifiable {
    case simplifiedChinese = "zh-Hans"
    case english = "en"
    case traditionalChinese = "zh-Hant"
    case japanese = "ja"
    case yourLanguage = "xx"  // Add your language code here
    
    var nativeName: String {
        switch self {
        case .yourLanguage: return "Native Name"  // Add native name
        // ... existing cases
        }
    }
}
```

### Step 2: Add Translations

Edit `ClipBridge/Utils/LocalizationData.swift` and add a new static dictionary for your language:

```swift
enum LocalizationData {
    static func strings(for language: AppLanguage) -> [String: String] {
        switch language {
        // ... existing cases
        case .yourLanguage:
            return yourLanguage
        }
    }
    
    static let yourLanguage: [String: String] = [
        // Add all translation keys here
        "common.ok": "Translation for OK",
        "common.cancel": "Translation for Cancel",
        // ... continue for all keys
    ]
}
```

### Step 3: Update Language Detection (Optional)

If you want automatic detection based on system language, update the `detectSystemLanguage()` function in `LocalizationManager.swift`:

```swift
private static func detectSystemLanguage() -> AppLanguage {
    let preferredLanguages = Locale.preferredLanguages
    
    for languageCode in preferredLanguages {
        // Add your language code mapping here
        if languageCode.hasPrefix("xx") {
            return .yourLanguage
        }
        // ... existing checks
    }
    
    return .simplifiedChinese
}
```

### Step 4: Test

1. Build and run the app
2. Open Preferences (⌘⇧P or via menu bar)
3. Select your new language
4. Restart the app when prompted
5. Verify all UI elements display correctly

## Translation Best Practices

1. **Context Matters**: Consider the context where each string is used
2. **Consistency**: Use the same translation for the same English term across the app
3. **Brevity**: Keep UI labels short and concise
4. **Variables**: Use `%d`, `%@`, etc. for variables that will be inserted at runtime
5. **Punctuation**: Follow punctuation rules for your language
6. **Testing**: Test your translations in the actual UI to ensure they fit and look good

## Updating Existing Translations

1. Navigate to `ClipBridge/Utils/LocalizationData.swift`
2. Find the language dictionary you want to update
3. Modify the values for the keys you want to change
4. Rebuild and test

## Common Issues

### Text Too Long

If translated text is too long for the UI:
- Consider shorter alternatives
- Test with very long strings to ensure layout handles it
- Use `.lineLimit()` modifier where appropriate

### Missing Translations

If you see the key name instead of translated text:
- The key is missing from the language dictionary
- Add it to the appropriate language in `LocalizationData.swift`
- Rebuild the app

## Need Help?

If you encounter issues or have questions:
1. Check existing translations as reference
2. Review the code comments in `LocalizationData.swift`
3. Open an issue on GitHub
