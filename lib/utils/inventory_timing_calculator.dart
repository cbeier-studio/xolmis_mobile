import '../core/core_consts.dart';
import '../data/models/inventory.dart';

/// Represents a normalized, non-overlapping pause interval `[start, end]`.
class NormalizedPauseRange {
  final DateTime start;
  final DateTime end;

  const NormalizedPauseRange({
    required this.start,
    required this.end,
  });

  /// Duration of this interval in seconds.
  double get durationSeconds {
    final diffMs = end.difference(start).inMilliseconds;
    return diffMs <= 0 ? 0.0 : diffMs / 1000.0;
  }
}

/// Snapshot of derived timing metrics for an [Inventory] at a specific instant.
class InventoryTimingSnapshot {
  /// Total active (non-paused) sampling seconds since [Inventory.startTime].
  final double totalNetActiveSeconds;

  /// Timer progress seconds relevant to the inventory type:
  /// - For [InventoryType.invIntervalQualitative]: seconds elapsed in the current interval.
  /// - For [InventoryType.invTimedQualitative]: active seconds elapsed since the last species
  ///   (or since start if no species exist yet).
  /// - For other timed inventories: same as [totalNetActiveSeconds].
  final double elapsedSeconds;

  /// Current 1-based interval number for [InventoryType.invIntervalQualitative].
  final int currentInterval;

  /// Consecutive completed intervals without new species for [InventoryType.invIntervalQualitative].
  final int intervalsWithoutNewSpecies;

  /// Species count in the current interval for [InventoryType.invIntervalQualitative].
  final int currentIntervalSpeciesCount;

  /// Total paused seconds accumulated up to the evaluation instant.
  final double totalPausedSeconds;

  /// Whether the inventory has satisfied its automatic finish condition at the evaluation instant.
  final bool shouldAutoFinish;

  const InventoryTimingSnapshot({
    required this.totalNetActiveSeconds,
    required this.elapsedSeconds,
    required this.currentInterval,
    required this.intervalsWithoutNewSpecies,
    required this.currentIntervalSpeciesCount,
    required this.totalPausedSeconds,
    required this.shouldAutoFinish,
  });
}

/// Pure, deterministic timing engine for [Inventory] pause and elapsed-time calculations.
///
/// All elapsed-time, interval-index, and chart-shading calculations derive from
/// `(startTime, pausesList, referenceNow)` instead of accumulating periodic deltas.
class InventoryTimingCalculator {
  const InventoryTimingCalculator._();

  /// Normalizes and merges [pauses] into sorted, non-overlapping intervals.
  ///
  /// Open pauses (`endTime == null`) are bounded by [referenceNow]. When [pauses]
  /// is empty and legacy pause state (`isLegacyPaused` with `legacyPauseStartTime`)
  /// is active, that open pause is included automatically.
  static List<NormalizedPauseRange> normalizePauses(
    List<InventoryPause> pauses, {
    required DateTime referenceNow,
    bool isLegacyPaused = false,
    DateTime? legacyPauseStartTime,
    DateTime? clampStart,
    DateTime? clampEnd,
  }) {
    final rawRanges = <NormalizedPauseRange>[];

    if (pauses.isNotEmpty) {
      for (final pause in pauses) {
        var start = pause.startTime;
        var end = pause.endTime ?? referenceNow;
        if (clampStart != null && start.isBefore(clampStart)) {
          start = clampStart;
        }
        if (clampEnd != null && end.isAfter(clampEnd)) {
          end = clampEnd;
        }
        if (end.isAfter(start)) {
          rawRanges.add(NormalizedPauseRange(start: start, end: end));
        }
      }
    } else if (isLegacyPaused && legacyPauseStartTime != null) {
      var start = legacyPauseStartTime;
      var end = referenceNow;
      if (clampStart != null && start.isBefore(clampStart)) {
        start = clampStart;
      }
      if (clampEnd != null && end.isAfter(clampEnd)) {
        end = clampEnd;
      }
      if (end.isAfter(start)) {
        rawRanges.add(NormalizedPauseRange(start: start, end: end));
      }
    }

    if (rawRanges.length <= 1) {
      return rawRanges;
    }

    rawRanges.sort((a, b) => a.start.compareTo(b.start));

    final merged = <NormalizedPauseRange>[rawRanges.first];
    for (int i = 1; i < rawRanges.length; i++) {
      final current = rawRanges[i];
      final last = merged.last;
      if (!current.start.isAfter(last.end)) {
        final mergedEnd = current.end.isAfter(last.end) ? current.end : last.end;
        merged[merged.length - 1] = NormalizedPauseRange(start: last.start, end: mergedEnd);
      } else {
        merged.add(current);
      }
    }

    return merged;
  }

