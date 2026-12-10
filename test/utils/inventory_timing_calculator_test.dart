import 'package:flutter_test/flutter_test.dart';
import 'package:xolmis/core/core_consts.dart';
import 'package:xolmis/data/models/inventory.dart';
import 'package:xolmis/utils/inventory_timing_calculator.dart';

void main() {
  group('InventoryTimingCalculator', () {
    final start = DateTime(2026, 4, 1, 8, 0, 0);

    test('deducts multiple pauses accurately for fixed-duration timed inventories', () {
      final inventory = Inventory(
        id: 'INV-FIXED-1',
        type: InventoryType.invPointCount,
        duration: 15, // 900s
        startTime: start,
        pausesList: [
          InventoryPause(
            inventoryId: 'INV-FIXED-1',
            startTime: start.add(const Duration(minutes: 3)),
            endTime: start.add(const Duration(minutes: 8)), // 5 min pause
          ),
          InventoryPause(
            inventoryId: 'INV-FIXED-1',
            startTime: start.add(const Duration(minutes: 12)),
            endTime: start.add(const Duration(minutes: 22)), // 10 min pause
          ),
        ],
      );

      // 25 min wall-clock - 15 min paused = 10 min (600s) active
      final now = start.add(const Duration(minutes: 25));
      final snapshot = InventoryTimingCalculator.calculateState(inventory, now: now);

      expect(snapshot.totalPausedSeconds, closeTo(900.0, 0.01));
      expect(snapshot.totalNetActiveSeconds, closeTo(600.0, 0.01));
      expect(snapshot.elapsedSeconds, closeTo(600.0, 0.01));
      expect(snapshot.shouldAutoFinish, isFalse);

      // 30 min wall-clock - 15 min paused = 15 min (900s) -> auto-finish
      final finishNow = start.add(const Duration(minutes: 30));
      final finishSnapshot = InventoryTimingCalculator.calculateState(inventory, now: finishNow);
      expect(finishSnapshot.totalNetActiveSeconds, closeTo(900.0, 0.01));
      expect(finishSnapshot.shouldAutoFinish, isTrue);
    });

    test('merges overlapping pauses without double-subtracting', () {
      final inventory = Inventory(
        id: 'INV-OVERLAP',
        type: InventoryType.invPointCount,
        duration: 20,
        startTime: start,
        pausesList: [
          InventoryPause(
            inventoryId: 'INV-OVERLAP',
            startTime: start.add(const Duration(minutes: 2)),
            endTime: start.add(const Duration(minutes: 10)),
          ),
          InventoryPause(
            inventoryId: 'INV-OVERLAP',
            startTime: start.add(const Duration(minutes: 6)),
            endTime: start.add(const Duration(minutes: 12)),
          ),
        ],
      );

      // Merged pause is [2m, 12m] = 10 min = 600s
      final now = start.add(const Duration(minutes: 15));
      final snapshot = InventoryTimingCalculator.calculateState(inventory, now: now);

      expect(snapshot.totalPausedSeconds, closeTo(600.0, 0.01));
      expect(snapshot.totalNetActiveSeconds, closeTo(300.0, 0.01));
    });

    test('freezes elapsed time when an open pause is active', () {
      final inventory = Inventory(
        id: 'INV-OPEN-PAUSE',
        type: InventoryType.invPointCount,
        duration: 15,
        startTime: start,
        isPaused: true,
        pauseStartTime: start.add(const Duration(minutes: 4)),
        pausesList: [
          InventoryPause(
            inventoryId: 'INV-OPEN-PAUSE',
            startTime: start.add(const Duration(minutes: 4)),
            endTime: null, // still paused
          ),
        ],
      );

      // Even 2 hours later, active time stays frozen at 4 minutes (240s)
      final twoHoursLater = start.add(const Duration(hours: 2));
      final snapshot = InventoryTimingCalculator.calculateState(inventory, now: twoHoursLater);

      expect(snapshot.totalNetActiveSeconds, closeTo(240.0, 0.01));
      expect(snapshot.elapsedSeconds, closeTo(240.0, 0.01));
      expect(snapshot.shouldAutoFinish, isFalse);
    });

    test('invIntervalQualitative: pauses after last species do NOT corrupt species interval', () {
      // Exact regression test for the user-reported bug:
      // 10-min intervals, species recorded at 4 min (interval 1), followed by a 35-min pause.
      // Previously: grossToLastSpecies (4m) - totalPaused (35m) = -31m -> wrong interval -> premature auto-finish!
      final speciesTime = start.add(const Duration(minutes: 4));
      final inventory = Inventory(
        id: 'INV-INT-1',
        type: InventoryType.invIntervalQualitative,
        duration: 10, // 10 min per interval
        startTime: start,
        speciesList: [
          Species(
            inventoryId: 'INV-INT-1',
            name: 'Turdus rufiventris',
            isOutOfInventory: false,
            sampleTime: speciesTime,
          ),
        ],
        pausesList: [
          InventoryPause(
            inventoryId: 'INV-INT-1',
            startTime: start.add(const Duration(minutes: 5)),
            endTime: start.add(const Duration(minutes: 40)), // 35 min pause AFTER species
          ),
        ],
      );

      // At 08:42:00: wall-clock = 42m, paused = 35m -> net = 7m (still Interval 1!)
      final now = start.add(const Duration(minutes: 42));
      final snapshot = InventoryTimingCalculator.calculateState(
        inventory,
        now: now,
        lastSpeciesTime: speciesTime,
      );

      expect(snapshot.totalNetActiveSeconds, closeTo(420.0, 0.01));
      expect(snapshot.currentInterval, equals(1));
      expect(snapshot.elapsedSeconds, closeTo(420.0, 0.01));
      expect(snapshot.intervalsWithoutNewSpecies, equals(0));
      expect(snapshot.currentIntervalSpeciesCount, equals(1));
      expect(snapshot.shouldAutoFinish, isFalse);
    });

    test('invIntervalQualitative: computes intervals and auto-finish accurately across multiple pauses', () {
      // 10-min intervals:
      // - Pause 1: 08:02 -> 08:12 (10m)
      // - Species A at 08:15 -> net = 15 - 10 = 5m (Interval 1)
      // - Pause 2: 08:25 -> 08:55 (30m)
      // - Check at 09:22 -> wall = 82m, paused = 40m, net = 42m -> Interval 5 (completed: 1[sp], 2, 3, 4 empty -> 3 empty!)
      final speciesA = start.add(const Duration(minutes: 15));
      final inventory = Inventory(
        id: 'INV-INT-2',
        type: InventoryType.invIntervalQualitative,
        duration: 10,
        startTime: start,
        speciesList: [
          Species(
            inventoryId: 'INV-INT-2',
            name: 'Pitangus sulphuratus',
            isOutOfInventory: false,
            sampleTime: speciesA,
          ),
        ],
        pausesList: [
          InventoryPause(
            inventoryId: 'INV-INT-2',
            startTime: start.add(const Duration(minutes: 2)),
            endTime: start.add(const Duration(minutes: 12)),
          ),
          InventoryPause(
            inventoryId: 'INV-INT-2',
            startTime: start.add(const Duration(minutes: 25)),
            endTime: start.add(const Duration(minutes: 55)),
          ),
        ],
      );

      // At 09:02 (wall 62m, paused 40m, net 22m -> Interval 3, elapsed 2m, 1 empty interval [Interval 2])
      final midNow = start.add(const Duration(minutes: 62));
      final midSnap = InventoryTimingCalculator.calculateState(inventory, now: midNow);
      expect(midSnap.currentInterval, equals(3));
      expect(midSnap.elapsedSeconds, closeTo(120.0, 0.01));
      expect(midSnap.intervalsWithoutNewSpecies, equals(1));
      expect(midSnap.currentIntervalSpeciesCount, equals(0));
      expect(midSnap.shouldAutoFinish, isFalse);

      // At 09:22 (wall 82m, paused 40m, net 42m -> Interval 5, 3 empty intervals [2,3,4])
      final endNow = start.add(const Duration(minutes: 82));
      final endSnap = InventoryTimingCalculator.calculateState(inventory, now: endNow);
      expect(endSnap.currentInterval, equals(5));
      expect(endSnap.elapsedSeconds, closeTo(120.0, 0.01));
      expect(endSnap.intervalsWithoutNewSpecies, equals(3));
      expect(endSnap.shouldAutoFinish, isTrue);
    });

    test('invIntervalQualitative: reactivated inventory preserves grace period after reactivation pause', () {
      // Finished at 40m net (Interval 5) with last species in Interval 1; reactivated 20m later
      final speciesA = start.add(const Duration(minutes: 3));
      final oldEnd = start.add(const Duration(minutes: 40));
      final reactivatedAt = start.add(const Duration(minutes: 60));

      final inventory = Inventory(
        id: 'INV-INT-REACT',
        type: InventoryType.invIntervalQualitative,
        duration: 10,
        startTime: start,
        currentInterval: 5,
        intervalsWithoutNewSpecies: 0, // reset on reactivation
        speciesList: [
          Species(
            inventoryId: 'INV-INT-REACT',
            name: 'Zonotrichia capensis',
            isOutOfInventory: false,
            sampleTime: speciesA,
          ),
        ],
        pausesList: [
          InventoryPause(
            inventoryId: 'INV-INT-REACT',
            startTime: oldEnd,
            endTime: reactivatedAt,
          ),
        ],
      );

      // 1 minute after reactivation: still Interval 5, should NOT immediately auto-finish
      final justAfter = reactivatedAt.add(const Duration(minutes: 1));
      final snap1 = InventoryTimingCalculator.calculateState(inventory, now: justAfter);
      expect(snap1.currentInterval, equals(5));
      expect(snap1.intervalsWithoutNewSpecies, equals(0));
      expect(snap1.shouldAutoFinish, isFalse);

      // 30 minutes after reactivation (Interval 8): 3 empty intervals passed -> auto-finish
      final threeIntervalsLater = reactivatedAt.add(const Duration(minutes: 30));
      final snap2 = InventoryTimingCalculator.calculateState(inventory, now: threeIntervalsLater);
      expect(snap2.currentInterval, equals(8));
      expect(snap2.intervalsWithoutNewSpecies, equals(3));
      expect(snap2.shouldAutoFinish, isTrue);
    });

    test('invTimedQualitative: countdown anchors on lastSpeciesTime and excludes subsequent pauses', () {
      final speciesTime = start.add(const Duration(minutes: 8));
      final inventory = Inventory(
        id: 'INV-TIMED-QUAL',
        type: InventoryType.invTimedQualitative,
        duration: 10, // 10 min countdown after each species
        startTime: start,
        speciesList: [
          Species(
            inventoryId: 'INV-TIMED-QUAL',
            name: 'Furnarius rufus',
            isOutOfInventory: false,
            sampleTime: speciesTime,
          ),
        ],
        pausesList: [
          InventoryPause(
            inventoryId: 'INV-TIMED-QUAL',
            startTime: start.add(const Duration(minutes: 10)),
            endTime: start.add(const Duration(minutes: 25)), // 15 min pause after species
          ),
        ],
      );

      // At 08:30: total net = 30 - 15 = 15m, active time since species = (30 - 8) - 15 = 7m (< 10m)
      final now = start.add(const Duration(minutes: 30));
      final snap = InventoryTimingCalculator.calculateState(inventory, now: now);

      expect(snap.totalNetActiveSeconds, closeTo(900.0, 0.01));
      expect(snap.elapsedSeconds, closeTo(420.0, 0.01));
      expect(snap.shouldAutoFinish, isFalse);

      // At 08:33: active time since species = (33 - 8) - 15 = 10m -> auto-finish
      final finishSnap = InventoryTimingCalculator.calculateState(
        inventory,
        now: start.add(const Duration(minutes: 33)),
      );
      expect(finishSnap.elapsedSeconds, closeTo(600.0, 0.01));
      expect(finishSnap.shouldAutoFinish, isTrue);
    });

    test('falls back to legacy totalPausedTimeInSeconds when pausesList is empty', () {
      final inventory = Inventory(
        id: 'INV-LEGACY',
        type: InventoryType.invPointCount,
        duration: 15,
        startTime: start,
        endTime: start.add(const Duration(minutes: 20)),
        isFinished: true,
        totalPausedTimeInSeconds: 300.0,
      );

      final snap = InventoryTimingCalculator.calculateState(inventory);
      expect(snap.totalPausedSeconds, closeTo(300.0, 0.01));
      expect(snap.totalNetActiveSeconds, closeTo(900.0, 0.01));
    });
  });
}
