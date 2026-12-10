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
import 'package:xolmis/screens/inventory/inventories_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDbDir;
  late DatabaseHelper databaseHelper;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDbDir = await Directory.systemTemp.createTemp('xolmis_ind_counter_test_');
    await databaseFactory.setDatabasesPath(tempDbDir.path);
  });

  tearDownAll(() async {
    final db = await databaseHelper.database;
    await db?.close();
    if (tempDbDir.existsSync()) {
      tempDbDir.deleteSync(recursive: true);
    }
  });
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

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    databaseHelper = DatabaseHelper();
    await databaseHelper.initDatabase();

    final db = await databaseHelper.database;
    await db?.delete('pois');
    await db?.delete('species');
    await db?.delete('vegetation');
    await db?.delete('weather');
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

  Widget buildTestApp() {
    return MultiProvider(
      providers: [
        Provider<InventoryDao>.value(value: inventoryDao),
        Provider<SpeciesDao>.value(value: speciesDao),
        Provider<PoiDao>.value(value: poiDao),
        Provider<VegetationDao>.value(value: vegetationDao),
        Provider<WeatherDao>.value(value: weatherDao),
        ChangeNotifierProvider<InventoryProvider>.value(
          value: inventoryProvider,
        ),
        ChangeNotifierProvider<SpeciesProvider>.value(value: speciesProvider),
        ChangeNotifierProvider<PoiProvider>.value(value: poiProvider),
        ChangeNotifierProvider<VegetationProvider>.value(
          value: vegetationProvider,
        ),
        ChangeNotifierProvider<WeatherProvider>.value(value: weatherProvider),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          S.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: S.supportedLocales,
        home: InventoriesScreen(
          scaffoldKey: GlobalKey<ScaffoldState>(),
        ),
      ),
    );
  }

  test(
    'getInventoriesSummary aggregates within and out-of-inventory individuals',
    () async {
      final inv = Inventory(
        id: 'INV-SQL-1',
        type: InventoryType.invTransectCount,
        duration: 0,
        isFinished: false,
      );
      await inventoryDao.insertInventory(inv);
      await speciesDao.insertSpecies(
        inv.id,
        Species(
          inventoryId: inv.id,
          name: 'Turdus rufiventris',
          isOutOfInventory: false,
          count: 4,
        ),
      );
      await speciesDao.insertSpecies(
        inv.id,
        Species(
          inventoryId: inv.id,
          name: 'Furnarius rufus',
          isOutOfInventory: true,
          count: 2,
        ),
      );

      final summaries = await inventoryDao.getInventoriesSummary();
      expect(summaries, hasLength(1));
      expect(summaries.first.speciesCount, equals(2));
      expect(summaries.first.speciesWithinCount, equals(1));
      expect(summaries.first.speciesOutOfInventoryCount, equals(1));
      expect(summaries.first.individualsCount, equals(6));
      expect(summaries.first.individualsWithinCount, equals(4));
      expect(summaries.first.individualsOutOfInventoryCount, equals(2));
    },
  );

  testWidgets(
    'InventoriesScreen hides individuals counter when 0 and shows split pill when > 0',
    (WidgetTester tester) async {
      await tester.runAsync(() async {
        final zeroIndividualsInv = Inventory(
          id: 'INV-ZERO',
          type: InventoryType.invFreeQualitative,
          duration: 0,
          isFinished: false,
        );
        await inventoryDao.insertInventory(zeroIndividualsInv);
        await speciesDao.insertSpecies(
          zeroIndividualsInv.id,
          Species(
            inventoryId: zeroIndividualsInv.id,
            name: 'Pitangus sulphuratus',
            isOutOfInventory: false,
            count: 0,
          ),
        );

        final countedInv = Inventory(
          id: 'INV-COUNTED',
          type: InventoryType.invTransectCount,
          duration: 0,
          isFinished: false,
        );
        await inventoryDao.insertInventory(countedInv);
        await speciesDao.insertSpecies(
          countedInv.id,
          Species(
            inventoryId: countedInv.id,
            name: 'Turdus rufiventris',
            isOutOfInventory: false,
            count: 4,
          ),
        );
        await speciesDao.insertSpecies(
          countedInv.id,
          Species(
            inventoryId: countedInv.id,
            name: 'Furnarius rufus',
            isOutOfInventory: true,
            count: 2,
          ),
        );
      });

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.pump();

      final BuildContext context = tester.element(find.byType(InventoriesScreen));
      await tester.runAsync(() async {
        await inventoryProvider.fetchInventoriesSummary(context);
      });
      await tester.pumpAndSettle();

      // Zero-individual inventory should not show individuals label
      final zeroTile = find.ancestor(
        of: find.text('INV-ZERO'),
        matching: find.byType(ListTile),
      );
      expect(zeroTile, findsOneWidget);
      expect(
        find.descendant(of: zeroTile, matching: find.text('individuals')),
        findsNothing,
      );
      expect(
        find.descendant(of: zeroTile, matching: find.text('individual')),
        findsNothing,
      );

      // Counted inventory should show split individuals pill (4 and + 2) and label
      final countedTile = find.ancestor(
        of: find.text('INV-COUNTED'),
        matching: find.byType(ListTile),
      );
      expect(countedTile, findsOneWidget);
      expect(
        find.descendant(of: countedTile, matching: find.text('4')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: countedTile, matching: find.text('+ 2')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: countedTile, matching: find.text('individuals')),
        findsOneWidget,
      );

      // Updating a species count should update the individuals pill via updateSpeciesCount
      await tester.runAsync(() async {
        await speciesProvider.loadSpeciesForInventory('INV-ZERO');
        final sp = speciesProvider.getSpeciesForInventory('INV-ZERO').first;
        await speciesProvider.incrementIndividualsCount(sp);
      });
      inventoryProvider.updateSpeciesCount('INV-ZERO');
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: zeroTile, matching: find.text('individual')),
        findsOneWidget,
      );
    },
  );
}
