# Changelog

## 1.0.4

### New features

* Added support for opening exported Xolmis JSON files directly from external apps via Android intents and iOS document open/share flows, with schema auto-detection, confirmation dialog, and automatic navigation to the target module.
* Added option to export inventory statistics to Excel (.xlsx) with data, biodiversity indices, and charts.
* Added PDF export option for field journal notes.
* Added pause history tracking in inventories, with paused periods highlighted on the species accumulation chart.
* Added an individuals counter in the inventories list when individuals are counted.
* Added transport mode field in inventory.
* Added doubtful record field in species record.
* Added lifer (first record) indicator in inventory species list.
* Added new optional fields in species records: habitat, detection mode, reproductive status, sex, and activity/behavior.
* Added global conservation status indicator in species list.
* Added indicators and shared and exclusive species lists in selected inventories statistics.
* Added threatened species chart and list in selected inventories statistics.
* Added biodiversity indices and species rarefaction curve (Mao Tau) in selected inventories statistics.

### Improvements

* Improved accuracy of elapsed time calculation across active timers, inventory details, exports, and statistics.
* When reactivating a finished inventory, the time it remained finished is now automatically recorded as a pause.
* Unified export flow for inventories, nests, specimens, and field journal, allowing you to name files and export to multiple formats at once.
* Added option to edit species records directly from the species details screen.
* Added smoother transitions and visual animations across screens, menus, counters, and timers.
* Added link to online help in the app.
* Modified CSV and Excel export layout to improve compatibility with other software.
* Edit date, time and coordinates in inventories, nests and specimens.
* Missing geographical coordinates indicator.
* Show elapsed time in inventory details.
* Revamped statistics screen design.

### Bug fixes

* Prompt for confirmation before incrementing an existing species' individual count in an active quantitative inventory when propagating a species from another inventory.
* Fixed duplicate species records being created in non-detection inventories during cross-inventory propagation (e.g. after app restart or inventory rename when cache was not yet loaded) and prevented concurrent/re-entrant or whitespace/case-variant duplicate insertions.
* Fixed an issue where paused time could be counted as elapsed time after reopening the app or in interval qualitative inventories.
* Fixed a black screen occurring after renaming an inventory.
* Fixed the inventory ID field not updating immediately after using the automatic ID generator.
* Fixed vegetation and weather reminders when finishing an inventory.
* Fixed Excel export formatting so numeric fields are saved as numbers and blank fields remain empty.
* Fixed exporting individual records from the item options menu (inventories, nests, specimens, and field journal).
* The dialog to change the number of individuals of a species was not applying the value informed.
* The statistics screen of selected inventories was stuck in loading.
* Share Excel files sometimes did not work.
* Tag color selector was not working.
* Occurrence points export was not including the identifier.
* Saved occurrence points were not showing in the list and in the species details.

## 1.0.3

### New features

* Added action suggestions when a list is empty.
* Added action suggestions in the inventory details and nest details screens (experimental).
* Added Observer field to inventories, nests, specimens and field journal.
* Added filters for inventories, nests, specimens and field journal.
* Temporary files and database cleanup on app start.
* Added option to set module to open on app start.
* Export field journal notes to plain text, Markdown, Word, or JSON (experimental).
* Import field journal notes from JSON file (experimental).
* Added in settings an option to define what to do with existing records when importing data (ask, update or ignore).
* Added tags for field journal notes.
* Added option in settings to edit the available tags for field journal notes.
* Added in settings an option to define the policy for species propagation from inactive inventories (ask, propagate or ignore).
* Added field Expedition in inventory ID generator.

### Improvements

* Refactored and expanded statistics screens.
* Performance improvements in inventories and nests screens (~90% faster).
* Refactored settings screens.
* Inventory type can be changed.
* Remember the last inventory type when creating a new inventory.
* Auto-generate ID for inventories.
* Add species to inventory with individuals count directly in the search.
* Standardized JSON import and export formats for inventories, nests and specimens.
* Geographical coordinates can be exported to KML from selected inventories, nests or specimens.
* Highlight selected items in lists.
* Highlight first occurrence of species in Species per Inventory report.
* Mini chart of species accumulation in add species field in inventory.
* Refactored loading of image thumbnails in lists.
* Standardized error and warning messages.

### Bug fixes

* Fixed screen going blank after deleting an item.
* Fixed Mackinnon lists not finishing properly.
* Fixed issue that did not save informed values in fields with autocompletion.
* Fixed inconsistency in temporary paths for export and backup.
* Images now save the relative path to avoid file not found error.
* Species accumulation chart now shows the correct accumulated species.
* Settings now respect the selected theme (light/dark).

### Technical/Dependencies

* Upgraded to Flutter 3.47 and Dart 3.13.
* Removed `about` dependency.

## 1.0.2

### New Features

* New types of inventories: detection transect and point count.
* Field journal.
* Statistics view.
* Backup and restore data.
* Export to Excel file (experimental).
* Export inventory POIs to KML file (experimental).
* Add and edit details of an inventory.
* Set an inventory as discarded (experimental).
* Add and edit notes of species' POIs.
* Import inventories, nests or specimens from JSON file.
* Add location coordinates to a journal entry.
* Report screen to compare species between lists.
* Species accumulation chart in inventory details.
* Species accumulation chart for selected inventories.
* Chart comparing the number of species between inventories.
* Now the user can select the country of species search (Argentina, Brazil, Paraguay and Uruguay available, more countries to come).

