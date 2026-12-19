import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:xolmis/core/core_consts.dart';
import 'package:xolmis/data/daos/inventory_dao.dart';
import 'package:xolmis/data/daos/poi_dao.dart';
import 'package:xolmis/data/daos/species_dao.dart';
import 'package:xolmis/data/daos/vegetation_dao.dart';
import 'package:xolmis/data/daos/weather_dao.dart';
import 'package:xolmis/data/database/database_helper.dart';
import 'package:xolmis/data/models/inventory.dart';
import 'package:xolmis/generated/l10n.dart';
import 'package:xolmis/providers/inventory_provider.dart';
import 'package:xolmis/providers/poi_provider.dart';
import 'package:xolmis/providers/species_provider.dart';
import 'package:xolmis/providers/vegetation_provider.dart';
import 'package:xolmis/providers/weather_provider.dart';
import 'package:xolmis/screens/inventory/species_tab.dart';
import 'package:xolmis/utils/utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDbDir;
  late DatabaseHelper databaseHelper;
  late PoiDao poiDao;
  late SpeciesDao speciesDao;
  late VegetationDao vegetationDao;
  late WeatherDao weatherDao;
  late InventoryDao inventoryDao;
  late PoiProvider poiProvider;
  late SpeciesProvider speciesProvider;
  late VegetationProvider vegetationProvider;
  late WeatherProvider weatherProvider;
  late InventoryProvider inventoryProvider;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDbDir = await Directory.systemTemp.createTemp('xolmis_species_dup_test_');
    await databaseFactory.setDatabasesPath(tempDbDir.path);
  });

  tearDownAll(() async {
    final db = await databaseHelper.database;
    await db?.close();
    if (tempDbDir.existsSync()) {
      tempDbDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    allSpeciesNames = ['Turdus rufiventris', 'Xolmis irupero', 'Pitangus sulphuratus'];

    databaseHelper = DatabaseHelper();
    await databaseHelper.initDatabase();

    final db = await databaseHelper.database;
    await db?.delete('pois');
    await db?.delete('species');
    await db?.delete('vegetation');
    await db?.delete('weather');
    await db?.delete('inventory_pauses');
    await db?.delete('inventories');

    poiDao = PoiDao(databaseHelper);
    speciesDao = SpeciesDao(databaseHelper, poiDao);
    vegetationDao = VegetationDao(databaseHelper);
    weatherDao = WeatherDao(databaseHelper);
    inventoryDao = InventoryDao(
      databaseHelper,
      speciesDao,
      vegetationDao,
      weatherDao,
    );

    poiProvider = PoiProvider(poiDao);
    speciesProvider = SpeciesProvider(speciesDao, poiProvider: poiProvider);
    vegetationProvider = VegetationProvider(vegetationDao);
    weatherProvider = WeatherProvider(weatherDao);
    inventoryProvider = InventoryProvider(
      inventoryDao,
      speciesProvider,
      vegetationProvider,
      weatherProvider,
    );
  });

  Widget buildSpeciesTabApp(Inventory inventory) {
    return MultiProvider(
      providers: [
        Provider<InventoryDao>.value(value: inventoryDao),
        Provider<SpeciesDao>.value(value: speciesDao),
        Provider<PoiDao>.value(value: poiDao),
        Provider<VegetationDao>.value(value: vegetationDao),
        Provider<WeatherDao>.value(value: weatherDao),
        ChangeNotifierProvider<InventoryProvider>.value(value: inventoryProvider),
        ChangeNotifierProvider<SpeciesProvider>.value(value: speciesProvider),
        ChangeNotifierProvider<PoiProvider>.value(value: poiProvider),
        ChangeNotifierProvider<VegetationProvider>.value(value: vegetationProvider),
        ChangeNotifierProvider<WeatherProvider>.value(value: weatherProvider),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          S.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: SpeciesTab(
            inventory: inventory,
            speciesDao: speciesDao,
            inventoryDao: inventoryDao,
          ),
        ),
      ),
    );
  }

  Future<void> waitForAsyncDbWork(WidgetTester tester) async {
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'propagating species from active transect count to active interval qualitative '
    'after cold restart does not duplicate species or corrupt interval count',
    (WidgetTester tester) async {
      final intervalInventory = Inventory(
        id: 'INV-INTERVAL-1',
        type: InventoryType.invIntervalQualitative,
        duration: 10,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 0),
        currentInterval: 1,
        currentIntervalSpeciesCount: 1,
        localityName: 'Trail A',
        observer: 'CB',
      );
      final transectInventory = Inventory(
        id: 'INV-TRANSECT-1',
        type: InventoryType.invTransectCount,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 5),
        localityName: 'Trail A',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(intervalInventory);
        await inventoryDao.insertInventory(transectInventory);
        await speciesDao.insertSpecies(
          intervalInventory.id,
          Species(
            inventoryId: intervalInventory.id,
            name: 'Turdus rufiventris',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 7, 2),
            count: 0,
          ),
        );
      });

      // Simulate cold start: providers start empty and fetchInventoriesSummary runs.
      await tester.pumpWidget(buildSpeciesTabApp(transectInventory));
      await tester.pump();
      final context = tester.element(find.byType(SpeciesTab));
      await tester.runAsync(() async {
        await inventoryProvider.fetchInventoriesSummary(context);
      });
      await tester.pumpAndSettle();

      // Active inventories should already be hydrated in SpeciesProvider.
      expect(speciesProvider.hasLoadedSpeciesForInventory(intervalInventory.id), isTrue);
      expect(
        speciesProvider.speciesExistsInInventory(intervalInventory.id, 'Turdus rufiventris'),
        isTrue,
      );

      // Even if the target inventory cache is cleared (cold cache edge case),
      // propagation must still verify against storage and avoid duplicates.
      speciesProvider.removeInventoryCache(intervalInventory.id);
      expect(speciesProvider.hasLoadedSpeciesForInventory(intervalInventory.id), isFalse);

      // Add 'Turdus rufiventris' in the transect count inventory via custom species dialog.
      await tester.tap(find.byIcon(Icons.add_box_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Turdus rufiventris');
      await tester.tap(find.text('Save'));
      await waitForAsyncDbWork(tester);

      late List<Species> intervalSpeciesInDb;
      late List<Species> transectSpeciesInDb;
      late Inventory updatedInterval;
      await tester.runAsync(() async {
        intervalSpeciesInDb = await speciesDao.getSpeciesByInventory(intervalInventory.id, false);
        transectSpeciesInDb = await speciesDao.getSpeciesByInventory(transectInventory.id, false);
        updatedInterval = await inventoryDao.getInventoryById(intervalInventory.id);
      });

      expect(intervalSpeciesInDb.length, 1);
      expect(intervalSpeciesInDb.first.name, 'Turdus rufiventris');
      expect(transectSpeciesInDb.length, 1);
      expect(transectSpeciesInDb.first.name, 'Turdus rufiventris');

      // Interval species count must NOT have been incremented for an already-recorded species.
      expect(updatedInterval.currentIntervalSpeciesCount, 1);
    },
  );

  testWidgets(
    'renaming an active inventory migrates SpeciesProvider cache and prevents duplicates on propagation',
    (WidgetTester tester) async {
      final intervalInventory = Inventory(
        id: 'INV-OLD-ID',
        type: InventoryType.invIntervalQualitative,
        duration: 10,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 0),
        localityName: 'Trail A',
        observer: 'CB',
      );
      final transectInventory = Inventory(
        id: 'INV-TRANSECT-2',
        type: InventoryType.invTransectCount,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 5),
        localityName: 'Trail A',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(intervalInventory);
        await inventoryDao.insertInventory(transectInventory);
        await speciesDao.insertSpecies(
          intervalInventory.id,
          Species(
            inventoryId: intervalInventory.id,
            name: 'Xolmis irupero',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 7, 2),
            count: 0,
          ),
        );
      });

      await tester.pumpWidget(buildSpeciesTabApp(transectInventory));
      await tester.pump();
      final context = tester.element(find.byType(SpeciesTab));
      await tester.runAsync(() async {
        await inventoryProvider.fetchInventoriesSummary(context);
        // Rename the interval inventory while active.
        await inventoryProvider.changeInventoryId(context, 'INV-OLD-ID', 'INV-NEW-ID');
      });
      await tester.pumpAndSettle();

      expect(speciesProvider.hasLoadedSpeciesForInventory('INV-OLD-ID'), isFalse);
      expect(speciesProvider.hasLoadedSpeciesForInventory('INV-NEW-ID'), isTrue);
      expect(
        speciesProvider.speciesExistsInInventory('INV-NEW-ID', 'Xolmis irupero'),
        isTrue,
      );

      // Add 'Xolmis irupero' in transect inventory; should NOT duplicate in INV-NEW-ID.
      await tester.tap(find.byIcon(Icons.add_box_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Xolmis irupero');
      await tester.tap(find.text('Save'));
      await waitForAsyncDbWork(tester);

      late List<Species> renamedSpeciesInDb;
      late List<Species> transectSpeciesInDb;
      await tester.runAsync(() async {
        renamedSpeciesInDb = await speciesDao.getSpeciesByInventory('INV-NEW-ID', false);
        transectSpeciesInDb = await speciesDao.getSpeciesByInventory(transectInventory.id, false);
      });
      expect(renamedSpeciesInDb.length, 1);
      expect(renamedSpeciesInDb.first.name, 'Xolmis irupero');
      expect(transectSpeciesInDb.length, 1);
      expect(transectSpeciesInDb.first.name, 'Xolmis irupero');
    },
  );

  testWidgets(
    'SpeciesProvider.addSpecies prevents concurrent duplicates when allowDuplicates is false '
    'and still allows duplicates when allowDuplicates is true',
    (WidgetTester tester) async {
      final qualitativeInventory = Inventory(
        id: 'INV-QUAL-CONCURRENT',
        type: InventoryType.invIntervalQualitative,
        duration: 10,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 8, 0),
        localityName: 'Trail B',
        observer: 'CB',
      );
      final detectionInventory = Inventory(
        id: 'INV-DETECT-1',
        type: InventoryType.invTransectDetection,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 8, 0),
        localityName: 'Trail B',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(qualitativeInventory);
        await inventoryDao.insertInventory(detectionInventory);
      });

      await tester.pumpWidget(buildSpeciesTabApp(qualitativeInventory));
      await tester.pump();
      final context = tester.element(find.byType(SpeciesTab));

      late List<Species> qualRows;
      late List<Species> detectRows;
      await tester.runAsync(() async {
        await inventoryProvider.fetchInventoriesSummary(context);

        // Fire two concurrent inserts for the same species on a non-detection inventory.
        await Future.wait([
          speciesProvider.addSpecies(
            context,
            qualitativeInventory.id,
            Species(
              inventoryId: qualitativeInventory.id,
              name: 'Pitangus sulphuratus',
              isOutOfInventory: false,
              sampleTime: DateTime(2026, 4, 10, 8, 1),
              count: 0,
            ),
            allowDuplicates: false,
          ),
          speciesProvider.addSpecies(
            context,
            qualitativeInventory.id,
            Species(
              inventoryId: qualitativeInventory.id,
              name: '  pitangus sulphuratus  ',
              isOutOfInventory: false,
              sampleTime: DateTime(2026, 4, 10, 8, 1),
              count: 0,
            ),
            allowDuplicates: false,
          ),
        ]);

        qualRows = await speciesDao.getSpeciesByInventory(qualitativeInventory.id, false);

        // Detection inventories must still permit duplicate species names.
        await speciesProvider.addSpecies(
          context,
          detectionInventory.id,
          Species(
            inventoryId: detectionInventory.id,
            name: 'Pitangus sulphuratus',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 8, 2),
            count: 1,
          ),
          allowDuplicates: true,
        );
        await speciesProvider.addSpecies(
          context,
          detectionInventory.id,
          Species(
            inventoryId: detectionInventory.id,
            name: 'Pitangus sulphuratus',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 8, 3),
            count: 1,
          ),
          allowDuplicates: true,
        );

        detectRows = await speciesDao.getSpeciesByInventory(detectionInventory.id, false);
      });

      expect(qualRows.length, 1);
      expect(detectRows.length, 2);
    },
  );

  testWidgets(
    'adding custom species with trailing whitespace or different casing does not duplicate',
    (WidgetTester tester) async {
      final qualitativeInventory = Inventory(
        id: 'INV-QUAL-TRIM',
        type: InventoryType.invIntervalQualitative,
        duration: 10,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 9, 0),
        localityName: 'Trail C',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(qualitativeInventory);
        await speciesDao.insertSpecies(
          qualitativeInventory.id,
          Species(
            inventoryId: qualitativeInventory.id,
            name: 'Turdus rufiventris',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 9, 1),
            count: 0,
          ),
        );
      });

      await tester.pumpWidget(buildSpeciesTabApp(qualitativeInventory));
      await tester.pump();
      final context = tester.element(find.byType(SpeciesTab));
      await tester.runAsync(() async {
        await inventoryProvider.fetchInventoriesSummary(context);
      });
      await tester.pumpAndSettle();

      // Try to add a whitespace + case variant via the custom species dialog.
      await tester.tap(find.byIcon(Icons.add_box_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '  turdus rufiventris  ');
      await tester.tap(find.text('Save'));
      await waitForAsyncDbWork(tester);

      late List<Species> rows;
      await tester.runAsync(() async {
        rows = await speciesDao.getSpeciesByInventory(qualitativeInventory.id, false);
      });

      expect(rows.length, 1);
      expect(rows.first.name, 'Turdus rufiventris');
    },
  );
}
