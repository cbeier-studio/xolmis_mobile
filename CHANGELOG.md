# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0/).

## [Unreleased]

### Added
- Added support for opening exported Xolmis JSON files directly from external apps via Android intents (`VIEW` and `SEND`) and iOS document open/share flows, with schema auto-detection, confirmation dialog, and automatic navigation to the target module.
- Added explicit pause interval history (`inventory_pauses` table, DB v34) and shaded pause regions on inventory species accumulation charts.
- Added individuals counter pill in the inventories list when the inventory has counted individuals (> 0).
- Added option to export inventory statistics to Excel (.xlsx) with data, biodiversity metrics, and native charts.
- Added transport mode field in inventory.
- Added doubtful record field in species record.
- Added lifer (first record) indicator in inventory species list.
- Added new optional fields in species records: habitat, detection mode, reproductive status, sex, and activity/behavior.
- Added global conservation status indicator in species list.
- Added indicators and shared and exclusive species lists in selected inventories statistics.
- Added charts and species list in selected inventories statistics.
- Added species indexes in selected inventories statistics.

### Changed
- Added an Additional Permission under GNU GPL v3 section 7 (`LICENSE-APP-STORE-EXCEPTION.txt`) allowing distribution of Xolmis Mobile through the Apple App Store and Apple TestFlight.
- Replaced scalar pause bookkeeping with a unified deterministic timing calculator (`InventoryTimingCalculator`) across active timers, app lifecycle recovery, inventory details, exports, and SQL sampling-hours statistics.
- Recording the inactive gap between previous `endTime` and reactivation time as a pause when reactivating a finished inventory.
- Added help online link in app.
- Modified CSV and Excel export layout to improve compatibility with other softwares.
- Edit date, time and coordinates in inventories, nests and specimens.
- Missing geographical coordinates indicator.
- Show elapsed time in inventory details.
- Revamped statistics screen design.
- Unified export flow allowing to define the name of the files and export to more than one format at a time.
- Unified field journal export flow using export options dialog and added PDF export support.

### Fixed
- Build shared and exclusive species comparisons as you scroll to avoid opening thousands of sections at once for large inventory selections.
- Prompt for confirmation before incrementing an existing species' individual count in an active quantitative inventory when propagating a species from another inventory.
- Fixed duplicate species records being created in non-detection inventories during cross-inventory propagation (e.g. after app restart or inventory rename when `SpeciesProvider` cache was not yet loaded) and prevented concurrent/re-entrant or whitespace/case-variant duplicate insertions.
- Fixed paused time being counted as elapsed time after app resume or process restart, including interval miscalculation in Interval Qualitative inventories when pauses occurred after the last recorded species.
- Fixed `pauseTimer` overwriting per-interval elapsed time with total elapsed time on Interval Qualitative inventories, and ensured open pauses are closed when stopping an inventory.
- Fixed black screen after renaming an inventory caused by an extra `Navigator.pop()` call on the parent screen context.
- Fixed inventory ID UI update when generated via the auto-generate dialog (`_onGenerateIdPressed`).
- Fixed Excel export cell formatting: integer fields are now formatted as numeric cells and empty/blank fields are exported as true empty cells.
- The dialog to change the number of individuals of a species was not applying the value informed.
- Fixed single record export flow for inventories, nests, specimens, and field journal when triggered from bottom action sheets.
- Formatted field journal PDF export headers to highlight creation date and time.
- The statistics screen of selected inventories was stuck in loading.
- Share Excel files sometimes did not work.
- Tag color selector was not working.
- Occurrence points export was not including the identifier.
- Saved occurrence points were not showing in the list and in the species details.

## [1.0.3]

### Added
- Added action suggestions when a list is empty.
- Added action suggestions in the inventory details and nest details screens (experimental).
- Added Observer field to inventories, nests, specimens and field journal.
- Added filters for inventories, nests, specimens and field journal.
- Temporary files and database cleanup on app start.
- Added option to set module to open on app start.
- Export field journal notes to plain text, Markdown, Word, or JSON (experimental).
- Import field journal notes from JSON file (experimental).
- Added in settings an option to define what to do with existing records when importing data (ask, update or ignore).
- Added tags for field journal notes.
- Added option in settings to edit the available tags for field journal notes.
- Added in settings an option to define the policy for species propagation from inactive inventories (ask, propagate or ignore).
- Added field Expedition in inventory ID generator.

### Changed
- Refactored and expanded statistics screens.
- Performance improvements in inventories and nests screens (~90% faster).
- Refactored settings screens.
- Inventory type can be changed.
- Remember the last inventory type when creating a new inventory.
- Auto-generate ID for inventories.
- Add species to inventory with individuals count directly in the search.
- Standardized JSON import and export formats for inventories, nests and specimens.
- Geographical coordinates can be exported to KML from selected inventories, nests or specimens.
- Highlight selected items in lists.
- Highlight first occurrence of species in Species per Inventory report.
- Mini chart of species accumulation in add species field in inventory.
- Refactored loading of image thumbnails in lists.
- Standardized error and warning messages.

### Fixed
- Fixed screen going blank after deleting an item.
- Fixed Mackinnon lists not finishing properly.
- Fixed issue that did not save informed values in fields with autocompletion.
- Fixed inconsistency in temporary paths for export and backup.
- Images now save the relative path to avoid file not found error.
- Species accumulation chart now shows the correct accumulated species.
- Settings now respect the selected theme (light/dark).

### Technical
- Upgraded to Flutter 3.47 and Dart 3.13.
- Removed `about` dependency.