### Improvements

* Specimens divided into pending and archived categories.
* Setting to disable number formatting when exporting CSV files.
* Configurable reminders to add vegetation and/or weather data when finishing an inventory.
* Sort menus refactored and improved.
* Refactored long press menus to accommodate more options.
* Now the species count is separated in within and outside sample for inventories.
* Species accumulation curve of selected inventories now shows two lines: all accumulated species and species within sample only.
* Changed icon of export options to reflect better their function.
* Set initial individuals count to 1 when a species is added to a quantitative list.
* Do not allow to inactivate a nest without revisions.
* Do not allow to add inventories, nests, or specimens without setting the observer abbreviation.
* Improve screen layout on larger displays.
* Added refresh button to inventories, nests and specimens lists when they are empty.
* About screen refactored, with the addition of sponsors.
* Search bar moved to the screen header.
* Update species names to Clements/eBird taxonomy version 2025.

### Technical/Dependencies

* iOS and iPadOS support.
* Upgraded to Flutter 3.38 and Dart 3.10.
* Migrated `PopupMenuButton` and `showMenu` to `MenuAnchor`.
* Replaced `showSearch` for `SearchAnchor`.
* Removed `workmanager` dependency.

### Bug Fixes

* Fixed issue that were finishing timed inventories unexpectedly.
* The species list of an inventory was not updated properly after adding or removing species.
* The numeric fields now accept only the expected digits and decimal separator.
* Better formatting of exported CSV files.
* Increase precision of coordinates in exported CSV files.
* Enhanced the error treatment when getting location with the device's GPS, giving options to enter coordinates manually or just ignore it.
* Enhanced null check in CSV export.
* Fixed issue that could prevent weather data to be saved.
* Fixed field journal sorting.
* Now inventory locality is correctly saved.
* Fixed inventory import when discarded field is null.
* Fixed inventory ID editing.

## 1.0.1

### New Features

* New type of list: time interval qualitative list.
* Added option to edit species notes.
* Editing records is now possible.
* Added sorting options to lists, nests and specimens.
* Multiselect lists, nests and specimens to export or to delete.
* Added search bars to lists, nests and specimens.
* Attach images from gallery or camera to vegetation, nest revision, egg, and specimen records.
* Tap on individuals count to edit its value in the species list.
* Added option to add a species not found in the species' suggestions lists.
* Added observer abbreviation to the settings and now nests, eggs and specimens generate field numbers.
* Added an option to generate a list ID.
* Export nest and specimens data to CSV.

### Improvements

* Enhanced form validation processes.
* The timer interval for the lists has been increased to conserve resources.
* Reduce the frequency of data loading from the database to conserve resources.
* Preload the list of species names when the application starts.
* Revamped settings screen.
* Changed navigation to a drawer in compact displays.
* The list will show a notification when automatically finished.
* To manage simultaneous lists, settings can be adjusted to limit their number.
* When deleting a species, ask if the user wants to delete it from other active lists.

### Technical/Dependencies

* Revised the method to maintain the app's operation in the background.

### Bug Fixes

* Resolved an issue where tab content was not displayed.
* Corrected a bug that occurred while loading the list of nest revisions.
* Accurate display of eggs and nestlings quantities in the nest revisions list.
* Addressed problems associated with Mackinnon lists.
* Resolved the issue where the elapsed time would not reset upon adding a new species to the list.
* The stopTimer method was called repeatedly when an inventory finished automatically.
* Fixed an issue that prevented to create the POIs table.
* Corrected the method for retrieving the next ID or field number to prevent duplication.
* Resolved an issue where the record ID was not loaded post-insertion.
* Implemented fixes for the dark mode user interface.
* Fixed bug where fields were saved empty in the database.
* Fixed the delete record option not working.
* Fixed other minor bugs.

## 1.0.0

### New Features

* Added banding and casual observation to list types.
* Added weather data input for lists.
* Added nests and nest revisions input.
* Added collected specimens input.
* Added a settings screen and some preference values.
* Added an about screen with licenses info.
* Added options to export all lists and all nests to JSON file.
* Added option to delete the app data in settings.
* Added bottom sheet with options when long pressing an item.
* Adapted to bigger displays.
* Create species lists with or without timer.
* Synchronize species added between active lists.
* Export lists from history.
* Add vegetation data to lists.
* Add points of interest to species.
* Added notification sound when a timer finishes.
* Added more feedback to the user, specially in time consuming tasks.

### Technical/Dependencies

* Refactored code and folders structure.

### Bug Fixes

* Fixed a bug that prevented the species list to update.
* Fixed a bug in species search.
* Fixed a bug that reactivated a finished list after adding a species.
* Fixed some bugs related to the list timer.
* Fixed issue where timer stop after locking the screen.
* The UI is more responsive, fixed bugs that prevented the UI to update.
* Fixed a bug that adds species to active lists when added on a finished list.
* Many UI improvements and bugs fixed.
