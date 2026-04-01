## ADDED Requirements

### Requirement: Language detection and initialization
The system SHALL detect the appropriate language at application launch and initialize the localization system.

#### Scenario: First launch with supported system language
- **WHEN** user launches the application for the first time
- **AND** the system language is set to a supported language (e.g., English)
- **THEN** the application SHALL display UI in the system language
- **AND** the language setting SHALL NOT be saved to UserDefaults

#### Scenario: First launch with unsupported system language
- **WHEN** user launches the application for the first time
- **AND** the system language is NOT supported (e.g., German)
- **THEN** the application SHALL display UI in the default language (Simplified Chinese)
- **AND** the language setting SHALL NOT be saved to UserDefaults

#### Scenario: Subsequent launch with saved language preference
- **WHEN** user has previously selected a language in settings
- **AND** the application launches
- **THEN** the application SHALL display UI in the saved language preference
- **AND** the system language SHALL be ignored

### Requirement: Language switching
The system SHALL allow users to manually switch the application language through preferences.

#### Scenario: User selects different language in settings
- **WHEN** user opens Preferences window
- **AND** selects a different language from the language picker
- **THEN** the system SHALL save the selected language to UserDefaults
- **AND** the system SHALL prompt the user to restart the application
- **AND** the application SHALL NOT change language until restart

#### Scenario: User confirms application restart
- **WHEN** user confirms the restart prompt after changing language
- **THEN** the application SHALL terminate and relaunch
- **AND** the new language SHALL be applied after restart

#### Scenario: User cancels application restart
- **WHEN** user cancels the restart prompt after changing language
- **THEN** the new language selection SHALL remain saved in UserDefaults
- **AND** the application SHALL continue in the current language
- **AND** the language change SHALL take effect on next launch

### Requirement: Localization string loading
The system SHALL load localized strings from the appropriate `.lproj` directory based on the current language.

#### Scenario: Loading strings for Simplified Chinese
- **WHEN** the current language is Simplified Chinese (zh-Hans)
- **THEN** the system SHALL load strings from `zh-Hans.lproj/Localizable.strings`
- **AND** all UI components SHALL display Chinese text

#### Scenario: Loading strings for English
- **WHEN** the current language is English (en)
- **THEN** the system SHALL load strings from `en.lproj/Localizable.strings`
- **AND** all UI components SHALL display English text

#### Scenario: Loading strings for Traditional Chinese
- **WHEN** the current language is Traditional Chinese (zh-Hant)
- **THEN** the system SHALL load strings from `zh-Hant.lproj/Localizable.strings`
- **AND** all UI components SHALL display Traditional Chinese text

#### Scenario: Loading strings for Japanese
- **WHEN** the current language is Japanese (ja)
- **THEN** the system SHALL load strings from `ja.lproj/Localizable.strings`
- **AND** all UI components SHALL display Japanese text

### Requirement: Language code management
The system SHALL support specific language codes for each supported language.

#### Scenario: Supported language codes
- **WHEN** the system checks for supported languages
- **THEN** the system SHALL support "zh-Hans" (Simplified Chinese)
- **AND** the system SHALL support "en" (English)
- **AND** the system SHALL support "zh-Hant" (Traditional Chinese)
- **AND** the system SHALL support "ja" (Japanese)

### Requirement: Localization manager state management
The system SHALL provide a centralized manager to handle language state and provide localized strings.

#### Scenario: Accessing current language
- **WHEN** any component needs to know the current language
- **THEN** the component SHALL query LocalizationManager.shared.currentLanguage
- **AND** receive the language code as a String

#### Scenario: Subscribing to language changes
- **WHEN** a component needs to react to language changes
- **THEN** the component SHALL observe LocalizationManager.shared
- **AND** receive updates when the language setting changes
