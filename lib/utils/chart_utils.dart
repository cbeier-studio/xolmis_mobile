import '../core/core_consts.dart';
import '../data/models/inventory.dart';
import 'inventory_timing_calculator.dart';

/// Immutable point used by the accumulation curve.
class SpeciesAccumulationData {
  final int interval;
  final int speciesCount;

  SpeciesAccumulationData(this.interval, this.speciesCount);
}

/// Immutable shaded pause range on the accumulation chart X axis (in seconds from inventory start).
class ChartPauseRange {
  final double startSeconds;
  final double endSeconds;

  const ChartPauseRange({
    required this.startSeconds,
    required this.endSeconds,
  });
}

/// Prepares species richness data aggregated by intervals for charts.
///
/// Returns a map containing:
/// - `'data'`: `List<SpeciesAccumulationData>` where `interval` is in seconds.
/// - `'intervalSize'`: calculated step size (`10`, `60`, or `600` seconds).
/// - `'duration'`: wall-clock duration of the inventory in seconds.
/// - `'pauses'`: `List<ChartPauseRange>` normalized pause spans in seconds relative to `startTime`.
Map<String, dynamic> prepareSpeciesAccumulationData(
  Inventory inventory,
  List<Species> speciesList, {
  DateTime? now,
}) {
  final speciesAccumulationData = <SpeciesAccumulationData>[];
  final speciesByInterval = <int, Set<String>>{};

  // Work entirely in seconds for uniform precision across all interval sizes.
  final startTime = inventory.startTime;
  if (startTime == null) {
    return {
      'data': <SpeciesAccumulationData>[],
      'intervalSize': 60,
      'duration': 0.0,
      'pauses': <ChartPauseRange>[],
    };
  }

  final evaluationNow = now ?? DateTime.now();
  final endTime = inventory.isFinished ? (inventory.endTime ?? evaluationNow) : evaluationNow;
  final wallClockDuration = endTime.difference(startTime).inSeconds;
  final maxAllowedElapsedSeconds = inventory.isFinished
      ? wallClockDuration + (wallClockDuration * kSpeciesChartPostFinishWindowFactor).round()
      : null;

  // For detection inventories (or any inventory where multiple records per species may exist),
  // count only the first record (earliest sampleTime) of each species in the inventory.
  final isDetectionInventory =
      inventory.type == InventoryType.invTransectDetection ||
      inventory.type == InventoryType.invPointDetection;

  List<Species> effectiveSpeciesList = speciesList;
  if (isDetectionInventory) {
    final firstRecordBySpecies = <String, Species>{};
    for (final species in speciesList) {
      if (species.sampleTime == null) continue;
      final existing = firstRecordBySpecies[species.name];
      if (existing == null || species.sampleTime!.isBefore(existing.sampleTime!)) {
        firstRecordBySpecies[species.name] = species;
      }
    }
    effectiveSpeciesList = firstRecordBySpecies.values.toList();
  }

  // Find the latest species registration time among all registered species
  int maxSpeciesElapsed = 0;
  for (final species in effectiveSpeciesList) {
    if (species.sampleTime != null) {
      final elapsed = species.sampleTime!.difference(startTime).inSeconds;
      if (elapsed < 0) {
        continue;
      }
      if (maxAllowedElapsedSeconds != null && elapsed > maxAllowedElapsedSeconds) {
        continue;
      }
      if (elapsed > maxSpeciesElapsed) {
        maxSpeciesElapsed = elapsed;
      }
    }
  }

  // The chart should extend to cover the latest species OR the inventory wall-clock duration.
  // This ensures species registered after the timer/finish are visible.
  final totalElapsedSeconds = maxSpeciesElapsed > wallClockDuration ? maxSpeciesElapsed : wallClockDuration;

  // Use the wallClockDuration as the marker for the inventory's end.
  final inventoryDurationSeconds = wallClockDuration.toDouble();
  final totalElapsedMinutes = totalElapsedSeconds ~/ 60;

  // Choose interval size in seconds:
  //   < 5 min  → 10 s
  //   < 60 min → 60 s (1 min)
  //   >= 60 min → 600 s (10 min)
  int intervalSize;
  if (totalElapsedMinutes < 5) {
    intervalSize = 10;
  } else if (totalElapsedMinutes < 60) {
    intervalSize = 60;
  } else {
    intervalSize = 600;
  }

  final totalIntervals = (totalElapsedSeconds / intervalSize).ceil();

  for (final species in effectiveSpeciesList) {
    final sampleTime = species.sampleTime;

    // Skip species without sample time
    if (sampleTime == null) {
      continue;
    }

    // Calculate the interval index for the species
    final elapsedSeconds = sampleTime.difference(startTime).inSeconds;
    if (elapsedSeconds < 0) {
      continue;
    }
    if (maxAllowedElapsedSeconds != null && elapsedSeconds > maxAllowedElapsedSeconds) {
      continue;
    }
    final interval = elapsedSeconds ~/ intervalSize;

    if (!speciesByInterval.containsKey(interval)) {
      speciesByInterval[interval] = <String>{};
    }

    // Add the species to the interval
    speciesByInterval[interval]!.add(species.name);
  }

  int cumulativeSpeciesCount = 0;
  final seenSpecies = <String>{};

  // Calculate the cumulative species count for each interval
  for (int i = 0; i <= totalIntervals; i++) {
    if (speciesByInterval.containsKey(i)) {
      for (final species in speciesByInterval[i]!) {
        if (!seenSpecies.contains(species)) {
          seenSpecies.add(species);
          cumulativeSpeciesCount++;
        }
      }
    }
    // X value stored in seconds
    speciesAccumulationData.add(SpeciesAccumulationData(i * intervalSize, cumulativeSpeciesCount));
  }

  final chartMaxSeconds = totalIntervals * intervalSize;
  final chartEndBoundary = startTime.add(Duration(seconds: chartMaxSeconds > 0 ? chartMaxSeconds : 0));
  final normalizedPauses = InventoryTimingCalculator.normalizePauses(
    inventory.pausesList,
    referenceNow: endTime,
    isLegacyPaused: inventory.isPaused,
    legacyPauseStartTime: inventory.pauseStartTime,
    clampStart: startTime,
    clampEnd: chartEndBoundary,
  );
  final pauseRanges = normalizedPauses
      .map(
        (range) => ChartPauseRange(
          startSeconds: range.start.difference(startTime).inMilliseconds / 1000.0,
          endSeconds: range.end.difference(startTime).inMilliseconds / 1000.0,
        ),
      )
      .toList();

  return {
    'data': speciesAccumulationData,
    'intervalSize': intervalSize,
    'duration': inventoryDurationSeconds,
    'pauses': pauseRanges,
  };
}
