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
    tempDbDir = await Directory.systemTemp.createTemp('xolmis_species_prop_quant_test_');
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

  Future<void> addSpeciesViaCustomDialog(WidgetTester tester, String input) async {
    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, input);
    await tester.tap(find.text('Save'));
    await waitForAsyncDbWork(tester);
  }

  testWidgets(
    'adding a new species to qualitative inventory automatically adds it to active quantitative inventory without prompting',
    (WidgetTester tester) async {
      final pointInventory = Inventory(
        id: 'INV-POINT-1',
        type: InventoryType.invPointCount,
        duration: 8,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 0),
        localityName: 'Trail A',
        observer: 'CB',
      );
      final qualitativeInventory = Inventory(
        id: 'INV-QUAL-1',
        type: InventoryType.invFreeQualitative,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 5),
        localityName: 'Trail A',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(pointInventory);
        await inventoryDao.insertInventory(qualitativeInventory);
      });

      await tester.pumpWidget(buildSpeciesTabApp(qualitativeInventory));
      await tester.pump();
      final context = tester.element(find.byType(SpeciesTab));
      await tester.runAsync(() async {
        await inventoryProvider.fetchInventoriesSummary(context);
      });
      await tester.pumpAndSettle();

      await addSpeciesViaCustomDialog(tester, 'Turdus rufiventris');

      // No confirmation dialog should be shown when species is not yet in the quantitative inventory.
      expect(find.byType(AlertDialog), findsNothing);

      late List<Species> qualSpecies;
      late List<Species> pointSpecies;
      await tester.runAsync(() async {
        qualSpecies = await speciesDao.getSpeciesByInventory(qualitativeInventory.id, false);
        pointSpecies = await speciesDao.getSpeciesByInventory(pointInventory.id, false);
      });

      expect(qualSpecies.length, 1);
      expect(qualSpecies.first.name, 'Turdus rufiventris');
      expect(qualSpecies.first.count, 0);

      expect(pointSpecies.length, 1);
      expect(pointSpecies.first.name, 'Turdus rufiventris');
      expect(pointSpecies.first.count, 1);
    },
  );

  testWidgets(
    'adding an existing quantitative species to qualitative inventory prompts confirmation and keeps count unchanged when declined',
    (WidgetTester tester) async {
      final pointInventory = Inventory(
        id: 'INV-POINT-2',
        type: InventoryType.invPointCount,
        duration: 8,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 0),
        localityName: 'Trail A',
        observer: 'CB',
      );
      final qualitativeInventory = Inventory(
        id: 'INV-QUAL-2',
        type: InventoryType.invFreeQualitative,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 5),
        localityName: 'Trail A',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(pointInventory);
        await inventoryDao.insertInventory(qualitativeInventory);
        await speciesDao.insertSpecies(
          pointInventory.id,
          Species(
            inventoryId: pointInventory.id,
            name: 'Turdus rufiventris',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 7, 2),
            count: 2,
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

      await addSpeciesViaCustomDialog(tester, 'Turdus rufiventris');

      // Confirmation dialog must be displayed with the species name and quantitative inventory ID.
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text(
          'Turdus rufiventris is already recorded in inventory INV-POINT-2. '
          'Do you want to add 1 individual to its count?',
        ),
        findsOneWidget,
      );

      // Decline incrementing the count.
      await tester.tap(find.text('No'));
      await waitForAsyncDbWork(tester);

      late List<Species> qualSpecies;
      late List<Species> pointSpecies;
      await tester.runAsync(() async {
        qualSpecies = await speciesDao.getSpeciesByInventory(qualitativeInventory.id, false);
        pointSpecies = await speciesDao.getSpeciesByInventory(pointInventory.id, false);
      });

      expect(qualSpecies.length, 1);
      expect(qualSpecies.first.name, 'Turdus rufiventris');
      expect(qualSpecies.first.count, 0);

      expect(pointSpecies.length, 1);
      expect(pointSpecies.first.count, 2);
    },
  );

  testWidgets(
    'adding an existing quantitative species to qualitative inventory increments count by 1 when confirmed',
    (WidgetTester tester) async {
      final transectInventory = Inventory(
        id: 'INV-TRANSECT-3',
        type: InventoryType.invTransectCount,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 0),
        localityName: 'Trail A',
        observer: 'CB',
      );
      final qualitativeInventory = Inventory(
        id: 'INV-QUAL-3',
        type: InventoryType.invFreeQualitative,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 5),
        localityName: 'Trail A',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(transectInventory);
        await inventoryDao.insertInventory(qualitativeInventory);
        await speciesDao.insertSpecies(
          transectInventory.id,
          Species(
            inventoryId: transectInventory.id,
            name: 'Xolmis irupero',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 7, 2),
            count: 2,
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

      await addSpeciesViaCustomDialog(tester, 'Xolmis irupero');

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text(
          'Xolmis irupero is already recorded in inventory INV-TRANSECT-3. '
          'Do you want to add 1 individual to its count?',
        ),
        findsOneWidget,
      );

      // Confirm incrementing the count.
      await tester.tap(find.text('Yes'));
      await waitForAsyncDbWork(tester);

      late List<Species> qualSpecies;
      late List<Species> transectSpecies;
      await tester.runAsync(() async {
        qualSpecies = await speciesDao.getSpeciesByInventory(qualitativeInventory.id, false);
        transectSpecies = await speciesDao.getSpeciesByInventory(transectInventory.id, false);
      });

      expect(qualSpecies.length, 1);
      expect(qualSpecies.first.name, 'Xolmis irupero');
      expect(qualSpecies.first.count, 0);

      expect(transectSpecies.length, 1);
      expect(transectSpecies.first.count, 3);
    },
  );

  testWidgets(
    'adding an existing quantitative species with an explicit count prompts with that count',
    (WidgetTester tester) async {
      final pointInventory = Inventory(
        id: 'INV-POINT-4',
        type: InventoryType.invPointCount,
        duration: 8,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 0),
        localityName: 'Trail A',
        observer: 'CB',
      );
      final qualitativeInventory = Inventory(
        id: 'INV-QUAL-4',
        type: InventoryType.invFreeQualitative,
        duration: 0,
        maxSpecies: 0,
        isPaused: false,
        isFinished: false,
        startTime: DateTime(2026, 4, 10, 7, 5),
        localityName: 'Trail A',
        observer: 'CB',
      );

      await tester.runAsync(() async {
        await inventoryDao.insertInventory(pointInventory);
        await inventoryDao.insertInventory(qualitativeInventory);
        await speciesDao.insertSpecies(
          pointInventory.id,
          Species(
            inventoryId: pointInventory.id,
            name: 'Pitangus sulphuratus',
            isOutOfInventory: false,
            sampleTime: DateTime(2026, 4, 10, 7, 2),
            count: 2,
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

      await addSpeciesViaCustomDialog(tester, '3 Pitangus sulphuratus');

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text(
          'Pitangus sulphuratus is already recorded in inventory INV-POINT-4. '
          'Do you want to add 3 individuals to its count?',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Yes'));
      await waitForAsyncDbWork(tester);

      late List<Species> pointSpecies;
      await tester.runAsync(() async {
        pointSpecies = await speciesDao.getSpeciesByInventory(pointInventory.id, false);
      });

      expect(pointSpecies.length, 1);
      expect(pointSpecies.first.count, 5);
    },
  );
}