  /// Calculates the total paused seconds overlapping the window `[from, to]`.
  ///
  /// When [pauses] is empty, falls back to [legacyTotalPausedSeconds] plus any
  /// ongoing legacy pause `[legacyPauseStartTime, referenceNow]`, clamped to
  /// the window length.
  static double pausedSecondsBetween(
    DateTime from,
    DateTime to,
    List<InventoryPause> pauses, {
    DateTime? referenceNow,
    double legacyTotalPausedSeconds = 0.0,
    bool isLegacyPaused = false,
    DateTime? legacyPauseStartTime,
  }) {
    if (!to.isAfter(from)) {
      return 0.0;
    }

    final windowSeconds = to.difference(from).inMilliseconds / 1000.0;
    final effectiveNow = referenceNow ?? to;

    if (pauses.isNotEmpty) {
      final merged = normalizePauses(
        pauses,
        referenceNow: effectiveNow,
        clampStart: from,
        clampEnd: to,
      );
      double paused = 0.0;
      for (final range in merged) {
        paused += range.durationSeconds;
      }
      return paused > windowSeconds ? windowSeconds : paused;
    }

    // Legacy fallback for inventories recorded before `inventory_pauses` existed.
    double paused = legacyTotalPausedSeconds > 0 ? legacyTotalPausedSeconds : 0.0;
    if (isLegacyPaused && legacyPauseStartTime != null) {
      final legacyRanges = normalizePauses(
        const [],
        referenceNow: effectiveNow,
        isLegacyPaused: true,
        legacyPauseStartTime: legacyPauseStartTime,
        clampStart: from,
        clampEnd: to,
      );
      for (final range in legacyRanges) {
        paused += range.durationSeconds;
      }
    }

    if (paused < 0) return 0.0;
    return paused > windowSeconds ? windowSeconds : paused;
  }

  /// Calculates total paused seconds for [inventory] up to [now] (or [Inventory.endTime] when finished).
  static double totalPausedSeconds(Inventory inventory, {DateTime? now}) {
    final effectiveEnd = inventory.isFinished
        ? (inventory.endTime ?? now ?? DateTime.now())
        : (now ?? DateTime.now());

    if (inventory.pausesList.isNotEmpty) {
      final merged = normalizePauses(
        inventory.pausesList,
        referenceNow: effectiveEnd,
        clampEnd: effectiveEnd,
      );
      double total = 0.0;
      for (final range in merged) {
        total += range.durationSeconds;
      }
      return total;
    }

    double legacyTotal = inventory.totalPausedTimeInSeconds > 0
        ? inventory.totalPausedTimeInSeconds
        : 0.0;
    if (!inventory.isFinished && inventory.isPaused && inventory.pauseStartTime != null) {
      final openMs = effectiveEnd.difference(inventory.pauseStartTime!).inMilliseconds;
      if (openMs > 0) {
        legacyTotal += openMs / 1000.0;
      }
    }
    return legacyTotal;
  }

  /// Calculates net active (non-paused) seconds for [inventory] between [from] and [to].
  static double netActiveSecondsBetween(
    Inventory inventory,
    DateTime from,
    DateTime to, {
    DateTime? now,
  }) {
    if (!to.isAfter(from)) {
      return 0.0;
    }
    final grossSeconds = to.difference(from).inMilliseconds / 1000.0;
    final pausedSeconds = pausedSecondsBetween(
      from,
      to,
      inventory.pausesList,
      referenceNow: now ?? to,
      legacyTotalPausedSeconds: inventory.totalPausedTimeInSeconds,
      isLegacyPaused: inventory.isPaused,
      legacyPauseStartTime: inventory.pauseStartTime,
    );
    final net = grossSeconds - pausedSeconds;
    return net < 0 ? 0.0 : net;
  }

