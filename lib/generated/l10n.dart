import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('pt')];

  /// No description provided for @inventories.
  ///
  /// In en, this message translates to:
  /// **'Inventories'**
  String get inventories;

  /// No description provided for @nests.
  ///
  /// In en, this message translates to:
  /// **'Nests'**
  String get nests;

  /// Titles and messages about specimens
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Specimen} other{Specimens}}'**
  String specimens(int howMany);

  /// Field journal option in navigation drawer
  ///
  /// In en, this message translates to:
  /// **'Field journal'**
  String get fieldJournal;

  /// Titles and messages about field journal entries
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Journal entry} other{Journal entries}}'**
  String journalEntries(int howMany);

  /// Points of occurrence label
  ///
  /// In en, this message translates to:
  /// **'Points of occurrence'**
  String get pointsOfOccurrence;

  /// Settings title and button label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// General section in settings
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// Appearance option in settings
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Settings option to choose which module opens when the app starts
  ///
  /// In en, this message translates to:
  /// **'Startup module'**
  String get startupModule;

  /// Title of dialog to select the app mode
  ///
  /// In en, this message translates to:
  /// **'Select the mode'**
  String get selectMode;

  /// Light mode name
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// Dark mode name
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkMode;

  /// System theme name
  ///
  /// In en, this message translates to:
  /// **'System theme'**
  String get systemMode;

  /// Observers option in settings
  ///
  /// In en, this message translates to:
  /// **'Observers'**
  String get observersSettings;

  /// Default observer option in settings
  ///
  /// In en, this message translates to:
  /// **'Default observer'**
  String get defaultObserver;

  /// Observer option in settings
  ///
  /// In en, this message translates to:
  /// **'Observer (abbreviation)'**
  String get observerSetting;

  /// Title of dialog to inform observer abbreviation
  ///
  /// In en, this message translates to:
  /// **'Observer'**
  String get observer;

  /// Label of text field to inform observer abbreviation
  ///
  /// In en, this message translates to:
  /// **'Observer abbreviation'**
  String get observerAbbreviation;

  /// General settings option in settings
  ///
  /// In en, this message translates to:
  /// **'General settings'**
  String get generalSettings;

  /// Species search country option in settings
  ///
  /// In en, this message translates to:
  /// **'Species search country'**
  String get speciesSearchCountry;

  /// Inventory settings option in settings
  ///
  /// In en, this message translates to:
  /// **'Inventory settings'**
  String get inventorySettings;

  /// Limits section in inventory settings
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get limits;

  /// Defaults section in inventory settings
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get defaults;

  /// Reminders section in inventory settings
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// Import and export option in settings
  ///
  /// In en, this message translates to:
  /// **'Import and export'**
  String get importExportSettings;

  /// Version label in about the app section
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// Label with a link to the app repository on GitHub in about the app section
  ///
  /// In en, this message translates to:
  /// **'Give feedback or contribute on GitHub'**
  String get giveFeedbackOnGitHub;

  /// Label for the button to create a backup in settings
  ///
  /// In en, this message translates to:
  /// **'Backup file includes data and images'**
  String get createBackupDescription;

  /// Label for the button to restore backup in settings
  ///
  /// In en, this message translates to:
  /// **'All data files will be replaced'**
  String get restoreBackupDescription;

  /// Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Simultaneous inventories option in settings
  ///
  /// In en, this message translates to:
  /// **'Simultaneous inventories'**
  String get simultaneousInventories;

  /// Titles and messages about inventories
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{inventory} other{inventories}}'**
  String inventory(int howMany);

  /// Message showing how many inventories were found
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{inventory found} other{inventories found}}'**
  String inventoryFound(int howMany);

  /// Mackinnon lists option in settings
  ///
  /// In en, this message translates to:
  /// **'Mackinnon lists'**
  String get mackinnonLists;

  /// How many species per list in settings screen
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{1 species} other{{howMany} species}} per list'**
  String speciesPerList(int howMany);

  /// Title of dialog to inform the number of species per Mackinnon list
  ///
  /// In en, this message translates to:
  /// **'Species per list'**
  String get speciesPerListTitle;

  /// Point counts option in settings
  ///
  /// In en, this message translates to:
  /// **'Point counts'**
  String get pointCounts;

  /// Title of dialog to inform inventory duration in minutes
  ///
  /// In en, this message translates to:
  /// **'Duration (min)'**
  String get durationMin;

  /// Time duration in minutes in settings screen
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{1 minute} other{{howMany} minutes}}'**
  String inventoryDuration(int howMany);

  /// Timed qualitative lists option in settings
  ///
  /// In en, this message translates to:
  /// **'Timed qualitative lists'**
  String get timedQualitativeLists;

  /// Interval qualitative lists option in settings
  ///
  /// In en, this message translates to:
  /// **'Interval qualitative lists'**
  String get intervaledQualitativeLists;

  /// Format numbers option in settings
  ///
  /// In en, this message translates to:
  /// **'Format numbers'**
  String get formatNumbers;

  /// About the app option in settings
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get about;

  /// Danger zone in settings
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get dangerZone;

  /// Delete app data option in settings
  ///
  /// In en, this message translates to:
  /// **'Delete the app data'**
  String get deleteAppData;

  /// Description of the action to delete all app data
  ///
  /// In en, this message translates to:
  /// **'All data will be erased. Use with caution! This action cannot be undone.'**
  String get deleteAppDataDescription;

  /// Title of dialog to confirm app data deletion
  ///
  /// In en, this message translates to:
  /// **'Delete data'**
  String get deleteData;

  /// Message asking user for confirmation before delete all app data
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all app data? This action cannot be undone.'**
  String get deleteDataMessage;

  /// Delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Message informing user that the data was successfully deleted
  ///
  /// In en, this message translates to:
  /// **'App data deleted successfully!'**
  String get dataDeleted;

  /// OK button label
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Message shown when the limit of simultaneous inventories defined in settings is reached
  ///
  /// In en, this message translates to:
  /// **'Limit of simultaneous inventories reached.'**
  String get simultaneousLimitReached;

  /// Sort by time option in inventories list
  ///
  /// In en, this message translates to:
  /// **'Sort by Time'**
  String get sortByTime;

  /// Sort by name option in inventories list
  ///
  /// In en, this message translates to:
  /// **'Sort by Name'**
  String get sortByName;

  /// Sort ascending option in inventories list
  ///
  /// In en, this message translates to:
  /// **'Sort ascending'**
  String get sortAscending;

  /// Sort descending option in inventories list
  ///
  /// In en, this message translates to:
  /// **'Sort descending'**
  String get sortDescending;

  /// Hint text in inventories search field
  ///
  /// In en, this message translates to:
  /// **'Find inventories...'**
  String get findInventories;

  /// Segmented button label to filter for active inventories or nests
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// Segmented button label to filter for finished inventories
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// Text shown when no inventories found
  ///
  /// In en, this message translates to:
  /// **'No inventories found.'**
  String get noInventoriesFound;

  /// Delete inventory option in bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Delete inventory'**
  String get deleteInventory;

  /// Title of dialog for confirm record deletion
  ///
  /// In en, this message translates to:
  /// **'Confirm delete'**
  String get confirmDelete;

  /// Message asking user confirmation to delete record
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {howMany, plural, one{{gender, select, male{this} female{this} other{this}}} other{{gender, select, male{these} female{these} other{these}}}} {what}?'**
  String confirmDeleteMessage(int howMany, String gender, String what);

  /// Title of dialog to confirm finishing an inventory
  ///
  /// In en, this message translates to:
  /// **'Confirm finish'**
  String get confirmFinish;

  /// Message asking confirmation to finish an inventory
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to finish this inventory ({which})?'**
  String confirmFinishMessage(String which);

  /// Message asking confirmation to finish an inventory automatically
  ///
  /// In en, this message translates to:
  /// **'Inventory automatically finished. Do you want to keep active or finish this inventory?'**
  String get confirmAutoFinishMessage;

  /// Finish button label
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// Keep running button label
  ///
  /// In en, this message translates to:
  /// **'Keep active'**
  String get keepRunning;

  /// Title of dialog when adding new inventory
  ///
  /// In en, this message translates to:
  /// **'New inventory'**
  String get newInventory;

  /// How many species the inventory have
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, zero{species} one{species} other{species}}'**
  String speciesCount(int howMany);

  /// How many records the inventory have
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, zero{records} one{record} other{records}}'**
  String recordsCount(int howMany);

  /// Pause button hint
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// Resume button hint
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// Export button hint
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// Menu option to export one record
  ///
  /// In en, this message translates to:
  /// **'Export {what}'**
  String exportWhat(String what);

  /// Export all button hint
  ///
  /// In en, this message translates to:
  /// **'Export all'**
  String get exportAll;

  /// Menu option to export all records
  ///
  /// In en, this message translates to:
  /// **'Export all {what}'**
  String exportAllWhat(String what);

  /// Title of the export options dialog or bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Export options'**
  String get exportOptions;

  /// Section header for export formats selection
  ///
  /// In en, this message translates to:
  /// **'Export formats'**
  String get exportFormats;

  /// Label for file name prefix input
  ///
  /// In en, this message translates to:
  /// **'File name prefix'**
  String get fileNamePrefix;

  /// Helper text explaining the file name suffix
  ///
  /// In en, this message translates to:
  /// **'Date and time suffix will be appended automatically.'**
  String get fileNamePrefixHelper;

  /// Preview of the exported file name
  ///
  /// In en, this message translates to:
  /// **'Preview: {preview}'**
  String fileNamePreview(String preview);

  /// Validation message when no export format is selected
  ///
  /// In en, this message translates to:
  /// **'Select at least one format to export.'**
  String get selectAtLeastOneFormat;

  /// Validation message when file name prefix is empty
  ///
  /// In en, this message translates to:
  /// **'File name prefix cannot be empty.'**
  String get fileNamePrefixRequired;

  /// Format-specific settings header in export dialog
  ///
  /// In en, this message translates to:
  /// **'Format settings'**
  String get formatSpecificSettings;

  /// Menu option to finish the inventory
  ///
  /// In en, this message translates to:
  /// **'Finish inventory'**
  String get finishInventory;

  /// Auxiliary label informing that the field is required
  ///
  /// In en, this message translates to:
  /// **'* required'**
  String get requiredField;

  /// Inventory type field label
  ///
  /// In en, this message translates to:
  /// **'Inventory type'**
  String get inventoryType;

  /// Validation message shown when the inventory type field is empty
  ///
  /// In en, this message translates to:
  /// **'Please, select an inventory type'**
  String get selectInventoryType;

  /// Inventory ID field label
  ///
  /// In en, this message translates to:
  /// **'Inventory ID'**
  String get inventoryId;

  /// Title of dialog to generate an inventory ID
  ///
  /// In en, this message translates to:
  /// **'Generate ID'**
  String get generateId;

  /// Field label for expedition name used in ID generation
  ///
  /// In en, this message translates to:
  /// **'Expedition'**
  String get expedition;

  /// Field label asking the inventory site name or abbreviation to generate the ID
  ///
  /// In en, this message translates to:
  /// **'Site name or abbreviation'**
  String get siteAbbreviation;

  /// Auxiliary label informing that the field is optional
  ///
  /// In en, this message translates to:
  /// **'* optional'**
  String get optional;

  /// Validation message shown when the inventory ID is empty
  ///
  /// In en, this message translates to:
  /// **'Please, insert an ID for the inventory'**
  String get insertInventoryId;

  /// Time duration field label
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// Label for elapsed time since inventory start
  ///
  /// In en, this message translates to:
  /// **'Elapsed time'**
  String get elapsedTime;

  /// Label for remaining time in timed inventory
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remainingTime;

  /// Field suffix and messages containing duration of time
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{minute} other{minutes}}'**
  String minutes(int howMany);

  /// Validation message shown when duration is empty
  ///
  /// In en, this message translates to:
  /// **'Insert a duration'**
  String get insertDuration;

  /// Max number of species field label
  ///
  /// In en, this message translates to:
  /// **'Max species'**
  String get maxSpecies;

  /// Validation message shown when the max of species field is empty
  ///
  /// In en, this message translates to:
  /// **'Insert the max of species'**
  String get insertMaxSpecies;

  /// Validation message shown when the max of species is lower than five
  ///
  /// In en, this message translates to:
  /// **'Must be equal or higher than 5'**
  String get mustBeBiggerThanFive;

  /// Start inventory button label
  ///
  /// In en, this message translates to:
  /// **'Start inventory'**
  String get startInventory;

  /// Message shown when the informed inventory ID already exists
  ///
  /// In en, this message translates to:
  /// **'This inventory ID already exists.'**
  String get inventoryIdAlreadyExists;

  /// Message shown if an error occurred while inserting an inventory
  ///
  /// In en, this message translates to:
  /// **'Error inserting inventory'**
  String get errorInsertingInventory;

  /// Title of report option to show species by inventory
  ///
  /// In en, this message translates to:
  /// **'Species by inventory'**
  String get reportSpeciesByInventory;

  /// Total species field label
  ///
  /// In en, this message translates to:
  /// **'Total Species'**
  String get totalSpecies;

  /// Total individuals field label
  ///
  /// In en, this message translates to:
  /// **'Total Individuals'**
  String get totalIndividuals;

  /// Title of report option to show species accumulation curve
  ///
  /// In en, this message translates to:
  /// **'Species accumulation'**
  String get speciesAccumulationCurve;

  /// Species accumulated field label
  ///
  /// In en, this message translates to:
  /// **'Species accumulated'**
  String get speciesAccumulated;

  /// Time in minutes field label
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get timeMinutes;

  /// Time in seconds field label
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get timeSeconds;

  /// Species counted field label
  ///
  /// In en, this message translates to:
  /// **'Species counted'**
  String get speciesCounted;

  /// Individuals counted field label
  ///
  /// In en, this message translates to:
  /// **'Individuals counted'**
  String get individualsCounted;

  /// Close button label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Refresh button hint
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshList;

  /// Message shown when there is no data to show
  ///
  /// In en, this message translates to:
  /// **'No data available.'**
  String get noDataAvailable;

  /// Button label to clear the selection
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// Message shown when importing an inventory
  ///
  /// In en, this message translates to:
  /// **'Importing inventory...'**
  String get importingInventory;

  /// Message shown when an inventory is imported successfully
  ///
  /// In en, this message translates to:
  /// **'Inventory imported successfully!'**
  String get inventoryImportedSuccessfully;

  /// Message shown when an inventory import failed
  ///
  /// In en, this message translates to:
  /// **'Inventory import failed.'**
  String get inventoryImportFailed;

  /// Message shown when no file is selected to import
  ///
  /// In en, this message translates to:
  /// **'No file selected.'**
  String get noFileSelected;

  /// Import button label
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// Message shown when an error occurred while importing an inventory
  ///
  /// In en, this message translates to:
  /// **'Error importing inventory.'**
  String get errorImportingInventory;

  /// Vegetation data title or label
  ///
  /// In en, this message translates to:
  /// **'Vegetation data'**
  String get vegetationData;

  /// Herbs section label in vegetation data
  ///
  /// In en, this message translates to:
  /// **'Herbs'**
  String get herbs;

  /// Distribution field label
  ///
  /// In en, this message translates to:
  /// **'Distribution'**
  String get distribution;

  /// Proportion field label
  ///
  /// In en, this message translates to:
  /// **'Proportion'**
  String get proportion;

  /// Average height field label
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// Shrubs section label in vegetation data
  ///
  /// In en, this message translates to:
  /// **'Shrubs'**
  String get shrubs;

  /// Trees section label in vegetation data
  ///
  /// In en, this message translates to:
  /// **'Trees'**
  String get trees;

  /// Notes field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// Validation message shown when proportion field is empty
  ///
  /// In en, this message translates to:
  /// **'Insert proportion'**
  String get insertProportion;

  /// Validation message shown when height field is empty
  ///
  /// In en, this message translates to:
  /// **'Insert height'**
  String get insertHeight;

  /// Message shown when an error occurred while saving a vegetation record
  ///
  /// In en, this message translates to:
  /// **'Error saving vegetation data'**
  String get errorSavingVegetation;

  /// Weather data title or label
  ///
  /// In en, this message translates to:
  /// **'Weather data'**
  String get weatherData;

  /// Cloud cover field label
  ///
  /// In en, this message translates to:
  /// **'Cloud cover'**
  String get cloudCover;

  /// Precipitation field label
  ///
  /// In en, this message translates to:
  /// **'Precipitation'**
  String get precipitation;

  /// Validation message shown when the precipitation field is empty
  ///
  /// In en, this message translates to:
  /// **'Select precipitation'**
  String get selectPrecipitation;

  /// Temperature field label
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// Wind speed field label
  ///
  /// In en, this message translates to:
  /// **'Wind speed'**
  String get windSpeed;

  /// Validation message shown when the wind speed is out of range
  ///
  /// In en, this message translates to:
  /// **'Must be between 0 and 12 bft'**
  String get windSpeedRangeError;

  /// Message shown when an error occurred while saving a weather record
  ///
  /// In en, this message translates to:
  /// **'Error saving weather data'**
  String get errorSavingWeather;

  /// Tabs and messages about species
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Species} other{Species}}'**
  String species(int howMany);

  /// Abbreviation of species in labels and edits
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{sp.} other{spp.}}'**
  String speciesAcronym(int howMany);

  /// Vegetation tab
  ///
  /// In en, this message translates to:
  /// **'Vegetation'**
  String get vegetation;

  /// Weather tab
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// Message shown when an error occurred while getting the GPS location
  ///
  /// In en, this message translates to:
  /// **'Error getting location.'**
  String get errorGettingLocation;

  /// Point of interest abbreviation in labels
  ///
  /// In en, this message translates to:
  /// **'POI'**
  String get poi;

  /// Species information expandable list title
  ///
  /// In en, this message translates to:
  /// **'Species information'**
  String get speciesInfo;

  /// Species info showing individuals count for the species in the actual list
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get count;

  /// Species info showing the record time for the species in the actual list
  ///
  /// In en, this message translates to:
  /// **'Record time'**
  String get recordTime;

  /// Messages and labels about individuals
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{individual} other{individuals}}'**
  String individual(int howMany);

  /// Species info for when the species was added after the inventory was finished
  ///
  /// In en, this message translates to:
  /// **'Out of the sample'**
  String get outOfSample;

  /// Flag for species records that are uncertain
  ///
  /// In en, this message translates to:
  /// **'Doubtful record'**
  String get doubtfulRecord;

  /// Species info for when the species was added while the inventory was active
  ///
  /// In en, this message translates to:
  /// **'Within the sample'**
  String get withinSample;

  /// Message shown when no POI was found
  ///
  /// In en, this message translates to:
  /// **'No POI found.'**
  String get noPoiFound;

  /// New POI button hint
  ///
  /// In en, this message translates to:
  /// **'New POI'**
  String get newPoi;

  /// Menu option to delete POI
  ///
  /// In en, this message translates to:
  /// **'Delete POI'**
  String get deletePoi;

  /// Decrease individuals count button hint
  ///
  /// In en, this message translates to:
  /// **'Decrease individuals count'**
  String get decreaseIndividuals;

  /// Increase individuals count button hint
  ///
  /// In en, this message translates to:
  /// **'Increase individuals count'**
  String get increaseIndividuals;

  /// Add POI button hint
  ///
  /// In en, this message translates to:
  /// **'Add POI'**
  String get addPoi;

  /// Title of dialog to edit the number of individuals of a species
  ///
  /// In en, this message translates to:
  /// **'Edit count'**
  String get editCount;

  /// Individuals count field label
  ///
  /// In en, this message translates to:
  /// **'Individuals count'**
  String get individualsCount;

  /// Menu option to delete a vegetation record
  ///
  /// In en, this message translates to:
  /// **'Delete vegetation record'**
  String get deleteVegetation;

  /// Message shown when the vegetation list is empty
  ///
  /// In en, this message translates to:
  /// **'No vegetation records.'**
  String get noVegetationFound;

  /// Weather record label used in messages
  ///
  /// In en, this message translates to:
  /// **'weather record'**
  String get weatherRecord;

  /// Message shown when the weather list is empty
  ///
  /// In en, this message translates to:
  /// **'No weather records.'**
  String get noWeatherFound;

  /// Menu option to delete a weather record
  ///
  /// In en, this message translates to:
  /// **'Delete weather record'**
  String get deleteWeather;

  /// Text hint in the nest search field
  ///
  /// In en, this message translates to:
  /// **'Find nests...'**
  String get findNests;

  /// Segmented button label for filter of inactive nests
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// Message shown when the nests list is empty
  ///
  /// In en, this message translates to:
  /// **'No nests found.'**
  String get noNestsFound;

  /// Messages and labels about nests
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{nest} other{nests}}'**
  String nest(int howMany);

  /// New nest dialog title
  ///
  /// In en, this message translates to:
  /// **'New nest'**
  String get newNest;

  /// Menu option to delete a nest
  ///
  /// In en, this message translates to:
  /// **'Delete nest'**
  String get deleteNest;

  /// Title of dialog to confirm nest fate
  ///
  /// In en, this message translates to:
  /// **'Confirm fate'**
  String get confirmFate;

  /// Nest fate field label
  ///
  /// In en, this message translates to:
  /// **'Nest fate'**
  String get nestFate;

  /// Error message when inactivating nest
  ///
  /// In en, this message translates to:
  /// **'Error inactivating nest: {errorMessage}'**
  String errorInactivatingNest(String errorMessage);

  /// Nest revision messages, tabs and labels
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Revision} other{Revisions}}'**
  String revision(int howMany);

  /// Egg messages, tabs and labels
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Egg} other{Eggs}}'**
  String egg(int howMany);

  /// Nest information expandable list title
  ///
  /// In en, this message translates to:
  /// **'Nest information'**
  String get nestInfo;

  /// Time found field label
  ///
  /// In en, this message translates to:
  /// **'Date and time found'**
  String get timeFound;

  /// Locality field label
  ///
  /// In en, this message translates to:
  /// **'Locality'**
  String get locality;

  /// Nest support field label
  ///
  /// In en, this message translates to:
  /// **'Nest support'**
  String get nestSupport;

  /// Height above ground field label
  ///
  /// In en, this message translates to:
  /// **'Height above ground'**
  String get heightAboveGround;

  /// Male field label
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// Female field label
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// Nest helpers field label
  ///
  /// In en, this message translates to:
  /// **'Nest helpers'**
  String get helpers;

  /// Message shown when the eggs list is empty
  ///
  /// In en, this message translates to:
  /// **'No eggs recorded.'**
  String get noEggsFound;

  /// Menu option to delete an egg
  ///
  /// In en, this message translates to:
  /// **'Delete egg'**
  String get deleteEgg;

  /// Message shown when the nest revision list is empty
  ///
  /// In en, this message translates to:
  /// **'No revisions recorded.'**
  String get noRevisionsFound;

  /// Menu option to delete a nest revision
  ///
  /// In en, this message translates to:
  /// **'Delete nest revision'**
  String get deleteRevision;

  /// Nest owner section label
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// Nidoparasite section label
  ///
  /// In en, this message translates to:
  /// **'Nidoparasite'**
  String get nidoparasite;

  /// Nestling messages and labels
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Nestling} other{Nestlings}}'**
  String nestling(int howMany);

  /// Add egg dialog title
  ///
  /// In en, this message translates to:
  /// **'Add egg'**
  String get addEgg;

  /// Field number field label
  ///
  /// In en, this message translates to:
  /// **'Field number'**
  String get fieldNumber;

  /// Validation message shown when the field number is empty
  ///
  /// In en, this message translates to:
  /// **'Insert the field number'**
  String get insertFieldNumber;

  /// Validation message shown when the species is empty
  ///
  /// In en, this message translates to:
  /// **'Select a species'**
  String get selectSpecies;

  /// Egg shape field label
  ///
  /// In en, this message translates to:
  /// **'Egg shape'**
  String get eggShape;

  /// Width field label
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// Length field label
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get length;

  /// Weight field label
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// Message shown when an egg already exists with the same field number
  ///
  /// In en, this message translates to:
  /// **'An egg with this field number already exists.'**
  String get errorEggAlreadyExists;

  /// Message shown when an error occurred while saving an egg
  ///
  /// In en, this message translates to:
  /// **'Error saving egg.'**
  String get errorSavingEgg;

  /// Validation message shown when locality name is empty
  ///
  /// In en, this message translates to:
  /// **'Please, insert locality name'**
  String get insertLocality;

  /// Validation message shown when nest support is empty
  ///
  /// In en, this message translates to:
  /// **'Please, insert nest support'**
  String get insertNestSupport;

  /// Message shown when a nest already exists with the same field number
  ///
  /// In en, this message translates to:
  /// **'A nest with this field number already exists.'**
  String get errorNestAlreadyExists;

  /// Message shown when an error occurred while saving a nest
  ///
  /// In en, this message translates to:
  /// **'Error saving nest.'**
  String get errorSavingNest;

  /// New nest revision dialog title
  ///
  /// In en, this message translates to:
  /// **'Nest revision'**
  String get nestRevision;

  /// Nest status field label
  ///
  /// In en, this message translates to:
  /// **'Nest status'**
  String get nestStatus;

  /// Nest phase field label
  ///
  /// In en, this message translates to:
  /// **'Nest phase'**
  String get nestPhase;

  /// Validation message shown when the nest status is empty
  ///
  /// In en, this message translates to:
  /// **'Select nest status'**
  String get selectNestStatus;

  /// Validation message shown when the nest phase is empty
  ///
  /// In en, this message translates to:
  /// **'Select nest phase'**
  String get selectNestPhase;

  /// Message shown when the nest phase is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid nest phase'**
  String get invalidNestPhase;

  /// Validation message shown when the egg shape is empty
  ///
  /// In en, this message translates to:
  /// **'Select egg shape'**
  String get selectEggShape;

  /// Philornis larvae present field label
  ///
  /// In en, this message translates to:
  /// **'Philornis larvae present'**
  String get philornisLarvaePresent;

  /// Message shown when an error occurred while saving a nest revision
  ///
  /// In en, this message translates to:
  /// **'Error saving nest revision.'**
  String get errorSavingRevision;

  /// Text hint in the specimen search field
  ///
  /// In en, this message translates to:
  /// **'Find specimens...'**
  String get findSpecimens;

  /// Message shown when the specimens list is empty
  ///
  /// In en, this message translates to:
  /// **'No specimen collected.'**
  String get noSpecimenCollected;

  /// New specimen dialog title
  ///
  /// In en, this message translates to:
  /// **'New specimen'**
  String get newSpecimen;

  /// Menu option to delete a specimen
  ///
  /// In en, this message translates to:
  /// **'Delete specimen'**
  String get deleteSpecimen;

  /// Specimen type field label
  ///
  /// In en, this message translates to:
  /// **'Specimen type'**
  String get specimenType;

  /// Message shown when a specimen already exists with the same field number
  ///
  /// In en, this message translates to:
  /// **'A specimen with this field number already exists.'**
  String get errorSpecimenAlreadyExists;

  /// Message shown when an error occurred while saving a specimen
  ///
  /// In en, this message translates to:
  /// **'Error saving specimen.'**
  String get errorSavingSpecimen;

  /// Images titles, messages and labels
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Image} other{Images}}'**
  String images(int howMany);

  /// Message shown when the images list is empty
  ///
  /// In en, this message translates to:
  /// **'No images found.'**
  String get noImagesFound;

  /// Add image dialog title
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get addImage;

  /// Gallery button label
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// Camera button label
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// Message shown when the permission was denied
  ///
  /// In en, this message translates to:
  /// **'Permission denied.'**
  String get permissionDenied;

  /// Message shown when the permission was denied permanently
  ///
  /// In en, this message translates to:
  /// **'Permission denied permanently.'**
  String get permissionDeniedPermanently;

  /// Menu option to share an image
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImage;

  /// Menu option to edit the image notes
  ///
  /// In en, this message translates to:
  /// **'Edit image notes'**
  String get editImageNotes;

  /// Menu option to delete an image
  ///
  /// In en, this message translates to:
  /// **'Delete image'**
  String get deleteImage;

  /// Edit notes dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit notes'**
  String get editNotes;

  /// Image details dialog title
  ///
  /// In en, this message translates to:
  /// **'Image details'**
  String get imageDetails;

  /// Message when inventory was exported
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Inventory exported!} other{Inventories exported!}}'**
  String inventoryExported(int howMany);

  /// Subject when exporting inventories
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Inventory data} other{Inventories data}}'**
  String inventoryData(int howMany);

  /// Error message when exporting inventories
  ///
  /// In en, this message translates to:
  /// **'Error exporting {howMany, plural, one{inventory} other{inventories}}: {errorMessage}'**
  String errorExportingInventory(int howMany, String errorMessage);

  /// Title of the one-time onboarding screen that explains inventory export changes
  ///
  /// In en, this message translates to:
  /// **'Export changes'**
  String get inventoryExportOnboardingTitle;

  /// Introductory message on the inventory export onboarding screen
  ///
  /// In en, this message translates to:
  /// **'For best compatibility, CSV and Excel exports now use a new file structure.'**
  String get inventoryExportOnboardingMessage;

  /// Section title for CSV changes on the inventory export onboarding screen
  ///
  /// In en, this message translates to:
  /// **'CSV exports'**
  String get inventoryExportOnboardingCsvTitle;

  /// Description of the new CSV export behavior for inventories
  ///
  /// In en, this message translates to:
  /// **'CSV exports now generate 3 separate files, and each file can include data from more than one inventory.'**
  String get inventoryExportOnboardingCsvDescription;

  /// Section title for Excel changes on the inventory export onboarding screen
  ///
  /// In en, this message translates to:
  /// **'Excel exports'**
  String get inventoryExportOnboardingExcelTitle;

  /// Description of the new Excel export behavior for inventories
  ///
  /// In en, this message translates to:
  /// **'Excel exports now generate 1 file with 4 tabs, and the workbook can include data from more than one inventory.'**
  String get inventoryExportOnboardingExcelDescription;

  /// Support contact shown on the inventory export onboarding screen
  ///
  /// In en, this message translates to:
  /// **'If you have any questions, please contact support@xolmis.app.'**
  String get inventoryExportOnboardingSupport;

  /// Button label used to close the inventory export onboarding screen
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get inventoryExportOnboardingAction;

  /// Message when nest was exported
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Nest exported!} other{Nests exported!}}'**
  String nestExported(int howMany);

  /// Subject when exporting nest
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Nest data} other{Nests data}}'**
  String nestData(int howMany);

  /// Error message when exporting nests
  ///
  /// In en, this message translates to:
  /// **'Error exporting {howMany, plural, one{nest} other{nests}}: {errorMessage}'**
  String errorExportingNest(int howMany, String errorMessage);

  /// Message when specimen was exported
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Specimen exported!} other{Specimens exported!}}'**
  String specimenExported(int howMany);

  /// Subject when exporting specimen
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{Specimen data} other{Specimens data}}'**
  String specimenData(int howMany);

  /// Error message when exporting specimens
  ///
  /// In en, this message translates to:
  /// **'Error exporting {howMany, plural, one{specimen} other{specimens}}: {errorMessage}'**
  String errorExportingSpecimen(int howMany, String errorMessage);

  /// Hint in the species' search field
  ///
  /// In en, this message translates to:
  /// **'Find species'**
  String get findSpecies;

  /// Add species dialog title and text hint in find species field
  ///
  /// In en, this message translates to:
  /// **'Add species'**
  String get addSpecies;

  /// Add custom species dialog title
  ///
  /// In en, this message translates to:
  /// **'Add custom species'**
  String get addCustomSpecies;

  /// Menu option to delete a species
  ///
  /// In en, this message translates to:
  /// **'Delete species'**
  String get deleteSpecies;

  /// Menu option to add notes to a species
  ///
  /// In en, this message translates to:
  /// **'Species notes'**
  String get speciesNotes;

  /// Message shown when the species list is empty
  ///
  /// In en, this message translates to:
  /// **'No species recorded'**
  String get noSpeciesFound;

  /// Species name field label
  ///
  /// In en, this message translates to:
  /// **'Species name'**
  String get speciesName;

  /// Message shown when a species is already in the list
  ///
  /// In en, this message translates to:
  /// **'Species already added to the list'**
  String get errorSpeciesAlreadyExists;

  /// Menu option to add species to the sample
  ///
  /// In en, this message translates to:
  /// **'Add to the sample'**
  String get addSpeciesToSample;

  /// Menu option to remove species from the sample
  ///
  /// In en, this message translates to:
  /// **'Remove from the sample'**
  String get removeSpeciesFromSample;

  /// Menu option to reactivate a finished inventory
  ///
  /// In en, this message translates to:
  /// **'Reactivate inventory'**
  String get reactivateInventory;

  /// Dialog title when a Mackinnon list was finished
  ///
  /// In en, this message translates to:
  /// **'List finished'**
  String get listFinished;

  /// Message asking user to take action when a Mackinnon list was finished
  ///
  /// In en, this message translates to:
  /// **'The list reached the maximum of species. Do you want to start the next list or finish now?'**
  String get listFinishedMessage;

  /// Button caption to start the next Mackinnon list
  ///
  /// In en, this message translates to:
  /// **'Start next list'**
  String get startNextList;

  /// Menu option to edit a specimen
  ///
  /// In en, this message translates to:
  /// **'Edit specimen'**
  String get editSpecimen;

  /// Menu option to edit a nest
  ///
  /// In en, this message translates to:
  /// **'Edit nest'**
  String get editNest;

  /// Menu option to edit a nest revision
  ///
  /// In en, this message translates to:
  /// **'Edit nest revision'**
  String get editNestRevision;

  /// Menu option to edit an egg
  ///
  /// In en, this message translates to:
  /// **'Edit egg'**
  String get editEgg;

  /// Menu option to edit a weather record
  ///
  /// In en, this message translates to:
  /// **'Edit weather'**
  String get editWeather;

  /// Menu option to edit a vegetation record
  ///
  /// In en, this message translates to:
  /// **'Edit vegetation'**
  String get editVegetation;

  /// Menu option to edit an inventory ID
  ///
  /// In en, this message translates to:
  /// **'Edit ID'**
  String get editInventoryId;

  /// Title of dialog to confirm deletion of species in other inventories
  ///
  /// In en, this message translates to:
  /// **'Delete species'**
  String get confirmDeleteSpecies;

  /// Message of dialog to confirm deletion of species in other inventories
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete {speciesName} from other active inventories?'**
  String confirmDeleteSpeciesMessage(String speciesName);

  /// Inventory rules tab
  ///
  /// In en, this message translates to:
  /// **'Inventory rules'**
  String get inventoryRules;

  /// Settings option to define how species are propagated to other active inventories
  ///
  /// In en, this message translates to:
  /// **'Species propagation from inactive inventories'**
  String get speciesPropagationBehavior;

  /// Policy option to always propagate species to other active inventories
  ///
  /// In en, this message translates to:
  /// **'Always propagate'**
  String get speciesPropagationAlways;

  /// Policy option to ask before propagating species to other active inventories
  ///
  /// In en, this message translates to:
  /// **'Always ask'**
  String get speciesPropagationAsk;

  /// Policy option to never propagate species to other active inventories
  ///
  /// In en, this message translates to:
  /// **'Never propagate'**
  String get speciesPropagationNever;

  /// Title of dialog to confirm species propagation to other active inventories
  ///
  /// In en, this message translates to:
  /// **'Propagate species'**
  String get confirmPropagateSpecies;

  /// Message of dialog to confirm species propagation
  ///
  /// In en, this message translates to:
  /// **'Do you want to add {speciesName} to other active inventories?'**
  String confirmPropagateSpeciesMessage(String speciesName);

  /// Affirmative button label
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// Negative button label
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// New journal entry screen title and button hint
  ///
  /// In en, this message translates to:
  /// **'New journal entry'**
  String get newJournalEntry;

  /// Menu option to sort by last modified date
  ///
  /// In en, this message translates to:
  /// **'Sort by Last Modified Time'**
  String get sortByLastModified;

  /// Menu option to sort by title text
  ///
  /// In en, this message translates to:
  /// **'Sort by Title'**
  String get sortByTitle;

  /// Field journal search bar hint
  ///
  /// In en, this message translates to:
  /// **'Find journal entries'**
  String get findJournalEntries;

  /// Message when no journal entries are found
  ///
  /// In en, this message translates to:
  /// **'No journal entries found.'**
  String get noJournalEntriesFound;

  /// Title field label
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// Validation message for title field
  ///
  /// In en, this message translates to:
  /// **'Insert a title for the journal entry'**
  String get insertTitle;

  /// Error message when saving journal entry
  ///
  /// In en, this message translates to:
  /// **'Error saving journal entry'**
  String get errorSavingJournalEntry;

  /// Menu option to delete a field journal entry
  ///
  /// In en, this message translates to:
  /// **'Delete journal entry'**
  String get deleteJournalEntry;

  /// Menu option to edit a field journal entry
  ///
  /// In en, this message translates to:
  /// **'Edit journal entry'**
  String get editJournalEntry;

  /// Menu option to change a field journal note background color
  ///
  /// In en, this message translates to:
  /// **'Change note color'**
  String get changeJournalColor;

  /// Dialog title to choose a field journal note background color
  ///
  /// In en, this message translates to:
  /// **'Select note color'**
  String get selectJournalColor;

  /// Title for statistics screen and labels
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// Message shown when no species is selected in statistics
  ///
  /// In en, this message translates to:
  /// **'Select a species to show the statistics'**
  String get selectSpeciesToShowStats;

  /// Per species section title in statistics
  ///
  /// In en, this message translates to:
  /// **'Per species'**
  String get perSpecies;

  /// Total of records card title in statistics
  ///
  /// In en, this message translates to:
  /// **'Total of records'**
  String get totalRecords;

  /// Records per month card title in statistics
  ///
  /// In en, this message translates to:
  /// **'Records per month'**
  String get recordsPerMonth;

  /// Records per year card title in statistics
  ///
  /// In en, this message translates to:
  /// **'Records per year'**
  String get recordsPerYear;

  /// Add coordinates button hint
  ///
  /// In en, this message translates to:
  /// **'Add coordinates'**
  String get addCoordinates;

  /// Recorded species card title in statistics
  ///
  /// In en, this message translates to:
  /// **'recorded species'**
  String get recordedSpecies;

  /// Top most recorded species card title in statistics
  ///
  /// In en, this message translates to:
  /// **'Top {howMany} most recorded species'**
  String topSpecies(int howMany);

  /// Survey hours card title in statistics
  ///
  /// In en, this message translates to:
  /// **'survey hours'**
  String get surveyHours;

  /// Average survey hours card title in statistics
  ///
  /// In en, this message translates to:
  /// **'average survey hours'**
  String get averageSurveyHours;

  /// Pending segmented button label in specimens
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// Archived segmented button label in specimens
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// Menu option to archive a specimen
  ///
  /// In en, this message translates to:
  /// **'Archive specimen'**
  String get archiveSpecimen;

  /// Male name or ID field hint
  ///
  /// In en, this message translates to:
  /// **'Male name or ID'**
  String get maleNameOrId;

  /// Female name or ID field hint
  ///
  /// In en, this message translates to:
  /// **'Female name or ID'**
  String get femaleNameOrId;

  /// Helpers names or IDs field hint
  ///
  /// In en, this message translates to:
  /// **'Helpers names or IDs'**
  String get helpersNamesOrIds;

  /// Plant species or support type field hint
  ///
  /// In en, this message translates to:
  /// **'Plant species or support type'**
  String get plantSpeciesOrSupportType;

  /// Description of the format numbers option in settings
  ///
  /// In en, this message translates to:
  /// **'Uncheck this to format numbers with point as decimal separator'**
  String get formatNumbersDescription;

  /// Select all menu and button label
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// Message shown when exporting data
  ///
  /// In en, this message translates to:
  /// **'Exporting...'**
  String get exporting;

  /// Message shown when there is no data to export
  ///
  /// In en, this message translates to:
  /// **'No data to export.'**
  String get noDataToExport;

  /// Message shown when exporting data
  ///
  /// In en, this message translates to:
  /// **'Exporting, please wait...'**
  String get exportingPleaseWait;

  /// Error title
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorTitle;

  /// Warning title
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warningTitle;

  /// Action label to proceed with an operation
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// Title shown when the user attempts to change inventory type while editing
  ///
  /// In en, this message translates to:
  /// **'Change inventory type?'**
  String get inventoryTypeChangeWarningTitle;

  /// Warning message shown before applying inventory type change in edit screen
  ///
  /// In en, this message translates to:
  /// **'Changing from {currentType} to {newType} may alter assumptions and protocol-specific premises of this inventory. Continue with this change?'**
  String inventoryTypeChangeWarningMessage(String currentType, String newType);

  /// Dialog title shown when inventory start time changes in edit screen
  ///
  /// In en, this message translates to:
  /// **'Update related record times?'**
  String get startTimeChangeWarningTitle;

  /// Dialog message asking whether to shift species times after start time change
  ///
  /// In en, this message translates to:
  /// **'The start time changed. Do you want to update associated species, POI, vegetation, and weather record times based on their relative offset from the original start time?'**
  String get startTimeChangeWarningMessage;

  /// Action to keep species times unchanged after start time edit
  ///
  /// In en, this message translates to:
  /// **'Keep current times'**
  String get keepSpeciesTimes;

  /// Action to shift species times after start time edit
  ///
  /// In en, this message translates to:
  /// **'Update related times'**
  String get updateSpeciesTimes;

  /// Settings option to remind missing vegetation data
  ///
  /// In en, this message translates to:
  /// **'Remind missing vegetation data'**
  String get remindMissingVegetationData;

  /// Settings option to remind missing weather data
  ///
  /// In en, this message translates to:
  /// **'Remind missing weather data'**
  String get remindMissingWeatherData;

  /// Message shown when there is no vegetation data
  ///
  /// In en, this message translates to:
  /// **'There is no vegetation data.'**
  String get missingVegetationData;

  /// Message shown when there is no weather data
  ///
  /// In en, this message translates to:
  /// **'There is no weather data.'**
  String get missingWeatherData;

  /// Add button label
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// Ignore button label
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get ignoreButton;

  /// Message shown when the observer abbreviation is missing
  ///
  /// In en, this message translates to:
  /// **'Observer abbreviation is missing. Please add it in the settings.'**
  String get observerAbbreviationMissing;

  /// Message shown when the value is not a number
  ///
  /// In en, this message translates to:
  /// **'Invalid numeric value'**
  String get invalidNumericValue;

  /// Message shown when there are no revisions for a nest
  ///
  /// In en, this message translates to:
  /// **'There are no revisions for this nest. Add at least one revision.'**
  String get nestRevisionsMissing;

  /// Dialog title to edit a locality
  ///
  /// In en, this message translates to:
  /// **'Edit locality'**
  String get editLocality;

  /// Dialog title and menu option to add/edit notes
  ///
  /// In en, this message translates to:
  /// **'Add/edit notes'**
  String get addEditNotes;

  /// Menu option to export to KML
  ///
  /// In en, this message translates to:
  /// **'Export KML'**
  String get exportKml;

  /// Edit button label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Message shown when there are no POIs to export
  ///
  /// In en, this message translates to:
  /// **'No POIs to export.'**
  String get noPoisToExport;

  /// Total species within sample card title in statistics
  ///
  /// In en, this message translates to:
  /// **'Species within sample'**
  String get totalSpeciesWithinSample;

  /// Details button label
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Menu option to edit inventory details
  ///
  /// In en, this message translates to:
  /// **'Inventory details'**
  String get editInventoryDetails;

  /// Menu option to discard an inventory
  ///
  /// In en, this message translates to:
  /// **'Discarded inventory'**
  String get discardedInventory;

  /// Error message when importing inventories with a format error
  ///
  /// In en, this message translates to:
  /// **'Format error importing inventory: {errorMessage}'**
  String errorImportingInventoryWithFormatError(String errorMessage);

  /// Message when inventories are imported successfully
  ///
  /// In en, this message translates to:
  /// **'Inventories imported successfully: {howMany}'**
  String inventoriesImportedSuccessfully(int howMany);

  /// Message when import is completed with errors
  ///
  /// In en, this message translates to:
  /// **'Import completed with errors: {successfullyImportedCount} successful, {importErrorsCount} errors'**
  String importCompletedWithErrors(int successfullyImportedCount, int importErrorsCount);

  /// Detailed summary for import operations with conflict handling
  ///
  /// In en, this message translates to:
  /// **'Import finished: {newCount} new, {updatedCount} updated, {skippedCount} skipped, {errorsCount} errors'**
  String importCompletedSummary(int newCount, int updatedCount, int skippedCount, int errorsCount);

  /// Message shown when user cancels import after conflict prompt
  ///
  /// In en, this message translates to:
  /// **'Import cancelled.'**
  String get importCancelled;

  /// Settings title for choosing import behavior when records already exist
  ///
  /// In en, this message translates to:
  /// **'Existing records on import'**
  String get importExistingRecords;

  /// Import policy option to ask the user when conflicts are found
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get importPolicyAskEveryTime;

  /// Import policy option to overwrite existing records
  ///
  /// In en, this message translates to:
  /// **'Update existing records'**
  String get importPolicyUpdateExisting;

  /// Import policy option to keep existing records untouched
  ///
  /// In en, this message translates to:
  /// **'Skip existing records'**
  String get importPolicySkipExisting;

  /// Title of the dialog shown when imported records already exist
  ///
  /// In en, this message translates to:
  /// **'Existing records found'**
  String get importConflictDialogTitle;

  /// Dialog message shown when import conflicts are detected
  ///
  /// In en, this message translates to:
  /// **'{conflictsCount} imported records already exist locally. What do you want to do?'**
  String importConflictDialogMessage(int conflictsCount);

  /// Action label to update existing records during import
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get importConflictDialogUpdateAction;

  /// Action label to skip existing records during import
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get importConflictDialogSkipAction;

  /// Settings section title for import and export options
  ///
  /// In en, this message translates to:
  /// **'Import and export'**
  String get importAndExport;

  /// Message when failed to import an inventory
  ///
  /// In en, this message translates to:
  /// **'Failed to import inventory with ID: {id}'**
  String failedToImportInventoryWithId(String id);

  /// Message when the JSON format is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON format. Expected an object or an array.'**
  String get invalidJsonFormatExpectedObjectOrArray;

  /// Message when importing nests
  ///
  /// In en, this message translates to:
  /// **'Importing nests'**
  String get importingNests;

  /// Error message when importing nests
  ///
  /// In en, this message translates to:
  /// **'Error importing nests'**
  String get errorImportingNests;

  /// Error message when importing nests with a format error
  ///
  /// In en, this message translates to:
  /// **'Format error importing nest: {errorMessage}'**
  String errorImportingNestsWithFormatError(String errorMessage);

  /// Message when nests are imported successfully
  ///
  /// In en, this message translates to:
  /// **'Nests imported successfully: {howMany}'**
  String nestsImportedSuccessfully(int howMany);

  /// Message when failed to import a nest
  ///
  /// In en, this message translates to:
  /// **'Failed to import nest with ID: {id}'**
  String failedToImportNestWithId(int id);

  /// Plain text export format option
  ///
  /// In en, this message translates to:
  /// **'Plain text'**
  String get plainText;

  /// Settings backup section title
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// Create backup settings tile title
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get createBackup;

  /// Share backup title
  ///
  /// In en, this message translates to:
  /// **'Send backup to...'**
  String get sendBackupTo;

  /// Message when backup is created and shared successfully
  ///
  /// In en, this message translates to:
  /// **'Backup created and shared successfully'**
  String get backupCreatedAndSharedSuccessfully;

  /// Error message when creating backup
  ///
  /// In en, this message translates to:
  /// **'Error creating backup'**
  String get errorCreatingBackup;

  /// Error message when backup is not found
  ///
  /// In en, this message translates to:
  /// **'Backup not found'**
  String get errorBackupNotFound;

  /// Restore button label
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// Restore backup confirmation dialog text
  ///
  /// In en, this message translates to:
  /// **'Current data will be replaced by the backup and some data could be lost. Are you sure you want to proceed?'**
  String get restoreBackupConfirmation;

  /// Restore backup settings tile title
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreBackup;

  /// Restore backup images only confirmation dialog text
  ///
  /// In en, this message translates to:
  /// **'Only the images of the backup file will be restored. Are you sure you want to proceed?'**
  String get restoreBackupImagesOnlyConfirmation;

  /// Restore images only checkbox label
  ///
  /// In en, this message translates to:
  /// **'Restore images only'**
  String get restoreBackupImagesOnly;

  /// Restore images only checkbox description
  ///
  /// In en, this message translates to:
  /// **'Restore only the images in the backup file. Do not restore database.'**
  String get restoreBackupImagesOnlyDescription;

  /// Message when images are restored successfully
  ///
  /// In en, this message translates to:
  /// **'{howMany} images restored successfully!'**
  String imagesRestoredSuccessfully(int howMany);

  /// Message when backup is restored successfully
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully! Restart the app to apply the changes.'**
  String get backupRestoredSuccessfully;

  /// Error message when restoring backup
  ///
  /// In en, this message translates to:
  /// **'Error restoring backup'**
  String get errorRestoringBackup;

  /// Message when backing up data
  ///
  /// In en, this message translates to:
  /// **'Backing up data'**
  String get backingUpData;

  /// Message when restoring data
  ///
  /// In en, this message translates to:
  /// **'Restoring data'**
  String get restoringData;

  /// Message when importing specimens
  ///
  /// In en, this message translates to:
  /// **'Importing specimens'**
  String get importingSpecimens;

  /// Error message when importing specimens
  ///
  /// In en, this message translates to:
  /// **'Error importing specimens'**
  String get errorImportingSpecimens;

  /// Error message when importing specimens with a format error
  ///
  /// In en, this message translates to:
  /// **'Format error importing specimen: {errorMessage}'**
  String errorImportingSpecimensWithFormatError(String errorMessage);

  /// Message when specimens are imported successfully
  ///
  /// In en, this message translates to:
  /// **'Specimens imported successfully: {howMany}'**
  String specimensImportedSuccessfully(int howMany);

  /// Message when failed to import a specimen
  ///
  /// In en, this message translates to:
  /// **'Failed to import specimen with ID: {id}'**
  String failedToImportSpecimenWithId(int id);

  /// Error message when cloud cover is out of range
  ///
  /// In en, this message translates to:
  /// **'Cloud cover must be between 0 and 100'**
  String get cloudCoverRangeError;

  /// Error message when relative humidity is out of range
  ///
  /// In en, this message translates to:
  /// **'Relative humidity must be between 0 and 100'**
  String get relativeHumidityRangeError;

  /// Atmospheric pressure field label
  ///
  /// In en, this message translates to:
  /// **'Atmospheric pressure'**
  String get atmosphericPressure;

  /// Relative humidity field label
  ///
  /// In en, this message translates to:
  /// **'Relative humidity'**
  String get relativeHumidity;

  /// Total of observers field label
  ///
  /// In en, this message translates to:
  /// **'Total of observers'**
  String get totalOfObservers;

  /// Enter coordinates dialog title
  ///
  /// In en, this message translates to:
  /// **'Enter coordinates'**
  String get enterCoordinates;

  /// Latitude field label
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// Longitude field label
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// Error message when the latitude is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid latitude'**
  String get invalidLatitude;

  /// Error message when the longitude is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid longitude'**
  String get invalidLongitude;

  /// Error message when a field is empty
  ///
  /// In en, this message translates to:
  /// **'Field cannot be empty'**
  String get fieldCannotBeEmpty;

  /// Location error dialog title
  ///
  /// In en, this message translates to:
  /// **'Location error'**
  String get locationError;

  /// Location error dialog message
  ///
  /// In en, this message translates to:
  /// **'Could not get GPS location'**
  String get couldNotGetGpsLocation;

  /// Message shown when location permission is denied
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDeniedMessage;

  /// Message shown when location permission is permanently denied
  ///
  /// In en, this message translates to:
  /// **'Location permission denied permanently. Open settings to allow access.'**
  String get locationPermissionPermanentlyDeniedMessage;

  /// Message shown when device location service is disabled
  ///
  /// In en, this message translates to:
  /// **'Device GPS is turned off. Enable location in settings.'**
  String get locationServiceDisabledMessage;

  /// Message shown when GPS acquisition times out
  ///
  /// In en, this message translates to:
  /// **'Timed out while getting GPS location. Try again or enter coordinates manually.'**
  String get locationTimeoutMessage;

  /// Open settings button label
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// Message shown while inventory finalization is in progress
  ///
  /// In en, this message translates to:
  /// **'Finishing inventory... please wait'**
  String get finishingInventoryPleaseWait;

  /// Continue without button label
  ///
  /// In en, this message translates to:
  /// **'Continue without'**
  String get continueWithout;

  /// Enter manually button label
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get enterManually;

  /// Distance field label
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// Flight height field label
  ///
  /// In en, this message translates to:
  /// **'Flight height'**
  String get flightHeight;

  /// Flight direction field label
  ///
  /// In en, this message translates to:
  /// **'Flight direction'**
  String get flightDirection;

  /// Insert count field label
  ///
  /// In en, this message translates to:
  /// **'Insert count'**
  String get insertCount;

  /// Validation message for insert count field
  ///
  /// In en, this message translates to:
  /// **'Insert a valid number'**
  String get insertValidNumber;

  /// Wind direction field label
  ///
  /// In en, this message translates to:
  /// **'Wind direction'**
  String get windDirection;

  /// Reactivate button label
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get reactivate;

  /// Title of dialog to confirm reactivating a nest or inventory
  ///
  /// In en, this message translates to:
  /// **'Confirm reactivate'**
  String get confirmReactivate;

  /// Message asking confirmation to reactivate a nest or inventory
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reactivate {gender, select, male{this} female{this} other{this}} {what} ({which})?'**
  String confirmReactivateMessage(String gender, String what, String which);

  /// Archive button label
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// Platinum Sponsor field label
  ///
  /// In en, this message translates to:
  /// **'Platinum Sponsor'**
  String get platinumSponsor;

  /// Changelog button label
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get changelog;

  /// View License button label
  ///
  /// In en, this message translates to:
  /// **'View License'**
  String get viewLicense;

  /// Open Source Licenses button label
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get openSourceLicenses;

  /// Sort by button label
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// Start time field label
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get startTime;

  /// End time field label
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get endTime;

  /// Direction field label
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get direction;

  /// Ascending direction option
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get ascending;

  /// Descending direction option
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get descending;

  /// Found time field label
  ///
  /// In en, this message translates to:
  /// **'Found time'**
  String get foundTime;

  /// Last time field label
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get lastTime;

  /// Creation time field label
  ///
  /// In en, this message translates to:
  /// **'Creation time'**
  String get creationTime;

  /// Last modified time field label
  ///
  /// In en, this message translates to:
  /// **'Last modified time'**
  String get lastModifiedTime;

  /// Sample time field label
  ///
  /// In en, this message translates to:
  /// **'Sample time'**
  String get sampleTime;

  /// Refresh button label
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Message when inventory ID is updated successfully
  ///
  /// In en, this message translates to:
  /// **'Inventory ID updated successfully!'**
  String get inventoryIdUpdated;

  /// Message when species upgrade fails
  ///
  /// In en, this message translates to:
  /// **'Species upgrade failed'**
  String get speciesUpgradeFailed;

  /// Country field label
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// Species search section label
  ///
  /// In en, this message translates to:
  /// **'Species search'**
  String get speciesSearch;

  /// Message shown when no inventory is selected
  ///
  /// In en, this message translates to:
  /// **'Select an inventory to view its details'**
  String get selectInventoryToView;

  /// Message shown when no nest is selected
  ///
  /// In en, this message translates to:
  /// **'Select a nest to view its details'**
  String get selectNestToView;

  /// Message shown when no specimen is selected
  ///
  /// In en, this message translates to:
  /// **'Select a specimen to view its details'**
  String get selectSpecimenToView;

  /// Message shown when no note is selected
  ///
  /// In en, this message translates to:
  /// **'Select a note to view its details'**
  String get selectJournalToView;

  /// Suggest a feature or report an issue button label
  ///
  /// In en, this message translates to:
  /// **'Suggest a feature or report an issue'**
  String get suggestFeatureOrReportIssue;

  /// Localities surveyed field label
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{locality} other{localities}} surveyed'**
  String localitiesSurveyed(int howMany);

  /// Days surveyed field label
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{day} other{days}} surveyed'**
  String daysSurveyed(int howMany);

  /// POIs recorded field label
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{POI} other{POIs}} recorded'**
  String poisRecorded(int howMany);

  /// See all button label
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// Apparent success rate field label
  ///
  /// In en, this message translates to:
  /// **'apparent success'**
  String get apparentSuccessRate;

  /// Nidoparasitism rate field label
  ///
  /// In en, this message translates to:
  /// **'nidoparasitism'**
  String get nidoparasitismRate;

  /// Detection rate field label
  ///
  /// In en, this message translates to:
  /// **'detection rate'**
  String get detectionRate;

  /// Species richness field label
  ///
  /// In en, this message translates to:
  /// **'Species richness'**
  String get speciesRichness;

  /// Total richness field label
  ///
  /// In en, this message translates to:
  /// **'total richness'**
  String get totalRichness;

  /// Average richness field label
  ///
  /// In en, this message translates to:
  /// **'average richness'**
  String get averageRichness;

  /// Relative frequency field label
  ///
  /// In en, this message translates to:
  /// **'Relative Frequency'**
  String get relativeFrequency;

  /// Relative abundance field label
  ///
  /// In en, this message translates to:
  /// **'relative abundance'**
  String get relativeAbundance;

  /// Records by hour field label
  ///
  /// In en, this message translates to:
  /// **'Records by hour'**
  String get recordsByHour;

  /// Total abundance field label
  ///
  /// In en, this message translates to:
  /// **'total abundance'**
  String get totalAbundance;

  /// Selected inventories field label
  ///
  /// In en, this message translates to:
  /// **'selected inventories'**
  String get selectedInventories;

  /// Error message when parsing array item fails
  ///
  /// In en, this message translates to:
  /// **'Error parsing array item: {errorMessage} \nItem: {item}'**
  String errorParsingArrayItem(String item, String errorMessage);

  /// Error message when unexpected array item is encountered
  ///
  /// In en, this message translates to:
  /// **'Unexpected item in JSON array: {item}'**
  String errorUnexpectedArrayItem(String item);

  /// Error message when parsing inventories array item fails
  ///
  /// In en, this message translates to:
  /// **'Error parsing \'inventories\' array item: {errorMessage} \nItem: {item}'**
  String errorParsingInventoriesArrayItem(String item, String errorMessage);

  /// Error message when unexpected inventories array item is encountered
  ///
  /// In en, this message translates to:
  /// **'Unexpected item in \'inventories\' JSON array: {item}'**
  String errorUnexpectedInventoriesArrayItem(String item);

  /// Error message when parsing object fails
  ///
  /// In en, this message translates to:
  /// **'Error parsing object: {errorMessage}'**
  String errorParsingObject(String errorMessage);

  /// Message shown when no inventories are found in the imported file
  ///
  /// In en, this message translates to:
  /// **'No inventories found in the imported file.'**
  String get noInventoriesFoundInFile;

  /// Message shown when no valid inventories are found in the imported file
  ///
  /// In en, this message translates to:
  /// **'No valid inventories found in the imported file.'**
  String get noValidInventoriesFoundInFile;

  /// Error message when importing inventory fails
  ///
  /// In en, this message translates to:
  /// **'Error importing inventory {inventoryId}: {errorMessage}'**
  String errorImportingInventoryWithId(String inventoryId, String errorMessage);

  /// Error message when parsing nests array item fails
  ///
  /// In en, this message translates to:
  /// **'Error parsing \'nests\' array item: {errorMessage} \nItem: {item}'**
  String errorParsingNestsArrayItem(String item, String errorMessage);

  /// Error message when unexpected nests array item is encountered
  ///
  /// In en, this message translates to:
  /// **'Unexpected item in \'nests\' JSON array: {item}'**
  String errorUnexpectedNestsArrayItem(String item);

  /// Error message when parsing specimens array item fails
  ///
  /// In en, this message translates to:
  /// **'Error parsing \'specimens\' array item: {errorMessage} \nItem: {item}'**
  String errorParsingSpecimensArrayItem(String item, String errorMessage);

  /// Error message when unexpected specimens array item is encountered
  ///
  /// In en, this message translates to:
  /// **'Unexpected item in \'specimens\' JSON array: {item}'**
  String errorUnexpectedSpecimensArrayItem(String item);

  /// Insert observer button label
  ///
  /// In en, this message translates to:
  /// **'Insert observer'**
  String get insertObserver;

  /// Selected nests field label
  ///
  /// In en, this message translates to:
  /// **'selected {howMany, plural, one{nest} other{nests}}'**
  String selectedNests(int howMany);

  /// Clear filters button label
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// New vegetation button label
  ///
  /// In en, this message translates to:
  /// **'New vegetation record'**
  String get newVegetation;

  /// New weather button label
  ///
  /// In en, this message translates to:
  /// **'New weather record'**
  String get newWeather;

  /// New revision button label
  ///
  /// In en, this message translates to:
  /// **'New revision'**
  String get newRevision;

  /// New egg button label
  ///
  /// In en, this message translates to:
  /// **'New egg'**
  String get newEgg;

  /// Observers field label
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{observer} other{observers}}'**
  String observers(int howMany);

  /// All types option in type filter
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// All localities option in locality filter
  ///
  /// In en, this message translates to:
  /// **'All localities'**
  String get allLocalities;

  /// Date field label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// All dates option in date filter
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get allDates;

  /// Today option in date filter
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// Yesterday option in date filter
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// Last 7 days option in date filter
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get last7Days;

  /// Last 30 days option in date filter
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get last30Days;

  /// Last 90 days option in date filter
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get last90Days;

  /// Last 180 days option in date filter
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get last180Days;

  /// Last 365 days option in date filter
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get last365Days;

  /// Date interval field label
  ///
  /// In en, this message translates to:
  /// **'Date interval'**
  String get dateInterval;

  /// Type field label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// Invalid JSON file source error message
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON source. Expected: Xolmis Mobile.'**
  String get invalidJsonSource;

  /// Invalid JSON file schema error message
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON schema.'**
  String get invalidJsonSchema;

  /// No results message
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// Clear search button label
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @countryArgentina.
  ///
  /// In en, this message translates to:
  /// **'Argentina'**
  String get countryArgentina;

  /// No description provided for @countryBrazil.
  ///
  /// In en, this message translates to:
  /// **'Brazil'**
  String get countryBrazil;

  /// No description provided for @countryParaguay.
  ///
  /// In en, this message translates to:
  /// **'Paraguay'**
  String get countryParaguay;

  /// No description provided for @countryUruguay.
  ///
  /// In en, this message translates to:
  /// **'Uruguay'**
  String get countryUruguay;

  /// No description provided for @precipitationNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get precipitationNone;

  /// No description provided for @precipitationFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get precipitationFog;

  /// No description provided for @precipitationMist.
  ///
  /// In en, this message translates to:
  /// **'Mist'**
  String get precipitationMist;

  /// No description provided for @precipitationDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get precipitationDrizzle;

  /// No description provided for @precipitationRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get precipitationRain;

  /// No description provided for @precipitationShowers.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get precipitationShowers;

  /// No description provided for @precipitationSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get precipitationSnow;

  /// No description provided for @precipitationHail.
  ///
  /// In en, this message translates to:
  /// **'Hail'**
  String get precipitationHail;

  /// No description provided for @precipitationFrost.
  ///
  /// In en, this message translates to:
  /// **'Frost'**
  String get precipitationFrost;

  /// No description provided for @distributionNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get distributionNone;

  /// No description provided for @distributionRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get distributionRare;

  /// No description provided for @distributionFewSparseIndividuals.
  ///
  /// In en, this message translates to:
  /// **'Few sparse individuals'**
  String get distributionFewSparseIndividuals;

  /// No description provided for @distributionOnePatch.
  ///
  /// In en, this message translates to:
  /// **'One patch'**
  String get distributionOnePatch;

  /// No description provided for @distributionOnePatchFewSparseIndividuals.
  ///
  /// In en, this message translates to:
  /// **'One patch and isolated individuals'**
  String get distributionOnePatchFewSparseIndividuals;

  /// No description provided for @distributionManySparseIndividuals.
  ///
  /// In en, this message translates to:
  /// **'Many sparse individuals'**
  String get distributionManySparseIndividuals;

  /// No description provided for @distributionOnePatchManySparseIndividuals.
  ///
  /// In en, this message translates to:
  /// **'Patch and many isolated individuals'**
  String get distributionOnePatchManySparseIndividuals;

  /// No description provided for @distributionFewPatches.
  ///
  /// In en, this message translates to:
  /// **'Few patches'**
  String get distributionFewPatches;

  /// No description provided for @distributionFewPatchesSparseIndividuals.
  ///
  /// In en, this message translates to:
  /// **'Few patches and isolated individuals'**
  String get distributionFewPatchesSparseIndividuals;

  /// No description provided for @distributionManyPatches.
  ///
  /// In en, this message translates to:
  /// **'Many equidistant patches'**
  String get distributionManyPatches;

  /// No description provided for @distributionManyPatchesSparseIndividuals.
  ///
  /// In en, this message translates to:
  /// **'Many patches and scattered individuals'**
  String get distributionManyPatchesSparseIndividuals;

  /// No description provided for @distributionHighDensityIndividuals.
  ///
  /// In en, this message translates to:
  /// **'Isolated individuals in high density'**
  String get distributionHighDensityIndividuals;

  /// No description provided for @distributionContinuousCoverWithGaps.
  ///
  /// In en, this message translates to:
  /// **'Continuous with gaps'**
  String get distributionContinuousCoverWithGaps;

  /// No description provided for @distributionContinuousDenseCover.
  ///
  /// In en, this message translates to:
  /// **'Continuous and dense'**
  String get distributionContinuousDenseCover;

  /// No description provided for @distributionContinuousDenseCoverWithEdge.
  ///
  /// In en, this message translates to:
  /// **'Continuous with edge between strata'**
  String get distributionContinuousDenseCoverWithEdge;

  /// No description provided for @inventoryTypesDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory types'**
  String get inventoryTypesDialogTitle;

  /// No description provided for @inventoryFreeQualitativeDescription.
  ///
  /// In en, this message translates to:
  /// **'Free-form qualitative observations without a fixed duration.'**
  String get inventoryFreeQualitativeDescription;

  /// No description provided for @inventoryTimedQualitativeDescription.
  ///
  /// In en, this message translates to:
  /// **'A qualitative list recorded during a fixed amount of time. Timer resets when a new species is recorded.'**
  String get inventoryTimedQualitativeDescription;

  /// No description provided for @inventoryIntervalQualitativeDescription.
  ///
  /// In en, this message translates to:
  /// **'A qualitative list split into repeated time intervals. Three intervals without new species recorded is a common stopping rule.'**
  String get inventoryIntervalQualitativeDescription;

  /// No description provided for @inventoryMackinnonListDescription.
  ///
  /// In en, this message translates to:
  /// **'A species accumulation list completed until the target number of species is reached.'**
  String get inventoryMackinnonListDescription;

  /// No description provided for @inventoryTransectCountDescription.
  ///
  /// In en, this message translates to:
  /// **'Count every individual detected while moving along a transect.'**
  String get inventoryTransectCountDescription;

  /// No description provided for @inventoryPointCountDescription.
  ///
  /// In en, this message translates to:
  /// **'Count every individual detected from a fixed point during a set duration.'**
  String get inventoryPointCountDescription;

  /// No description provided for @inventoryBandingDescription.
  ///
  /// In en, this message translates to:
  /// **'Record birds captured, handled, or banded during a banding session.'**
  String get inventoryBandingDescription;

  /// No description provided for @inventoryCasualDescription.
  ///
  /// In en, this message translates to:
  /// **'Record opportunistic observations without a fixed protocol or time limit.'**
  String get inventoryCasualDescription;

  /// No description provided for @inventoryTransectDetectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Record detections along a transect with distance and/or flight height.'**
  String get inventoryTransectDetectionDescription;

  /// No description provided for @inventoryPointDetectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Record detections from a fixed point with distance and/or flight height.'**
  String get inventoryPointDetectionDescription;

  /// No description provided for @inventoryFreeQualitative.
  ///
  /// In en, this message translates to:
  /// **'Free Qualitative List'**
  String get inventoryFreeQualitative;

  /// No description provided for @inventoryTimedQualitative.
  ///
  /// In en, this message translates to:
  /// **'Timed Qualitative List'**
  String get inventoryTimedQualitative;

  /// No description provided for @inventoryIntervalQualitative.
  ///
  /// In en, this message translates to:
  /// **'Interval Qualitative List'**
  String get inventoryIntervalQualitative;

  /// No description provided for @inventoryMackinnonList.
  ///
  /// In en, this message translates to:
  /// **'Mackinnon List'**
  String get inventoryMackinnonList;

  /// No description provided for @inventoryTransectCount.
  ///
  /// In en, this message translates to:
  /// **'Transect Count'**
  String get inventoryTransectCount;

  /// No description provided for @inventoryPointCount.
  ///
  /// In en, this message translates to:
  /// **'Point Count'**
  String get inventoryPointCount;

  /// No description provided for @inventoryBanding.
  ///
  /// In en, this message translates to:
  /// **'Banding'**
  String get inventoryBanding;

  /// No description provided for @inventoryCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual Observation'**
  String get inventoryCasual;

  /// No description provided for @inventoryTransectDetection.
  ///
  /// In en, this message translates to:
  /// **'Detection Transect Count'**
  String get inventoryTransectDetection;

  /// No description provided for @inventoryPointDetection.
  ///
  /// In en, this message translates to:
  /// **'Detection Point Count'**
  String get inventoryPointDetection;

  /// No description provided for @eggShapeSpherical.
  ///
  /// In en, this message translates to:
  /// **'Spherical'**
  String get eggShapeSpherical;

  /// No description provided for @eggShapeElliptical.
  ///
  /// In en, this message translates to:
  /// **'Elliptical'**
  String get eggShapeElliptical;

  /// No description provided for @eggShapeOval.
  ///
  /// In en, this message translates to:
  /// **'Oval'**
  String get eggShapeOval;

  /// No description provided for @eggShapePyriform.
  ///
  /// In en, this message translates to:
  /// **'Pyriform'**
  String get eggShapePyriform;

  /// No description provided for @eggShapeConical.
  ///
  /// In en, this message translates to:
  /// **'Conical'**
  String get eggShapeConical;

  /// No description provided for @eggShapeBiconical.
  ///
  /// In en, this message translates to:
  /// **'Biconical'**
  String get eggShapeBiconical;

  /// No description provided for @eggShapeCylindrical.
  ///
  /// In en, this message translates to:
  /// **'Cylindrical'**
  String get eggShapeCylindrical;

  /// No description provided for @eggShapeLongitudinal.
  ///
  /// In en, this message translates to:
  /// **'Longitudinal'**
  String get eggShapeLongitudinal;

  /// No description provided for @nestStageUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get nestStageUnknown;

  /// No description provided for @nestStageBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get nestStageBuilding;

  /// No description provided for @nestStageLaying.
  ///
  /// In en, this message translates to:
  /// **'Laying'**
  String get nestStageLaying;

  /// No description provided for @nestStageIncubating.
  ///
  /// In en, this message translates to:
  /// **'Incubating'**
  String get nestStageIncubating;

  /// No description provided for @nestStageHatching.
  ///
  /// In en, this message translates to:
  /// **'Hatching'**
  String get nestStageHatching;

  /// No description provided for @nestStageNestling.
  ///
  /// In en, this message translates to:
  /// **'Nestling'**
  String get nestStageNestling;

  /// No description provided for @nestStageInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get nestStageInactive;

  /// No description provided for @nestStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get nestStatusUnknown;

  /// No description provided for @nestStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get nestStatusActive;

  /// No description provided for @nestStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get nestStatusInactive;

  /// No description provided for @nestFateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get nestFateUnknown;

  /// No description provided for @nestFateLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get nestFateLost;

  /// No description provided for @nestFateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get nestFateSuccess;

  /// No description provided for @specimenWholeCarcass.
  ///
  /// In en, this message translates to:
  /// **'Whole carcass'**
  String get specimenWholeCarcass;

  /// No description provided for @specimenPartialCarcass.
  ///
  /// In en, this message translates to:
  /// **'Partial carcass'**
  String get specimenPartialCarcass;

  /// No description provided for @specimenNest.
  ///
  /// In en, this message translates to:
  /// **'Nest'**
  String get specimenNest;

  /// No description provided for @specimenBones.
  ///
  /// In en, this message translates to:
  /// **'Bones'**
  String get specimenBones;

  /// No description provided for @specimenEgg.
  ///
  /// In en, this message translates to:
  /// **'Egg'**
  String get specimenEgg;

  /// No description provided for @specimenParasites.
  ///
  /// In en, this message translates to:
  /// **'Parasites'**
  String get specimenParasites;

  /// No description provided for @specimenFeathers.
  ///
  /// In en, this message translates to:
  /// **'Feathers'**
  String get specimenFeathers;

  /// No description provided for @specimenBlood.
  ///
  /// In en, this message translates to:
  /// **'Blood'**
  String get specimenBlood;

  /// No description provided for @specimenClaw.
  ///
  /// In en, this message translates to:
  /// **'Claw'**
  String get specimenClaw;

  /// No description provided for @specimenSwab.
  ///
  /// In en, this message translates to:
  /// **'Swab'**
  String get specimenSwab;

  /// No description provided for @specimenTissues.
  ///
  /// In en, this message translates to:
  /// **'Tissues'**
  String get specimenTissues;

  /// No description provided for @specimenFeces.
  ///
  /// In en, this message translates to:
  /// **'Feces'**
  String get specimenFeces;

  /// No description provided for @specimenRegurgite.
  ///
  /// In en, this message translates to:
  /// **'Regurgite'**
  String get specimenRegurgite;

  /// Number of selected specimens
  ///
  /// In en, this message translates to:
  /// **'{howMany, plural, one{selected specimen} other{selected specimens}}'**
  String selectedSpecimens(int howMany);

  /// Chart title: specimens grouped by type
  ///
  /// In en, this message translates to:
  /// **'Specimens by type'**
  String get specimensByType;

  /// Chart title: specimens grouped by species
  ///
  /// In en, this message translates to:
  /// **'Specimens by species'**
  String get specimensBySpecies;

  /// Chart title: specimens grouped by locality
  ///
  /// In en, this message translates to:
  /// **'Specimens by locality'**
  String get specimensByLocality;

  /// Chart title: specimen collections by hour of day
  ///
  /// In en, this message translates to:
  /// **'Collections by hour of day'**
  String get collectionsByHourOfDay;

  /// Chart title: species richness per month
  ///
  /// In en, this message translates to:
  /// **'Species richness per month'**
  String get speciesRichnessPerMonth;

  /// Chart title: species richness per year
  ///
  /// In en, this message translates to:
  /// **'Species richness per year'**
  String get speciesRichnessPerYear;

  /// Message when importing journals
  ///
  /// In en, this message translates to:
  /// **'Importing journals'**
  String get importingJournals;

  /// Error message when importing journals
  ///
  /// In en, this message translates to:
  /// **'Error importing journals'**
  String get errorImportingJournals;

  /// Message when journals are imported successfully
  ///
  /// In en, this message translates to:
  /// **'Journals imported successfully: {howMany}'**
  String journalsImportedSuccessfully(int howMany);

  /// Error message when parsing journals array item fails
  ///
  /// In en, this message translates to:
  /// **'Error parsing \'journals\' array item: {errorMessage} \nItem: {item}'**
  String errorParsingJournalsArrayItem(String item, String errorMessage);

  /// Error message when unexpected journals array item is encountered
  ///
  /// In en, this message translates to:
  /// **'Unexpected item in \'journals\' JSON array: {item}'**
  String errorUnexpectedJournalsArrayItem(String item);

  /// Message when no valid journal entries are found in imported file
  ///
  /// In en, this message translates to:
  /// **'No valid journal entries found in the imported file.'**
  String get noValidJournalEntriesFoundInFile;

  /// Label for tag selection field in journal entries
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// Predefined journal tag for behavior observations
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get predefinedTagBehavior;

  /// Predefined journal tag for feeding observations
  ///
  /// In en, this message translates to:
  /// **'Feeding'**
  String get predefinedTagFeeding;

  /// Predefined journal tag for vocalization observations
  ///
  /// In en, this message translates to:
  /// **'Vocalization'**
  String get predefinedTagVocalization;

  /// Predefined journal tag for identification notes
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get predefinedTagIdentification;

  /// Predefined journal tag for uncertain observations
  ///
  /// In en, this message translates to:
  /// **'Doubt'**
  String get predefinedTagDoubt;

  /// Predefined journal tag for habitat notes
  ///
  /// In en, this message translates to:
  /// **'Habitat'**
  String get predefinedTagHabitat;

  /// Predefined journal tag for weather notes
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get predefinedTagWeather;

  /// Predefined journal tag for checklist or list-related notes
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get predefinedTagList;

  /// Predefined journal tag for breeding observations
  ///
  /// In en, this message translates to:
  /// **'Breeding'**
  String get predefinedTagBreeding;

  /// Predefined journal tag for seasonal arrival records
  ///
  /// In en, this message translates to:
  /// **'Season arrival'**
  String get predefinedTagSeasonArrival;

  /// Predefined journal tag for fieldwork notes
  ///
  /// In en, this message translates to:
  /// **'Fieldwork'**
  String get predefinedTagFieldwork;

  /// Button label for adding a tag to a journal entry
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// Settings screen title for managing journal tags
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get manageTags;

  /// Input label for creating a custom tag
  ///
  /// In en, this message translates to:
  /// **'New tag name'**
  String get newTagName;

  /// Badge for user-created tags
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customTag;

  /// Badge for built-in predefined tags
  ///
  /// In en, this message translates to:
  /// **'Predefined'**
  String get predefinedTag;

  /// Action to change a tag color
  ///
  /// In en, this message translates to:
  /// **'Change tag color'**
  String get changeTagColor;

  /// Empty state for tag management list
  ///
  /// In en, this message translates to:
  /// **'No tags found'**
  String get noTagsFound;

  /// Title of dialog to confirm adding an individual to an existing species count
  ///
  /// In en, this message translates to:
  /// **'Confirm add'**
  String get confirmAdd;

  /// Message asking user confirmation to add one individual to existing species
  ///
  /// In en, this message translates to:
  /// **'Do you want to add one individual to the count of {speciesName}?'**
  String confirmAddIndividual(String speciesName);

  /// Add button label
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Online help button label
  ///
  /// In en, this message translates to:
  /// **'Online help'**
  String get onlineHelp;

  /// Start longitude/latitude label
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// End longitude/latitude label
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// Starting dialog message
  ///
  /// In en, this message translates to:
  /// **'Starting, please wait...'**
  String get startingPleaseWait;

  /// View table button label
  ///
  /// In en, this message translates to:
  /// **'View species table'**
  String get viewSpeciesTable;

  /// Transport mode field label
  ///
  /// In en, this message translates to:
  /// **'Transport mode'**
  String get transportMode;

  /// Not applicable transport mode label
  ///
  /// In en, this message translates to:
  /// **'Not applicable'**
  String get transportNotApplicable;

  /// Walking transport mode label
  ///
  /// In en, this message translates to:
  /// **'On foot'**
  String get transportWalking;

  /// Vehicle transport mode label
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get transportVehicle;

  /// Boat transport mode label
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get transportBoat;

  /// Aircraft transport mode label
  ///
  /// In en, this message translates to:
  /// **'Aircraft'**
  String get transportAircraft;

  /// Bicycle transport mode label
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get transportBicycle;

  /// Horse transport mode label
  ///
  /// In en, this message translates to:
  /// **'Horse'**
  String get transportHorse;

  /// Remote transport mode label
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get transportRemote;

  /// Other transport mode label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get transportOther;

  /// Selected species field label
  ///
  /// In en, this message translates to:
  /// **'Selected species'**
  String get selectedSpecies;

  /// Total legend label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// Sample legend label
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sample;

  /// Presence within sample legend label
  ///
  /// In en, this message translates to:
  /// **' - Presence within sample, '**
  String get presenceWithinSample;

  /// Presence outside sample legend label
  ///
  /// In en, this message translates to:
  /// **' - Outside sample.'**
  String get presenceOutsideSample;

  /// First occurrence is highlighted legend label
  ///
  /// In en, this message translates to:
  /// **'First occurrence of species in the table is highlighted.'**
  String get firstOccurrenceIsHighlighted;

  /// Parenthesis is outside sample legend label
  ///
  /// In en, this message translates to:
  /// **'Values in parenthesis are individuals outside sample.'**
  String get parenthesisIsOutsideSample;

  /// View complete list button label
  ///
  /// In en, this message translates to:
  /// **'View complete list'**
  String get viewCompleteList;

  /// No species selected message
  ///
  /// In en, this message translates to:
  /// **'No species selected'**
  String get noSpeciesSelected;

  /// Label used when an optional field is not selected
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// Species habitat section label
  ///
  /// In en, this message translates to:
  /// **'Habitat'**
  String get speciesHabitat;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get speciesHabitatForest;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Woodland'**
  String get speciesHabitatWoodland;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Grassland'**
  String get speciesHabitatGrassland;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Savanna'**
  String get speciesHabitatSavanna;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Shrubland'**
  String get speciesHabitatShrubland;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Wetland'**
  String get speciesHabitatWetland;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Freshwater'**
  String get speciesHabitatFreshwater;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Marine'**
  String get speciesHabitatMarine;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Coastal'**
  String get speciesHabitatCoastal;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Urban'**
  String get speciesHabitatUrban;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Agricultural'**
  String get speciesHabitatAgricultural;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Rocky terrain'**
  String get speciesHabitatRocky;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Mangrove'**
  String get speciesHabitatMangrove;

  /// Species habitat label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get speciesHabitatOther;

  /// Species detection mode section label
  ///
  /// In en, this message translates to:
  /// **'Detection mode'**
  String get speciesDetectionMode;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Visual'**
  String get speciesDetectionVisual;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get speciesDetectionSong;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get speciesDetectionCall;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Wing flapping'**
  String get speciesDetectionWingFlapping;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Drumming'**
  String get speciesDetectionDrumming;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Flying'**
  String get speciesDetectionFlying;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get speciesDetectionCapture;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get speciesDetectionRemote;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Tracks / signs'**
  String get speciesDetectionTrackOrSign;

  /// Species detection mode label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get speciesDetectionOther;

  /// Species reproductive status section label
  ///
  /// In en, this message translates to:
  /// **'Reproductive status'**
  String get speciesReproductiveStatus;

  /// Species reproductive status label
  ///
  /// In en, this message translates to:
  /// **'Possible breeding'**
  String get speciesReproductivePossibleBreeding;

  /// Species reproductive status label
  ///
  /// In en, this message translates to:
  /// **'Probable breeding'**
  String get speciesReproductiveProbableBreeding;

  /// Species reproductive status label
  ///
  /// In en, this message translates to:
  /// **'Confirmed breeding'**
  String get speciesReproductiveConfirmedBreeding;

  /// Reproductive status section title for observed level
  ///
  /// In en, this message translates to:
  /// **'Observed'**
  String get speciesReproductiveGroupObserved;

  /// Reproductive status section title for possible breeding level
  ///
  /// In en, this message translates to:
  /// **'Possible'**
  String get speciesReproductiveGroupPossible;

  /// Reproductive status section title for probable breeding level
  ///
  /// In en, this message translates to:
  /// **'Probable'**
  String get speciesReproductiveGroupProbable;

  /// Reproductive status section title for confirmed breeding level
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get speciesReproductiveGroupConfirmed;

  /// eBird reproductive code H
  ///
  /// In en, this message translates to:
  /// **'In Appropriate Habitat (Possible)'**
  String get speciesReproductiveCodeH;

  /// eBird reproductive code S
  ///
  /// In en, this message translates to:
  /// **'Singing Bird (Possible)'**
  String get speciesReproductiveCodeS;

  /// eBird reproductive code S7
  ///
  /// In en, this message translates to:
  /// **'Singing Bird Present 7+ Days (Probable)'**
  String get speciesReproductiveCodeS7;

  /// eBird reproductive code M
  ///
  /// In en, this message translates to:
  /// **'Multiple (7+) Singing Birds (Probable)'**
  String get speciesReproductiveCodeM;

  /// eBird reproductive code P
  ///
  /// In en, this message translates to:
  /// **'Pair in Suitable Habitat (Probable)'**
  String get speciesReproductiveCodeP;

  /// eBird reproductive code T
  ///
  /// In en, this message translates to:
  /// **'Territorial Defense (Probable)'**
  String get speciesReproductiveCodeT;

  /// eBird reproductive code C
  ///
  /// In en, this message translates to:
  /// **'Courtship, Display or Copulation (Probable)'**
  String get speciesReproductiveCodeC;

  /// eBird reproductive code N
  ///
  /// In en, this message translates to:
  /// **'Visiting Probable Nest Site (Probable)'**
  String get speciesReproductiveCodeN;

  /// eBird reproductive code A
  ///
  /// In en, this message translates to:
  /// **'Agitated Behavior (Probable)'**
  String get speciesReproductiveCodeA;

  /// eBird reproductive code B
  ///
  /// In en, this message translates to:
  /// **'Wren/Woodpecker Nest Building (Probable)'**
  String get speciesReproductiveCodeB;

  /// eBird reproductive code PE
  ///
  /// In en, this message translates to:
  /// **'Physiological Evidence (Probable)'**
  String get speciesReproductiveCodePE;

  /// eBird reproductive code CN
  ///
  /// In en, this message translates to:
  /// **'Carrying Nesting Material (Confirmed/Probable)'**
  String get speciesReproductiveCodeCN;

  /// eBird reproductive code NB
  ///
  /// In en, this message translates to:
  /// **'Nest Building (Confirmed/Probable)'**
  String get speciesReproductiveCodeNB;

  /// eBird reproductive code DD
  ///
  /// In en, this message translates to:
  /// **'Distraction Display (Confirmed)'**
  String get speciesReproductiveCodeDD;

  /// eBird reproductive code UN
  ///
  /// In en, this message translates to:
  /// **'Used Nest (Confirmed)'**
  String get speciesReproductiveCodeUN;

  /// eBird reproductive code ON
  ///
  /// In en, this message translates to:
  /// **'Occupied Nest (Confirmed)'**
  String get speciesReproductiveCodeON;

  /// eBird reproductive code FL
  ///
  /// In en, this message translates to:
  /// **'Recently Fledged Young (Confirmed)'**
  String get speciesReproductiveCodeFL;

  /// eBird reproductive code CF
  ///
  /// In en, this message translates to:
  /// **'Carrying Food (Confirmed)'**
  String get speciesReproductiveCodeCF;

  /// eBird reproductive code FY
  ///
  /// In en, this message translates to:
  /// **'Feeding Young (Confirmed)'**
  String get speciesReproductiveCodeFY;

  /// eBird reproductive code FS
  ///
  /// In en, this message translates to:
  /// **'Carrying Fecal Sac (Confirmed)'**
  String get speciesReproductiveCodeFS;

  /// eBird reproductive code NE
  ///
  /// In en, this message translates to:
  /// **'Nest with Eggs (Confirmed)'**
  String get speciesReproductiveCodeNE;

  /// eBird reproductive code NY
  ///
  /// In en, this message translates to:
  /// **'Nest with Young (Confirmed)'**
  String get speciesReproductiveCodeNY;

  /// eBird reproductive code F
  ///
  /// In en, this message translates to:
  /// **'Flyover (Observed)'**
  String get speciesReproductiveCodeF;

  /// Species sex section label
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get speciesSex;

  /// Species sex label
  ///
  /// In en, this message translates to:
  /// **'Indeterminate'**
  String get speciesSexIndeterminate;

  /// Species sex label
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get speciesSexMale;

  /// Species sex label
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get speciesSexFemale;

  /// Species sex label
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get speciesSexBoth;

  /// Species activity section label
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get speciesActivity;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Flying'**
  String get speciesActivityFlying;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Foraging'**
  String get speciesActivityForaging;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Perching'**
  String get speciesActivityPerching;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Singing'**
  String get speciesActivitySinging;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Calling'**
  String get speciesActivityCalling;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Nesting'**
  String get speciesActivityNesting;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Feeding young'**
  String get speciesActivityFeedingYoung;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Resting'**
  String get speciesActivityResting;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Bathing'**
  String get speciesActivityBathing;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get speciesActivityMoving;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Displaying'**
  String get speciesActivityDisplaying;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Aggressive behavior'**
  String get speciesActivityAggressive;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Roosting'**
  String get speciesActivityRoosting;

  /// Species activity label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get speciesActivityOther;

  /// Conservation status table column header
  ///
  /// In en, this message translates to:
  /// **'Conservation status'**
  String get conservationStatus;

  /// Biodiversity indices card title
  ///
  /// In en, this message translates to:
  /// **'Biodiversity Indices'**
  String get biodiversityIndices;

  /// Shannon-Wiener diversity index label
  ///
  /// In en, this message translates to:
  /// **'Shannon-Wiener (H\')'**
  String get shannonWienerIndex;

  /// Simpson diversity index label
  ///
  /// In en, this message translates to:
  /// **'Simpson Diversity (1-D)'**
  String get simpsonDiversityIndex;

  /// Pielou's evenness index label
  ///
  /// In en, this message translates to:
  /// **'Pielou Evenness (J\')'**
  String get pielouEvennessIndex;

  /// Hill number of order 0 (species richness)
  ///
  /// In en, this message translates to:
  /// **'Hill N0 (q=0)'**
  String get hillNumberQ0;

  /// Hill number of order 1 (exp Shannon)
  ///
  /// In en, this message translates to:
  /// **'Hill N1 (q=1)'**
  String get hillNumberQ1;

  /// Hill number of order 2 (inverse Simpson)
  ///
  /// In en, this message translates to:
  /// **'Hill N2 (q=2)'**
  String get hillNumberQ2;

  /// Chao1 expected richness estimator label
  ///
  /// In en, this message translates to:
  /// **'Chao1 Expected Richness'**
  String get chao1Estimator;

  /// Rarefaction curve chart title
  ///
  /// In en, this message translates to:
  /// **'Rarefaction (Mao Tau)'**
  String get rarefactionCurve;

  /// Observed richness label (Hill N0)
  ///
  /// In en, this message translates to:
  /// **'Observed Richness (Hill N0)'**
  String get observedRichnessHillN0;

  /// Sampled richness label
  ///
  /// In en, this message translates to:
  /// **'Sampled Richness'**
  String get sampledRichness;

  /// Expected richness label
  ///
  /// In en, this message translates to:
  /// **'Expected Richness (Chao1)'**
  String get expectedRichness;

  /// Diversity indices table title
  ///
  /// In en, this message translates to:
  /// **'Diversity Indices per Inventory'**
  String get diversityTable;

  /// Threatened species label
  ///
  /// In en, this message translates to:
  /// **'Threatened Species'**
  String get threatenedSpecies;

  /// Source of conservation status label
  ///
  /// In en, this message translates to:
  /// **'Source: IUCN Red List'**
  String get conservationStatusSource;

  /// Label for the shared species indicator
  ///
  /// In en, this message translates to:
  /// **'Shared species'**
  String get sharedSpecies;

  /// Label for species shared by all selected inventories
  ///
  /// In en, this message translates to:
  /// **'Shared across all selected inventories'**
  String get sharedSpeciesAcrossAllSelected;

  /// Label for species shared by each inventory pair
  ///
  /// In en, this message translates to:
  /// **'Shared species by inventory pair'**
  String get sharedSpeciesByPair;

  /// Label for the exclusive species indicator
  ///
  /// In en, this message translates to:
  /// **'Exclusive species'**
  String get exclusiveSpecies;

  /// Label for exclusive species grouped by inventory
  ///
  /// In en, this message translates to:
  /// **'Exclusive species by inventory'**
  String get exclusiveSpeciesByInventory;

  /// Status field label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Apply button label
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Tooltip or menu item to export inventory statistics to Excel file
  ///
  /// In en, this message translates to:
  /// **'Export statistics to Excel'**
  String get exportStatisticsToExcel;

  /// Default subject when sharing exported statistics
  ///
  /// In en, this message translates to:
  /// **'Inventory statistics'**
  String get statsExportSubject;

  /// Title of confirmation dialog when opening a JSON file from outside the app
  ///
  /// In en, this message translates to:
  /// **'Import JSON file'**
  String get importIncomingJsonDialogTitle;

  /// Confirmation message shown before importing a JSON file opened via system intent
  ///
  /// In en, this message translates to:
  /// **'Do you want to import {recordCount, plural, one{1 record} other{{recordCount} records}} of {dataType} from \"{fileName}\"?'**
  String importIncomingJsonDialogMessage(int recordCount, String dataType, String fileName);

  /// Error message shown when an incoming JSON file cannot be parsed or validated
  ///
  /// In en, this message translates to:
  /// **'Could not open JSON file: {errorMessage}'**
  String errorOpeningIncomingJsonFile(String errorMessage);

  /// Error message shown when an incoming JSON file declares an unknown schema
  ///
  /// In en, this message translates to:
  /// **'Unsupported JSON schema: {schema}.'**
  String unsupportedJsonSchema(String schema);

  /// Message asking user confirmation to increment the individual count of an existing species in another active quantitative inventory
  ///
  /// In en, this message translates to:
  /// **'{speciesName} is already recorded in inventory {inventoryId}. Do you want to add {count, plural, one{1 individual} other{{count} individuals}} to its count?'**
  String confirmAddIndividualToOtherInventory(String speciesName, String inventoryId, int count);
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'pt':
      return SPt();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