## [1.0.2]

### Added
- New types of inventories: detection transect and point count.
- Field journal.
- Statistics view.
- Backup and restore data.
- Export to Excel file (experimental).
- Export inventory POIs to KML file (experimental).
- Add and edit details of an inventory.
- Set an inventory as discarded (experimental).
- Add and edit notes of species' POIs.
- Import inventories, nests or specimens from JSON file.
- Add location coordinates to a journal entry.
- Report screen to compare species between lists.
- Species accumulation chart in inventory details.
- Species accumulation chart for selected inventories.
- Chart comparing the number of species between inventories.
- Now the user can select the country of species search (Argentina, Brazil, Paraguay and Uruguay available, more countries to come).

### Changed
- Specimens divided into pending and archived categories.
- Setting to disable number formatting when exporting CSV files.
- Configurable reminders to add vegetation and/or weather data when finishing an inventory.
- Sort menus refactored and improved.
- Refactored long press menus to accommodate more options.
- Now the species count is separated in within and outside sample for inventories.
- Species accumulation curve of selected inventories now shows two lines: all accumulated species and species within sample only.
- Changed icon of export options to reflect better their function.
- Set initial individuals count to 1 when a species is added to a quantitative list.
- Do not allow to inactivate a nest without revisions.
- Do not allow to add inventories, nests, or specimens without setting the observer abbreviation.
- Improve screen layout on larger displays.
- Added refresh button to inventories, nests and specimens lists when they are empty.
- About screen refactored, with the addition of sponsors.
- Search bar moved to the screen header.
- Update species names to Clements/eBird taxonomy version 2025.

### Technical
- iOS and iPadOS support.
- Upgraded to Flutter 3.38 and Dart 3.10.
- Migrated `PopupMenuButton` and `showMenu` to `MenuAnchor`.
- Replaced `showSearch` for `SearchAnchor`.
- Removed `workmanager` dependency.

### Fixed
- Fixed issue that were finishing timed inventories unexpectedly.
- The species list of an inventory was not updated properly after adding or removing species.
- The numeric fields now accept only the expected digits and decimal separator.
- Better formatting of exported CSV files.
- Increase precision of coordinates in exported CSV files.
- Enhanced the error treatment when getting location with the device's GPS, giving options to enter coordinates manually or just ignore it.
- Enhanced null check in CSV export.
- Fixed issue that could prevent weather data to be saved.
- Fixed field journal sorting.
- Now inventory locality is correctly saved.
- Fixed inventory import when discarded field is null.
- Fixed inventory ID editing.

## [1.0.1]

### Added
- New type of list: time interval qualitative list.
- Added option to edit species notes.
- Editing records is now possible.
- Added sorting options to lists, nests and specimens.
- Multiselect lists, nests and specimens to export or to delete.
- Added search bars to lists, nests and specimens.
- Attach images from gallery or camera to vegetation, nest revision, egg, and specimen records.
- Tap on individuals count to edit its value in the species list.
- Added option to add a species not found in the species' suggestions lists.
- Added observer abbreviation to the settings and now nests, eggs and specimens generate field numbers.
- Added an option to generate a list ID.
- Export nest and specimens data to CSV.

### Changed
- Enhanced form validation processes.
- The timer interval for the lists has been increased to conserve resources.
- Reduce the frequency of data loading from the database to conserve resources.
- Preload the list of species names when the application starts.
- Revamped settings screen.
- Changed navigation to a drawer in compact displays.
- The list will show a notification when automatically finished.
- To manage simultaneous lists, settings can be adjusted to limit their number.
- When deleting a species, ask if the user wants to delete it from other active lists.

### Technical
- Revised the method to maintain the app's operation in the background.

### Fixed
- Resolved an issue where tab content was not displayed.
- Corrected a bug that occurred while loading the list of nest revisions.
- Accurate display of eggs and nestlings quantities in the nest revisions list.
- Addressed problems associated with Mackinnon lists.
- Resolved the issue where the elapsed time would not reset upon adding a new species to the list.
- The stopTimer method was called repeatedly when an inventory finished automatically.
- Fixed an issue that prevented to create the POIs table.
- Corrected the method for retrieving the next ID or field number to prevent duplication.
- Resolved an issue where the record ID was not loaded post-insertion.
- Implemented fixes for the dark mode user interface.
- Fixed bug where fields were saved empty in the database.
- Fixed the delete record option not working.
- Fixed other minor bugs.

## [1.0.0]

### Added
- Added banding and casual observation to list types.
- Added weather data input for lists.
- Added nests and nest revisions input.
- Added collected specimens input.
- Added a settings screen and some preference values.
- Added an about screen with licenses info.
- Added options to export all lists and all nests to JSON file.
- Added option to delete the app data in settings.
- Added bottom sheet with options when long pressing an item.
- Adapted to bigger displays.
- Create species lists with or without timer.
- Synchronize species added between active lists.
- Export lists from history.
- Add vegetation data to lists.
- Add points of interest to species.
- Added notification sound when a timer finishes.
- Added more feedback to the user, specially in time consuming tasks.

### Technical
- Refactored code and folders structure.

### Fixed
- Fixed a bug that prevented the species list to update.
- Fixed a bug in species search.
- Fixed a bug that reactivated a finished list after adding a species.
- Fixed some bugs related to the list timer.
- Fixed issue where timer stop after locking the screen.
- The UI is more responsive, fixed bugs that prevented the UI to update.
- Fixed a bug that adds species to active lists when added on a finished list.
- Many UI improvements and bugs fixed.
