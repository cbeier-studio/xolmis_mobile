# Release Notes

This section documents the changes, new features, and improvements introduced in each version of **Xolmis Mobile**. Release notes help users understand what has been added, modified, or planned for future updates.

## v1.0.4 (unreleased)

### New features

- Added option to export inventory statistics to Excel (.xlsx) with data, biodiversity indices, and charts.
- Added PDF export option for field journal notes.
- Added pause history tracking in inventories, with paused periods highlighted on the species accumulation chart.
- Added an individuals counter in the inventories list when individuals are counted.
- Added transport mode field in inventory.  
- Added doubtful record field in species record.  
- Added lifer (first record) indicator in inventory species list.
- Added new optional fields in species records: habitat, detection mode, reproductive status, sex, and activity/behavior.
- Added global conservation status indicator in species list.
- Added indicators and shared and exclusive species lists in selected inventories statistics.
- Added threatened species chart and list in selected inventories statistics.
- Added biodiversity indices and species rarefaction curve (Mao Tau) in selected inventories statistics.

### Enhancements

- Improved accuracy of elapsed time calculation across active timers, inventory details, exports, and statistics.
- When reactivating a finished inventory, the time it remained finished is now automatically recorded as a pause.
- Unified export flow for inventories, nests, specimens, and field journal, allowing you to name files and export to multiple formats at once.
- Added option to edit species records directly from the species details screen.
- Added smoother transitions and visual animations across screens, menus, counters, and timers.
- Added link to online help in the app.  
- Modified layout of exported CSV and Excel files to improve compatibility with third-party software.
- Edit date, time, and coordinates in inventories, nests, and specimens.  
- Missing geographical coordinates indicator.
- Show elapsed time in inventory details.
- Revamped statistics screen design.

### Fixes

- Fixed an issue where paused time could be counted as elapsed time after reopening the app or in interval qualitative inventories.
- Fixed a black screen occurring after renaming an inventory.
- Fixed the inventory ID field not updating immediately after using the automatic ID generator.
- Fixed vegetation and weather reminders when finishing an inventory.
- Fixed Excel export formatting so numeric fields are saved as numbers and blank fields remain empty.
- Fixed exporting individual records from the item options menu (inventories, nests, specimens, and field journal).
- Dialog for changing the number of individuals of a species was not applying the entered value.
- Statistics screen for selected inventories got stuck loading.
- Share Excel files sometimes did not work.
- Tag color selector was not working.
- Occurrence points export was not including the identifier.
- Saved occurrence points were not showing in the list and in the species details.

## v1.0.3 (2026-09-19)

Initial beta of Xolmis Mobile.

### New features

- Multiple inventory types, including qualitative lists, timed lists, interval lists, Mackinnon lists, banding, transects, point counts, and detection-based methods.  
- Species accumulation charts for individual inventories and for selected inventories.  
- Field Journal module with formatted notes.  
- Nests module with revisions, eggs, images, and automatic field number generation.  
- Specimens module with pending/archived categories and image attachments.  
- Weather and vegetation data entry for inventories.  
- Add and edit species notes, POI notes, and inventory details.  
- Add custom species names not found in the taxonomy list.  
- Multi‑selection for deleting or exporting inventories, nests, and specimens.  
- Filters for inventories, nests, specimens, and field journal entries.  
- Action suggestions when lists or screens are empty (experimental).  
- Option to set the initial module shown at app startup.  
- Backup and restore system for all data and images.  
- Export options for inventories, nests, and specimens: CSV, Excel (experimental), JSON and KML.
- Export options for field journal entries: JSON, Plain text, Markdown and Word.  
- Import inventories, nests, specimens, and notes from JSON.  
- Observer abbreviation required and used to generate IDs and field numbers.  
- Ability to generate inventory IDs automatically.  

### Enhancements

- Major performance improvements across inventories and nests (~90% faster).  
- Refactored statistics screens with new charts and metrics.  
- Improved sorting menus, long‑press menus, and search bars.  
- Highlighting of selected items and first species occurrences in reports.  
- Improved species list behavior, including within/outside sample separation.  
- Add species to inventory with individual count directly from search.  
- Better handling of simultaneous inventories and synchronization rules.  
- Improved layout for larger displays and refined About screen with sponsors.  
- Improved CSV formatting, number formatting options, and coordinate precision.  
- Standardized JSON import and export formats for inventories, nests, and specimens.  
- Enhanced reminders for missing vegetation or weather data.  
- Preloading species names at startup for faster search.  
- More consistent error and warning messages.  
- Temporary file and database cleanup on app start.  
- Species accumulation mini-chart in the species addition field within inventories.  
- Redesigned image thumbnail loading in lists.  
- Updated **[Clements taxonomy](https://www.birds.cornell.edu/clementschecklist/)** to v2025, ensuring alignment with the latest ornithological classification.  

### Fixes

- Numerous fixes to timers, including unexpected finishes and reset issues.  
- Corrected species list updates, deletions, and synchronization behavior.  
- Fixed issues with Mackinnon lists, interval lists, and automatic finishing.  
- Resolved problems with saving fields, autocompletion, and null values.  
- Fixed blank screens after deletions and UI update issues.  
- Corrected locality saving, POI table creation, and ID/field number generation.  
- Fixed weather data saving, CSV export null checks, and field journal sorting.  
- Improved GPS error handling with fallback options.  
- Fixed bugs in nest revisions, egg counts, and specimen handling.  
- Numerous UI fixes, including dark mode issues and navigation problems.  
- Settings screen now respects the selected theme (light/dark).  
- Images now save relative path to avoid file-not-found issues.  
- Fixed inconsistency in temporary export and backup paths.  
- Species accumulation curve now correctly shows accumulated species count.  

### Technical updates

- Updated **Flutter** to v3.47 (development framework).  
- Updated **Dart** to v3.13 (programming language).  
- Migrated to new Flutter components (`MenuAnchor`, `SearchAnchor`).  
- Removed deprecated dependencies (e.g., `workmanager`, `about`, `geoxml`).  
- Refactored internal code structure and background operation methods.  
- Improved database handling, temporary paths, and export/backup consistency.  
- Added iOS/iPadOS support and improved cross‑platform behavior.  

*[CSV]: Comma Separated Values  
*[JSON]: JavaScript Object Notation  
*[KML]: Keyhole Markup Language  
*[POI]: Point of Interest  
