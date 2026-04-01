## ADDED Requirements

### Requirement: Menu bar localization
The system SHALL display all menu bar text and tooltips in the selected language.

#### Scenario: Menu bar header in Simplified Chinese
- **WHEN** the application language is Simplified Chinese
- **THEN** the menu bar header SHALL display "ClipBridge" in Chinese
- **AND** the privacy mode button tooltip SHALL be in Chinese
- **AND** the quit button tooltip SHALL be in Chinese

#### Scenario: Menu bar search placeholder in English
- **WHEN** the application language is English
- **THEN** the search field placeholder SHALL read "Search..."
- **AND** all menu items SHALL be in English

#### Scenario: Empty state message localization
- **WHEN** there is no clipboard history
- **AND** the application language is Japanese
- **THEN** the empty state message SHALL be in Japanese

### Requirement: Main window localization
The system SHALL display all main window text in the selected language.

#### Scenario: Search and filter bar localization
- **WHEN** the application language is Traditional Chinese
- **THEN** the search placeholder SHALL be in Traditional Chinese
- **AND** filter button labels SHALL be in Traditional Chinese
- **AND** "Clear All" button SHALL be in Traditional Chinese

#### Scenario: Detail panel localization
- **WHEN** a user selects an item to view details
- **AND** the application language is English
- **THEN** the "Details" header SHALL be in English
- **AND** all metadata labels (Source, Created, Hash) SHALL be in English
- **AND** the "Content" label SHALL be in English

#### Scenario: Welcome panel localization
- **WHEN** no item is selected
- **AND** the application language is Japanese
- **THEN** all statistics labels SHALL be in Japanese
- **AND** all keyboard shortcut descriptions SHALL be in Japanese
- **AND** all tips SHALL be in Japanese

### Requirement: Settings window localization
The system SHALL display all settings UI text in the selected language.

#### Scenario: Language picker in settings
- **WHEN** user opens the Preferences window
- **AND** the application language is Simplified Chinese
- **THEN** the language picker section SHALL be labeled "语言" in Chinese
- **AND** each language option SHALL display its native name

#### Scenario: All supported languages displayed in native names
- **WHEN** the language picker is displayed
- **THEN** the Simplified Chinese option SHALL display "简体中文"
- **AND** the English option SHALL display "English"
- **AND** the Traditional Chinese option SHALL display "繁體中文"
- **AND** the Japanese option SHALL display "日本語"

### Requirement: Alert and dialog localization
The system SHALL display all alerts, confirmations, and dialogs in the selected language.

#### Scenario: Clear history confirmation dialog
- **WHEN** user clicks "Clear All" button
- **AND** the application language is English
- **THEN** the confirmation dialog title SHALL be "Clear All History?"
- **AND** the dialog message SHALL be in English
- **AND** the button labels SHALL be "Continue" and "Cancel"

#### Scenario: Success alert localization
- **WHEN** an operation succeeds
- **AND** the application language is Traditional Chinese
- **THEN** the success alert title SHALL be in Traditional Chinese
- **AND** the success message SHALL be in Traditional Chinese

#### Scenario: Error alert localization
- **WHEN** an operation fails
- **AND** the application language is Japanese
- **THEN** the error alert title SHALL be in Japanese
- **AND** the error message SHALL be in Japanese

### Requirement: Context menu localization
The system SHALL display all context menu items in the selected language.

#### Scenario: Item context menu
- **WHEN** user right-clicks on a clipboard item
- **AND** the application language is English
- **THEN** the context menu SHALL display "Copy", "Pin"/"Unpin", and "Delete"
- **AND** all menu items SHALL be in English

#### Scenario: Menu bar item context menu
- **WHEN** user right-clicks on an item in the menu bar dropdown
- **AND** the application language is Simplified Chinese
- **THEN** all context menu options SHALL be in Chinese

### Requirement: Help and tooltip localization
The system SHALL display all help text and tooltips in the selected language.

#### Scenario: Button tooltips in main window
- **WHEN** user hovers over action buttons in the main window
- **AND** the application language is English
- **THEN** the copy button tooltip SHALL be "Copy"
- **AND** the pin button tooltip SHALL be "Pin" or "Unpin"
- **AND** the delete button tooltip SHALL be "Delete"

#### Scenario: Keyboard shortcut help
- **WHEN** user views keyboard shortcuts in the welcome panel
- **AND** the application language is Japanese
- **THEN** all shortcut descriptions SHALL be in Japanese
