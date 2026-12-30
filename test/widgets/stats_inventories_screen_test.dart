import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:xolmis/core/core_consts.dart';
import 'package:xolmis/data/models/inventory.dart';
import 'package:xolmis/generated/l10n.dart';
import 'package:xolmis/providers/inventory_provider.dart';
import 'package:xolmis/providers/poi_provider.dart';
import 'package:xolmis/providers/species_provider.dart';
import 'package:xolmis/screens/statistics/stats_inventories_screen.dart';

class _InventoryProvider extends Fake with ChangeNotifier implements InventoryProvider {}

class _SpeciesProvider extends Fake with ChangeNotifier implements SpeciesProvider {}

class _PoiProvider extends Fake with ChangeNotifier implements PoiProvider {}

Inventory _inventory(int index) {
  final id = 'I$index';
  return Inventory(
    id: id,
    type: InventoryType.invCasual,
    duration: 10,
    isFinished: true,
    startTime: DateTime(2026, 1, 1, 8, index),
    speciesList: [
      Species(inventoryId: id, name: 'Shared', count: 1, isOutOfInventory: false),
      Species(inventoryId: id, name: 'Species $index', count: 1, isOutOfInventory: false),
    ],
  );
}

void main() {
  for (final shared in [false, true]) {
    testWidgets('${shared ? 'Shared' : 'Exclusive'} species details build inventory pairs as needed', (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<InventoryProvider>(create: (_) => _InventoryProvider()),
            ChangeNotifierProvider<SpeciesProvider>(create: (_) => _SpeciesProvider()),
            ChangeNotifierProvider<PoiProvider>(create: (_) => _PoiProvider()),
          ],
          child: MaterialApp(
            localizationsDelegates: S.localizationsDelegates,
            supportedLocales: S.supportedLocales,
            home: StatsInventoriesScreen(inventories: List.generate(8, _inventory)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final labels = S.of(tester.element(find.byType(StatsInventoriesScreen)));
      final buttons = find.widgetWithText(OutlinedButton, labels.details);
      await tester.tap(shared ? buttons.first : buttons.last);
      await tester.pumpAndSettle();

      final dialog = find.byType(Dialog);
      final title = find.text(shared ? labels.sharedSpecies : labels.exclusiveSpecies);
      expect(find.descendant(of: dialog, matching: title), findsOneWidget);
      expect(find.text('I0 × I1'), findsOneWidget);
      final lastPair = find.text('I6 × I7');
      expect(lastPair, findsNothing);

      await tester.scrollUntilVisible(
        lastPair,
        300,
        scrollable: find.descendant(of: dialog, matching: find.byType(Scrollable)),
      );
      await tester.pumpAndSettle();
      expect(lastPair, findsOneWidget);
      expect(find.text('I0 × I1'), findsNothing);
    });
  }
}