  /// Calculates net active (non-paused) seconds elapsed from [Inventory.startTime] to [targetTime].
  static double netActiveSecondsAt(
    Inventory inventory,
    DateTime targetTime, {
    DateTime? now,
  }) {
    final startTime = inventory.startTime;
    if (startTime == null) {
      return 0.0;
    }
    return netActiveSecondsBetween(
      inventory,
      startTime,
      targetTime,
      now: now,
    );
  }

  /// Computes a full timing snapshot for [inventory] at [now].
  ///
  /// Provide [speciesList] or [lastSpeciesTime] for accurate species-aware
  /// calculations in [InventoryType.invIntervalQualitative] and
  /// [InventoryType.invTimedQualitative]. When omitted, falls back to
  /// [Inventory.speciesList].
  static InventoryTimingSnapshot calculateState(
    Inventory inventory, {
    DateTime? now,
    List<Species>? speciesList,
    DateTime? lastSpeciesTime,
  }) {
    final evaluationNow = now ?? DateTime.now();
    final effectiveNow = inventory.isFinished
        ? (inventory.endTime ?? evaluationNow)
        : evaluationNow;

    final startTime = inventory.startTime;
    final totalPaused = totalPausedSeconds(inventory, now: effectiveNow);

    if (startTime == null) {
      return InventoryTimingSnapshot(
        totalNetActiveSeconds: inventory.elapsedTime,
        elapsedSeconds: inventory.elapsedTime,
        currentInterval: inventory.currentInterval,
        intervalsWithoutNewSpecies: inventory.intervalsWithoutNewSpecies,
        currentIntervalSpeciesCount: inventory.currentIntervalSpeciesCount,
        totalPausedSeconds: totalPaused,
        shouldAutoFinish: false,
      );
    }

    final totalNetActive = netActiveSecondsAt(
      inventory,
      effectiveNow,
      now: effectiveNow,
    );

    final effectiveSpecies = speciesList ?? inventory.speciesList;
    final resolvedLastSpeciesTime = lastSpeciesTime ?? _findLatestSpeciesTime(effectiveSpecies);

    // 1. Interval qualitative inventories (repeating intervals, auto-finish after 3 empty intervals)
    if (inventory.type == InventoryType.invIntervalQualitative && inventory.duration > 0) {
      final intervalDurationSeconds = inventory.duration * 60.0;
      final preciseCurrentInterval = (totalNetActive / intervalDurationSeconds).floor() + 1;
      final completedIntervalsDuration = (preciseCurrentInterval - 1) * intervalDurationSeconds;
      final elapsedInCurrentInterval = (totalNetActive - completedIntervalsDuration).clamp(
        0.0,
        intervalDurationSeconds,
      );

      int recalculatedSpeciesCount = 0;
      int emptySinceLastSpecies = 0;

      if (resolvedLastSpeciesTime != null) {
        final netSecondsToLastSpecies = netActiveSecondsAt(
          inventory,
          resolvedLastSpeciesTime,
          now: effectiveNow,
        );
        final intervalOfLastSpecies = (netSecondsToLastSpecies / intervalDurationSeconds).floor() + 1;

        if (intervalOfLastSpecies >= preciseCurrentInterval) {
          recalculatedSpeciesCount = _countSpeciesInInterval(
            inventory,
            effectiveSpecies,
            targetInterval: preciseCurrentInterval,
            intervalDurationSeconds: intervalDurationSeconds,
            now: effectiveNow,
          );
          if (recalculatedSpeciesCount == 0) {
            recalculatedSpeciesCount = 1;
          }
          emptySinceLastSpecies = 0;
        } else {
          recalculatedSpeciesCount = 0;
          emptySinceLastSpecies = preciseCurrentInterval - intervalOfLastSpecies - 1;
        }
      } else {
        recalculatedSpeciesCount = 0;
        emptySinceLastSpecies = preciseCurrentInterval - 1;
      }

      if (emptySinceLastSpecies < 0) {
        emptySinceLastSpecies = 0;
      }

      // Preserve grace period if the inventory was reactivated after previously
      // finishing with 3 empty intervals (intervalsWithoutNewSpecies reset to 0).
      final intervalDelta = preciseCurrentInterval - inventory.currentInterval;
      int preciseIntervalsWithoutNewSpecies;
      if (intervalDelta >= 0) {
        final maxFromPreviousState = inventory.intervalsWithoutNewSpecies + intervalDelta;
        preciseIntervalsWithoutNewSpecies = emptySinceLastSpecies < maxFromPreviousState
            ? emptySinceLastSpecies
            : maxFromPreviousState;
      } else {
        preciseIntervalsWithoutNewSpecies = emptySinceLastSpecies;
      }

      if (preciseIntervalsWithoutNewSpecies < 0) {
        preciseIntervalsWithoutNewSpecies = 0;
      }

      final shouldFinish = !inventory.isFinished &&
          !inventory.isPaused &&
          preciseIntervalsWithoutNewSpecies >= 3;

      return InventoryTimingSnapshot(
        totalNetActiveSeconds: totalNetActive,
        elapsedSeconds: elapsedInCurrentInterval,
        currentInterval: preciseCurrentInterval,
        intervalsWithoutNewSpecies: preciseIntervalsWithoutNewSpecies,
        currentIntervalSpeciesCount: recalculatedSpeciesCount,
        totalPausedSeconds: totalPaused,
        shouldAutoFinish: shouldFinish,
      );
    }

    // 2. Timed qualitative inventories (countdown resets each time a new species is recorded)
    if (inventory.type == InventoryType.invTimedQualitative && inventory.duration > 0) {
      final anchorTime = (resolvedLastSpeciesTime != null && resolvedLastSpeciesTime.isAfter(startTime))
          ? resolvedLastSpeciesTime
          : startTime;
      final elapsedSinceAnchor = netActiveSecondsBetween(
        inventory,
        anchorTime,
        effectiveNow,
        now: effectiveNow,
      );
      final shouldFinish = !inventory.isFinished &&
          !inventory.isPaused &&
          elapsedSinceAnchor >= inventory.duration * 60.0;

      return InventoryTimingSnapshot(
        totalNetActiveSeconds: totalNetActive,
        elapsedSeconds: elapsedSinceAnchor,
        currentInterval: inventory.currentInterval,
        intervalsWithoutNewSpecies: inventory.intervalsWithoutNewSpecies,
        currentIntervalSpeciesCount: inventory.currentIntervalSpeciesCount,
        totalPausedSeconds: totalPaused,
        shouldAutoFinish: shouldFinish,
      );
    }

    // 3. Fixed-duration timed inventories (point count, transect count, detection, etc.)
    if (inventory.duration > 0) {
      final shouldFinish = !inventory.isFinished &&
          !inventory.isPaused &&
          totalNetActive >= inventory.duration * 60.0;

      return InventoryTimingSnapshot(
        totalNetActiveSeconds: totalNetActive,
        elapsedSeconds: totalNetActive,
        currentInterval: inventory.currentInterval,
        intervalsWithoutNewSpecies: inventory.intervalsWithoutNewSpecies,
        currentIntervalSpeciesCount: inventory.currentIntervalSpeciesCount,
        totalPausedSeconds: totalPaused,
        shouldAutoFinish: shouldFinish,
      );
    }

    // 4. Untimed inventories (duration == 0)
    return InventoryTimingSnapshot(
      totalNetActiveSeconds: totalNetActive,
      elapsedSeconds: 0.0,
      currentInterval: inventory.currentInterval,
      intervalsWithoutNewSpecies: inventory.intervalsWithoutNewSpecies,
      currentIntervalSpeciesCount: inventory.currentIntervalSpeciesCount,
      totalPausedSeconds: totalPaused,
      shouldAutoFinish: false,
    );
  }

  /// Finds the latest non-null `sampleTime` across [speciesList].
  static DateTime? _findLatestSpeciesTime(List<Species> speciesList) {
    DateTime? latest;
    for (final species in speciesList) {
      final time = species.sampleTime;
      if (time == null) continue;
      if (latest == null || time.isAfter(latest)) {
        latest = time;
      }
    }
    return latest;
  }

  /// Counts how many species records in [speciesList] fall within [targetInterval].
  static int _countSpeciesInInterval(
    Inventory inventory,
    List<Species> speciesList, {
    required int targetInterval,
    required double intervalDurationSeconds,
    required DateTime now,
  }) {
    int count = 0;
    for (final species in speciesList) {
      final time = species.sampleTime;
      if (time == null) continue;
      final netSeconds = netActiveSecondsAt(inventory, time, now: now);
      final interval = (netSeconds / intervalDurationSeconds).floor() + 1;
      if (interval == targetInterval) {
        count++;
      }
    }
    return count;
  }
}
