import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';

import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/core_consts.dart';
import '../../utils/inventory_timing_calculator.dart';
import '../../utils/utils.dart';

import '../daos/inventory_dao.dart';

import '../../main.dart';

T? _enumFromDynamic<T extends Enum>(List<T> values, dynamic raw) {
  if (raw == null) return null;
  if (raw is int && raw >= 0 && raw < values.length) {
    return values[raw];
  }

  final rawString = raw.toString();
  for (final value in values) {
    if (value.name == rawString) {
      return value;
    }
  }

  final index = int.tryParse(rawString);
  if (index != null && index >= 0 && index < values.length) {
    return values[index];
  }

  return null;
}

List<T>? _enumListFromDynamic<T extends Enum>(List<T> values, dynamic raw) {
  if (raw == null) return null;

  final decoded = raw is String ? jsonDecode(raw) : raw;
  if (decoded is! List) return null;

  final result = <T>[];
  for (final item in decoded) {
    final value = _enumFromDynamic(values, item);
    if (value != null) {
      result.add(value);
    }
  }

  return result.isEmpty ? null : result;
}

String? _enumValueToName<T extends Enum>(T? value) => value?.name;

String? _speciesReproductiveStatusToCode(SpeciesReproductiveStatus? value) => value?.code;

SpeciesReproductiveStatus? _speciesReproductiveStatusFromDynamic(dynamic raw) {
  if (raw is int && raw >= 0 && raw < SpeciesReproductiveStatus.values.length) {
    return SpeciesReproductiveStatus.values[raw];
  }

  return parseSpeciesReproductiveStatus(raw);
}

SpeciesActivity? _speciesActivityFromDynamic(dynamic raw) {
  return parseSpeciesActivity(raw);
}

List<SpeciesActivity>? _speciesActivityListFromDynamic(dynamic raw) {
  if (raw == null) return null;

  final decoded = raw is String ? jsonDecode(raw) : raw;
  if (decoded is! List) return null;

  final result = <SpeciesActivity>[];
  for (final item in decoded) {
    final value = _speciesActivityFromDynamic(item);
    if (value != null) {
      result.add(value);
    }
  }

  return result.isEmpty ? null : result;
}

List<String>? _enumListToNames<T extends Enum>(List<T>? values) {
  if (values == null || values.isEmpty) return null;
  return values.map((value) => value.name).toList();
}

String? _enumListToJson<T extends Enum>(List<T>? values) {
  final names = _enumListToNames(values);
  return names == null ? null : jsonEncode(names);
}

/// Represents a point of interest linked to a species record.
class Poi {
  late int? id;
  final int speciesId;
  DateTime? sampleTime;
  double longitude;
  double latitude;
  String? notes;

  Poi({
    this.id,
    required this.speciesId,
    required this.sampleTime,
    required this.longitude,
    required this.latitude,
    this.notes,
  });

  /// Creates a [Poi] instance from a SQLite row [map].
  factory Poi.fromMap(Map<String, dynamic> map) {
    return Poi(
      id: map['id'],
      speciesId: map['speciesId'],
      sampleTime: map['sampleTime'] != null ? DateTime.parse(map['sampleTime']) : null,
      longitude: map['longitude'],
      latitude: map['latitude'],
      notes: map['notes'],
    );
  }

  /// Returns a copy of this [Poi] with the specified fields replaced.
  Poi copyWith({int? id, int? speciesId, DateTime? sampleTime, double? longitude, double? latitude, String? notes}) {
    return Poi(
      id: id ?? this.id,
      speciesId: speciesId ?? this.speciesId,
      sampleTime: sampleTime ?? this.sampleTime,
      longitude: longitude ?? this.longitude,
      latitude: latitude ?? this.latitude,
      notes: notes ?? this.notes,
    );
  }

  /// Converts this [Poi] to a SQLite-compatible map, using [speciesId] as the
  /// foreign key value.
  Map<String, dynamic> toMap(int speciesId) {
    return {
      'id': id,
      'speciesId': speciesId,
      'sampleTime': sampleTime?.toIso8601String(),
      'longitude': longitude,
      'latitude': latitude,
      'notes': notes,
    };
  }

  /// Converts this [Poi] to a JSON-compatible map for export.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'speciesId': speciesId,
      'sampleTime': sampleTime?.toIso8601String(),
      'longitude': longitude,
      'latitude': latitude,
      'notes': notes,
    };
  }

  /// Creates a [Poi] instance from a JSON map.
  factory Poi.fromJson(Map<String, dynamic> json) {
    return Poi(
      id: json['id'],
      speciesId: json['speciesId'],
      sampleTime: json['sampleTime'] != null ? DateTime.parse(json['sampleTime']) : null,
      longitude: json['longitude'],
      latitude: json['latitude'],
      notes: json['notes'],
    );
  }

  @override
  String toString() {
    return 'Poi{'
        'id: $id, '
        'speciesId: $speciesId, '
        'sampleTime: $sampleTime, '
        'longitude: $longitude, '
        'latitude: $latitude, '
        'notes: $notes}';
  }
}

/// Represents a species observation recorded inside an inventory.
class Species {
  late int? id;
  final String inventoryId;
  final String name;
  bool isOutOfInventory;
  bool isDoubtful;
  int count;
  String? notes;
  DateTime? sampleTime;
  double? distance;
  double? flightHeight;
  String? flightDirection;
  List<SpeciesHabitat>? habitats;
  List<SpeciesDetectionMode>? detectionModes;
  SpeciesReproductiveStatus? reproductiveStatus;
  SpeciesSex? sex;
  List<SpeciesActivity>? activities;
  List<Poi> pois;

  Species({
    this.id,
    required this.inventoryId,
    required this.name,
    required this.isOutOfInventory,
    this.isDoubtful = false,
    this.count = 0,
    this.notes,
    this.sampleTime,
    this.distance,
    this.flightHeight,
    this.flightDirection,
    this.habitats,
    this.detectionModes,
    this.reproductiveStatus,
    this.sex,
    this.activities,
    this.pois = const [],
  });

  /// Creates a [Species] instance from a SQLite row [map], associating the
  /// given [pois] list.
  factory Species.fromMap(Map<String, dynamic> map, List<Poi> pois) {
    return Species(
      id: map['id'],
      inventoryId: map['inventoryId'],
      name: map['name'],
      count: map['count'],
      notes: map['notes'],
      sampleTime: map['sampleTime'] != null ? DateTime.parse(map['sampleTime']) : null,
      isOutOfInventory: map['isOutOfInventory'] == 1, // Convert int to boolean
      isDoubtful: map['isDoubtful'] == 1,
      distance: map['distance'],
      flightHeight: map['flightHeight'],
      flightDirection: map['flightDirection'],
      habitats: _enumListFromDynamic(SpeciesHabitat.values, map['habitats']),
      detectionModes: _enumListFromDynamic(SpeciesDetectionMode.values, map['detectionModes']),
      reproductiveStatus: _speciesReproductiveStatusFromDynamic(map['reproductiveStatus']),
      sex: _enumFromDynamic(SpeciesSex.values, map['sex']),
      activities: _speciesActivityListFromDynamic(map['activities']),
      pois: pois,
    );
  }

  /// Returns a copy of this [Species] with the specified fields replaced.
  Species copyWith({
    int? id,
    String? inventoryId,
    String? name,
    bool? isOutOfInventory,
    bool? isDoubtful,
    int? count,
    String? notes,
    DateTime? sampleTime,
    double? distance,
    double? flightHeight,
    String? flightDirection,
    List<SpeciesHabitat>? habitats,
    List<SpeciesDetectionMode>? detectionModes,
    SpeciesReproductiveStatus? reproductiveStatus,
    SpeciesSex? sex,
    List<SpeciesActivity>? activities,
    List<Poi>? pois,
  }) {
    return Species(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      name: name ?? this.name,
      isOutOfInventory: isOutOfInventory ?? this.isOutOfInventory,
      isDoubtful: isDoubtful ?? this.isDoubtful,
      count: count ?? this.count,
      notes: notes ?? this.notes,
      sampleTime: sampleTime ?? this.sampleTime,
      distance: distance ?? this.distance,
      flightHeight: flightHeight ?? this.flightHeight,
      flightDirection: flightDirection ?? this.flightDirection,
      habitats: habitats ?? this.habitats,
      detectionModes: detectionModes ?? this.detectionModes,
      reproductiveStatus: reproductiveStatus ?? this.reproductiveStatus,
      sex: sex ?? this.sex,
      activities: activities ?? this.activities,
      pois: pois ?? this.pois,
    );
  }

  /// Converts this [Species] to a SQLite-compatible map, using [inventoryId]
  /// as the foreign key value.
  Map<String, dynamic> toMap(String inventoryId) {
    return {
      'id': id,
      'inventoryId': inventoryId,
      'name': name,
      'isOutOfInventory': isOutOfInventory ? 1 : 0,
      'isDoubtful': isDoubtful ? 1 : 0,
      'count': count,
      'notes': notes,
      'sampleTime': sampleTime?.toIso8601String(),
      'distance': distance,
      'flightHeight': flightHeight,
      'flightDirection': flightDirection,
      'habitats': _enumListToJson(habitats),
      'detectionModes': _enumListToJson(detectionModes),
      'reproductiveStatus': _speciesReproductiveStatusToCode(reproductiveStatus),
      'sex': _enumValueToName(sex),
      'activities': _enumListToJson(activities),
    };
  }

  /// Converts this [Species] to a JSON-compatible map for export, including
  /// the nested [pois] list.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inventoryId': inventoryId,
      'name': name,
      'isOutOfInventory': isOutOfInventory ? 1 : 0,
      'isDoubtful': isDoubtful ? 1 : 0,
      'count': count,
      'notes': notes,
      'sampleTime': sampleTime?.toIso8601String(),
      'distance': distance,
      'flightHeight': flightHeight,
      'flightDirection': flightDirection,
      'habitats': _enumListToNames(habitats),
      'detectionModes': _enumListToNames(detectionModes),
      'reproductiveStatus': _speciesReproductiveStatusToCode(reproductiveStatus),
      'sex': _enumValueToName(sex),
      'activities': _enumListToNames(activities),
      'pois': pois.map((poi) => poi.toJson()).toList(),
    };
  }

  /// Creates a [Species] instance from a JSON map, including nested [Poi]s.
  factory Species.fromJson(Map<String, dynamic> json) {
    return Species(
      id: json['id'],
      inventoryId: json['inventoryId'],
      name: json['name'],
      isOutOfInventory: json['isOutOfInventory'] == 1,
      isDoubtful: json['isDoubtful'] == 1,
      count: json['count'],
      notes: json['notes'],
      sampleTime: json['sampleTime'] != null ? DateTime.parse(json['sampleTime']) : null,
      distance: json['distance'],
      flightHeight: json['flightHeight'],
      flightDirection: json['flightDirection'],
      habitats: _enumListFromDynamic(SpeciesHabitat.values, json['habitats']),
      detectionModes: _enumListFromDynamic(SpeciesDetectionMode.values, json['detectionModes']),
      reproductiveStatus: _speciesReproductiveStatusFromDynamic(json['reproductiveStatus']),
      sex: _enumFromDynamic(SpeciesSex.values, json['sex']),
      activities: _speciesActivityListFromDynamic(json['activities']),
      pois: (json['pois'] as List).map((item) => Poi.fromJson(item)).toList(),
    );
  }

  @override
  String toString() {
    return 'Species{'
        'id: $id, '
        'inventoryId: $inventoryId, '
        'name: $name, '
        'isOutOfInventory: $isOutOfInventory, '
        'isDoubtful: $isDoubtful, '
        'count: $count, '
        'sampleTime: $sampleTime, '
        'distance: $distance, '
        'flightHeight: $flightHeight, '
        'flightDirection: $flightDirection, '
        'habitats: $habitats, '
        'detectionModes: $detectionModes, '
        'reproductiveStatus: $reproductiveStatus, '
        'sex: $sex, '
        'activities: $activities, '
        'notes: $notes}';
  }
}

/// Represents a vegetation sample collected during an inventory.
class Vegetation {
  late int? id;
  final String inventoryId;
  final DateTime? sampleTime;
  double? longitude;
  double? latitude;
  int? herbsProportion;
  DistributionType? herbsDistribution = DistributionType.disNone;
  int? herbsHeight;
  int? shrubsProportion;
  DistributionType? shrubsDistribution = DistributionType.disNone;
  int? shrubsHeight;
  int? treesProportion;
  DistributionType? treesDistribution = DistributionType.disNone;
  int? treesHeight;
  String? notes;

  Vegetation({
    this.id,
    required this.inventoryId,
    required this.sampleTime,
    this.longitude,
    this.latitude,
    this.herbsProportion,
    this.herbsDistribution,
    this.herbsHeight,
    this.shrubsProportion,
    this.shrubsDistribution,
    this.shrubsHeight,
    this.treesProportion,
    this.treesDistribution,
    this.treesHeight,
    this.notes,
  });

  /// Creates a [Vegetation] instance from a SQLite row [map].
  factory Vegetation.fromMap(Map<String, dynamic> map) {
    return Vegetation(
      id: map['id'],
      inventoryId: map['inventoryId'],
      sampleTime: map['sampleTime'] != null ? DateTime.parse(map['sampleTime']) : null,
      longitude: map['longitude'],
      latitude: map['latitude'],
      herbsProportion: map['herbsProportion'],
      herbsDistribution: DistributionType.values[map['herbsDistribution']],
      herbsHeight: map['herbsHeight'],
      shrubsProportion: map['shrubsProportion'],
      shrubsDistribution: DistributionType.values[map['shrubsDistribution']],
      shrubsHeight: map['shrubsHeight'],
      treesProportion: map['treesProportion'],
      treesDistribution: DistributionType.values[map['treesDistribution']],
      treesHeight: map['treesHeight'],
      notes: map['notes'],
    );
  }

  /// Returns a copy of this [Vegetation] with the specified fields replaced.
  Vegetation copyWith({
    int? id,
    String? inventoryId,
    DateTime? sampleTime,
    double? longitude,
    double? latitude,
    int? herbsProportion,
    DistributionType? herbsDistribution,
    int? herbsHeight,
    int? shrubsProportion,
    DistributionType? shrubsDistribution,
    int? shrubsHeight,
    int? treesProportion,
    DistributionType? treesDistribution,
    int? treesHeight,
    String? notes,
  }) {
    return Vegetation(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      sampleTime: sampleTime ?? this.sampleTime,
      longitude: longitude ?? this.longitude,
      latitude: latitude ?? this.latitude,
      herbsProportion: herbsProportion ?? this.herbsProportion,
      herbsDistribution: herbsDistribution ?? this.herbsDistribution,
      herbsHeight: herbsHeight ?? this.herbsHeight,
      shrubsProportion: shrubsProportion ?? this.shrubsProportion,
      shrubsDistribution: shrubsDistribution ?? this.shrubsDistribution,
      shrubsHeight: shrubsHeight ?? this.shrubsHeight,
      treesProportion: treesProportion ?? this.treesProportion,
      treesDistribution: treesDistribution ?? this.treesDistribution,
      treesHeight: treesHeight ?? this.treesHeight,
      notes: notes ?? this.notes,
    );
  }

  /// Converts this [Vegetation] to a SQLite-compatible map, using [inventoryId]
  /// as the foreign key value.
  Map<String, dynamic> toMap(String inventoryId) {
    return {
      'id': id,
      'inventoryId': inventoryId,
      'sampleTime': sampleTime?.toIso8601String(),
      'longitude': longitude,
      'latitude': latitude,
      'herbsProportion': herbsProportion,
      'herbsDistribution': herbsDistribution?.index,
      'herbsHeight': herbsHeight,
      'shrubsProportion': shrubsProportion,
      'shrubsDistribution': shrubsDistribution?.index,
      'shrubsHeight': shrubsHeight,
      'treesProportion': treesProportion,
      'treesDistribution': treesDistribution?.index,
      'treesHeight': treesHeight,
      'notes': notes,
    };
  }

  /// Converts this [Vegetation] to a JSON-compatible map for export.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inventoryId': inventoryId,
      'sampleTime': sampleTime?.toIso8601String(),
      'longitude': longitude,
      'latitude': latitude,
      'herbsProportion': herbsProportion,
      'herbsDistribution': herbsDistribution?.index,
      'herbsHeight': herbsHeight,
      'shrubsProportion': shrubsProportion,
      'shrubsDistribution': shrubsDistribution?.index,
      'shrubsHeight': shrubsHeight,
      'treesProportion': treesProportion,
      'treesDistribution': treesDistribution?.index,
      'treesHeight': treesHeight,
      'notes': notes,
    };
  }

  /// Creates a [Vegetation] instance from a JSON map.
  factory Vegetation.fromJson(Map<String, dynamic> json) {
    return Vegetation(
      id: json['id'],
      inventoryId: json['inventoryId'],
      sampleTime: json['sampleTime'] != null ? DateTime.parse(json['sampleTime']) : null,
      longitude: json['longitude'],
      latitude: json['latitude'],
      herbsProportion: json['herbsProportion'],
      herbsDistribution:
          json['herbsDistribution'] != null
              ? DistributionType.values[json['herbsDistribution']]
              : DistributionType.disNone,
      herbsHeight: json['herbsHeight'],
      shrubsProportion: json['shrubsProportion'],
      shrubsDistribution:
          json['shrubsDistribution'] != null
              ? DistributionType.values[json['shrubsDistribution']]
              : DistributionType.disNone,
      shrubsHeight: json['shrubsHeight'],
      treesProportion: json['treesProportion'],
      treesDistribution:
          json['treesDistribution'] != null
              ? DistributionType.values[json['treesDistribution']]
              : DistributionType.disNone,
      treesHeight: json['treesHeight'],
      notes: json['notes'],
    );
  }

  @override
  String toString() {
    return 'Vegetation{'
        'id: $id, '
        'inventoryId: $inventoryId, '
        'sampleTime: $sampleTime, '
        'longitude: $longitude, '
        'latitude: $latitude, '
        'herbsProportion: $herbsProportion, '
        'herbsDistribution: $herbsDistribution, '
        'herbsHeight: $herbsHeight, '
        'shrubsProportion: $shrubsProportion, '
        'shrubsDistribution: $shrubsDistribution, '
        'shrubsHeight: $shrubsHeight, '
        'treesProportion: $treesProportion, '
        'treesDistribution: $treesDistribution, '
        'treesHeight: $treesHeight, '
        'notes: $notes}';
  }
}

/// Represents a weather sample collected during an inventory.
class Weather {
  late int? id;
  final String inventoryId;
  final DateTime? sampleTime;
  int? cloudCover;
  PrecipitationType? precipitation = PrecipitationType.preNone;
  double? temperature;
  int? windSpeed;
  String? windDirection;
  double? atmosphericPressure;
  double? relativeHumidity;

  Weather({
    this.id,
    required this.inventoryId,
    required this.sampleTime,
    this.cloudCover,
    this.precipitation,
    this.temperature,
    this.windSpeed,
    this.windDirection,
    this.atmosphericPressure,
    this.relativeHumidity,
  });

  /// Creates a [Weather] instance from a SQLite row [map].
  factory Weather.fromMap(Map<String, dynamic> map) {
    return Weather(
      id: map['id'],
      inventoryId: map['inventoryId'],
      sampleTime: map['sampleTime'] != null ? DateTime.parse(map['sampleTime']) : null,
      cloudCover: map['cloudCover'],
      precipitation: PrecipitationType.values[map['precipitation']],
      temperature: map['temperature'],
      windSpeed: map['windSpeed'],
      windDirection: map['windDirection'],
      atmosphericPressure: map['atmosphericPressure'],
      relativeHumidity: map['relativeHumidity'],
    );
  }

  /// Returns a copy of this [Weather] with the specified fields replaced.
  Weather copyWith({
    int? id,
    String? inventoryId,
    DateTime? sampleTime,
    int? cloudCover,
    PrecipitationType? precipitation,
    double? temperature,
    int? windSpeed,
    String? windDirection,
    double? atmosphericPressure,
    double? relativeHumidity,
  }) {
    return Weather(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      sampleTime: sampleTime ?? this.sampleTime,
      cloudCover: cloudCover ?? this.cloudCover,
      precipitation: precipitation ?? this.precipitation,
      temperature: temperature ?? this.temperature,
      windSpeed: windSpeed ?? this.windSpeed,
      windDirection: windDirection ?? this.windDirection,
      atmosphericPressure: atmosphericPressure ?? this.atmosphericPressure,
      relativeHumidity: relativeHumidity ?? this.relativeHumidity,
    );
  }

  /// Converts this [Weather] to a SQLite-compatible map, using [inventoryId]
  /// as the foreign key value.
  Map<String, dynamic> toMap(String inventoryId) {
    return {
      'id': id,
      'inventoryId': inventoryId,
      'sampleTime': sampleTime?.toIso8601String(),
      'cloudCover': cloudCover,
      'precipitation': precipitation?.index,
      'temperature': temperature,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'atmosphericPressure': atmosphericPressure,
      'relativeHumidity': relativeHumidity,
    };
  }

  /// Converts this [Weather] to a JSON-compatible map for export.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inventoryId': inventoryId,
      'sampleTime': sampleTime?.toIso8601String(),
      'cloudCover': cloudCover,
      'precipitation': precipitation?.index,
      'temperature': temperature,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'atmosphericPressure': atmosphericPressure,
      'relativeHumidity': relativeHumidity,
    };
  }

  /// Creates a [Weather] instance from a JSON map.
  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      id: json['id'],
      inventoryId: json['inventoryId'],
      sampleTime: DateTime.parse(json['sampleTime']),
      cloudCover: json['cloudCover'],
      precipitation:
          json['precipitation'] != null ? PrecipitationType.values[json['precipitation']] : PrecipitationType.preNone,
      temperature: json['temperature'],
      windSpeed: json['windSpeed'],
      windDirection: json['windDirection'],
      atmosphericPressure: json['atmosphericPressure'],
      relativeHumidity: json['relativeHumidity'],
    );
  }

  @override
  String toString() {
    return 'Weather{ '
        'id: $id, '
        'inventoryId: $inventoryId, '
        'sampleTime: $sampleTime, '
        'cloudCover: $cloudCover, '
        'precipitation: $precipitation, '
        'temperature: $temperature, '
        'windSpeed: $windSpeed, '
        'windDirection: $windDirection, '
        'atmosphericPressure: $atmosphericPressure, '
        'relativeHumidity: $relativeHumidity }';
  }
}

/// Represents a single pause interval recorded during an [Inventory].
///
/// When [endTime] is `null`, the pause is currently open (ongoing).
class InventoryPause {
  int? id;
  String inventoryId;
  DateTime startTime;
  DateTime? endTime;

  /// Creates an [InventoryPause] record.
  InventoryPause({
    this.id,
    required this.inventoryId,
    required this.startTime,
    this.endTime,
  });

  /// Returns `true` while this pause has not yet been closed.
  bool get isOpen => endTime == null;

  /// Returns the duration of this pause in seconds up to [endTime]
  /// (or [referenceNow] when the pause is still open).
  double durationInSeconds({DateTime? referenceNow}) {
    final effectiveEnd = endTime ?? referenceNow ?? DateTime.now();
    final diffMs = effectiveEnd.difference(startTime).inMilliseconds;
    return diffMs <= 0 ? 0.0 : diffMs / 1000.0;
  }

  /// Creates an [InventoryPause] from a SQLite row map.
  InventoryPause.fromMap(Map<String, dynamic> map)
    : id = map['id'] as int?,
      inventoryId = map['inventoryId'] as String,
      startTime = DateTime.parse(map['startTime'] as String),
      endTime = map['endTime'] != null ? DateTime.parse(map['endTime'] as String) : null;

  /// Converts this pause to a SQLite-compatible map.
  Map<String, dynamic> toMap([String? parentInventoryId]) {
    return {
      if (id != null) 'id': id,
      'inventoryId': parentInventoryId ?? inventoryId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }

  /// Creates an [InventoryPause] from a JSON map.
  factory InventoryPause.fromJson(
    Map<String, dynamic> json, {
    String? fallbackInventoryId,
  }) {
    return InventoryPause(
      id: json['id'] as int?,
      inventoryId: (json['inventoryId'] as String?) ?? fallbackInventoryId ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime'] as String) : null,
    );
  }

  /// Converts this pause to a JSON-compatible map for export.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inventoryId': inventoryId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }

  /// Returns a copy of this pause with the given fields replaced.
  InventoryPause copyWith({
    int? id,
    String? inventoryId,
    DateTime? startTime,
    DateTime? endTime,
    bool clearEndTime = false,
  }) {
    return InventoryPause(
      id: id ?? this.id,
      inventoryId: inventoryId ?? this.inventoryId,
      startTime: startTime ?? this.startTime,
      endTime: clearEndTime ? null : (endTime ?? this.endTime),
    );
  }

  @override
  String toString() {
    return 'InventoryPause{ '
        'id: $id, '
        'inventoryId: $inventoryId, '
        'startTime: $startTime, '
        'endTime: $endTime }';
  }
}

/// Represents an inventory together with its timing state and child records.
class Inventory with ChangeNotifier {
  String id;
  final InventoryType type;
  int duration;
  int maxSpecies;
  bool isPaused;
  bool isFinished;
  double elapsedTime;
  DateTime? startTime;
  DateTime? endTime;
  double? startLongitude;
  double? startLatitude;
  double? endLongitude;
  double? endLatitude;
  String? localityName;
  int totalObservers;
  String? observer;
  String? notes;
  bool isDiscarded;
  TransportMode transportMode;
  List<Species> speciesList;
  int speciesCount = 0; // Cached count of all species records
  int speciesWithinCount = 0; // Cached count of species inside sample
  int speciesOutOfInventoryCount = 0; // Cached count of species outside sample
  int individualsCount = 0; // Cached count of all individuals across species
  int individualsWithinCount = 0; // Cached count of individuals inside sample
  int individualsOutOfInventoryCount = 0; // Cached count of individuals outside sample
  List<Vegetation> vegetationList;
  List<Weather> weatherList;
  List<InventoryPause> pausesList;
  StreamSubscription<void>? _timer;
  final ValueNotifier<double> _elapsedTimeNotifier = ValueNotifier<double>(0);

  /// Emits the current elapsed time for listeners interested in timer updates.
  ValueNotifier<double> get elapsedTimeNotifier => _elapsedTimeNotifier;
  final ValueNotifier<bool> _isFinishedNotifier = ValueNotifier<bool>(false);

  /// Emits whether the inventory is currently finished.
  ValueNotifier<bool> get isFinishedNotifier => _isFinishedNotifier;

  bool get isStationary => type == InventoryType.invPointCount || type == InventoryType.invPointDetection;

  /// Returns true if both start latitude and start longitude are present and non-zero.
  bool get hasValidStartCoordinates =>
      startLatitude != null && startLatitude != 0 && startLongitude != null && startLongitude != 0;

  /// Returns true if both end latitude and end longitude are present and non-zero.
  bool get hasValidEndCoordinates =>
      endLatitude != null && endLatitude != 0 && endLongitude != null && endLongitude != 0;

  /// Returns true if start coordinates are missing/blank, or if finished and end coordinates are missing/blank.
  bool get hasMissingCoordinates =>
      !hasValidStartCoordinates || (isFinished && !isStationary && !hasValidEndCoordinates);
  bool _autoFinished = false;

  /// Returns whether the inventory was finished automatically by a rule.
  bool isAutoFinished() => _autoFinished;
  int currentInterval = 1;
  final ValueNotifier<int> _currentIntervalNotifier = ValueNotifier<int>(1);

  /// Emits the currently active interval number.
  ValueNotifier<int> get currentIntervalNotifier => _currentIntervalNotifier;
  int intervalsWithoutNewSpecies = 0;
  final ValueNotifier<int> _intervalWithoutSpeciesNotifier = ValueNotifier<int>(0);

  /// Emits the number of consecutive intervals without new species.
  ValueNotifier<int> get intervalWithoutSpeciesNotifier => _intervalWithoutSpeciesNotifier;
  int currentIntervalSpeciesCount = 0;
  double totalPausedTimeInSeconds = 0;
  DateTime? pauseStartTime;

  /// Creates an inventory model with optional preloaded child collections.
  Inventory({
    required this.id,
    required this.type,
    required this.duration,
    this.maxSpecies = 0,
    this.isPaused = false,
    this.isFinished = false,
    this.elapsedTime = 0,
    this.startTime,
    this.endTime,
    this.startLongitude,
    this.startLatitude,
    this.endLongitude,
    this.endLatitude,
    this.localityName,
    this.totalObservers = 1,
    this.observer,
    this.notes,
    this.isDiscarded = false,
    TransportMode? transportMode,
    this.speciesList = const [],
    this.speciesCount = 0,
    this.speciesWithinCount = 0,
    this.speciesOutOfInventoryCount = 0,
    this.individualsCount = 0,
    this.individualsWithinCount = 0,
    this.individualsOutOfInventoryCount = 0,
    this.vegetationList = const [],
    this.weatherList = const [],
    List<InventoryPause> pausesList = const [],
    this.currentInterval = 1,
    this.intervalsWithoutNewSpecies = 0,
    this.currentIntervalSpeciesCount = 0,
    this.totalPausedTimeInSeconds = 0,
    this.pauseStartTime,
  }) : pausesList = List<InventoryPause>.from(pausesList),
       transportMode =
           transportMode ??
           ((type == InventoryType.invPointCount || type == InventoryType.invPointDetection)
               ? TransportMode.tmodeNotApplicable
               : TransportMode.tmodeWalking) {
    if (speciesList.isNotEmpty && speciesCount == 0) {
      speciesCount = speciesList.length;
      speciesOutOfInventoryCount = speciesList.where((s) => s.isOutOfInventory).length;
      speciesWithinCount = speciesCount - speciesOutOfInventoryCount;
    }
    if (speciesList.isNotEmpty && individualsCount == 0) {
      individualsCount = speciesList.fold<int>(0, (sum, s) => sum + s.count);
      individualsOutOfInventoryCount =
          speciesList.where((s) => s.isOutOfInventory).fold<int>(0, (sum, s) => sum + s.count);
      individualsWithinCount = individualsCount - individualsOutOfInventoryCount;
    }
    if (duration == 0) {
      elapsedTime = 0;
    }
  }

  /// Creates an [Inventory] from a SQLite row plus already loaded child lists.
  Inventory.fromMap(
    Map<String, dynamic> map,
    List<Species> speciesList,
    List<Vegetation> vegetationList,
    List<Weather> weatherList, {
    List<InventoryPause> pausesList = const [],
    int speciesCount = 0,
    int speciesWithinCount = 0,
    int speciesOutOfInventoryCount = 0,
    this.individualsCount = 0,
    this.individualsWithinCount = 0,
    this.individualsOutOfInventoryCount = 0,
  }) : id = map['id'],
       type = InventoryType.values[map['type']],
       duration = map['duration'],
       maxSpecies = map['maxSpecies'],
       isPaused = map['isPaused'] == 1,
       isFinished = map['isFinished'] == 1,
       elapsedTime = (map['elapsedTime'] as num?)?.toDouble() ?? 0.0,
       startTime = map['startTime'] != null ? DateTime.parse(map['startTime']) : null,
       endTime = map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
       startLongitude = map['startLongitude'] ?? 0,
       startLatitude = map['startLatitude'] ?? 0,
       endLongitude = map['endLongitude'] ?? 0,
       endLatitude = map['endLatitude'] ?? 0,
       localityName = map['localityName'],
       totalObservers = map['totalObservers'] ?? 1,
       observer = map['observer'],
       notes = map['notes'],
       isDiscarded = map['isDiscarded'] == 1,
       transportMode =
           map['transportMode'] != null
               ? TransportMode.values[map['transportMode']]
               : ((InventoryType.values[map['type']] == InventoryType.invPointCount ||
                       InventoryType.values[map['type']] == InventoryType.invPointDetection)
                   ? TransportMode.tmodeNotApplicable
                   : TransportMode.tmodeWalking),
       currentInterval = map['currentInterval'] ?? 1,
       intervalsWithoutNewSpecies = map['intervalsWithoutNewSpecies'] ?? 0,
       currentIntervalSpeciesCount = map['currentIntervalSpeciesCount'] ?? 0,
       totalPausedTimeInSeconds = (map['totalPausedTimeInSeconds'] as num?)?.toDouble() ?? 0.0,
       pauseStartTime = map['pauseStartTime'] != null ? DateTime.parse(map['pauseStartTime']) : null,
       speciesList = speciesList,
       speciesCount = speciesCount,
       speciesWithinCount = speciesWithinCount,
       speciesOutOfInventoryCount = speciesOutOfInventoryCount,
       vegetationList = vegetationList,
       weatherList = weatherList,
       pausesList = List<InventoryPause>.from(pausesList) {
    if (this.speciesCount == 0 && speciesList.isNotEmpty) {
      this.speciesCount = speciesList.length;
    }
    if (this.speciesOutOfInventoryCount == 0 && speciesList.isNotEmpty) {
      this.speciesOutOfInventoryCount = speciesList.where((s) => s.isOutOfInventory).length;
    }
    if (this.speciesWithinCount == 0 && this.speciesCount > 0) {
      this.speciesWithinCount = this.speciesCount - this.speciesOutOfInventoryCount;
    }
    if (this.individualsCount == 0 && speciesList.isNotEmpty) {
      this.individualsCount = speciesList.fold<int>(0, (sum, s) => sum + s.count);
    }
    if (this.individualsOutOfInventoryCount == 0 && speciesList.isNotEmpty) {
      this.individualsOutOfInventoryCount =
          speciesList.where((s) => s.isOutOfInventory).fold<int>(0, (sum, s) => sum + s.count);
    }
    if (this.individualsWithinCount == 0 && this.individualsCount > 0) {
      this.individualsWithinCount = this.individualsCount - this.individualsOutOfInventoryCount;
    }
  }

  /// Returns a copy of this inventory with the provided fields replaced.
  Inventory copyWith({
    String? id,
    InventoryType? type,
    int? duration,
    int? maxSpecies,
    bool? isPaused,
    bool? isFinished,
    double? elapsedTime,
    DateTime? startTime,
    DateTime? endTime,
    double? startLongitude,
    double? startLatitude,
    double? endLongitude,
    double? endLatitude,
    int? currentInterval,
    int? intervalsWithoutNewSpecies,
    int? currentIntervalSpeciesCount,
    double? totalPausedTimeInSeconds,
    DateTime? pauseStartTime,
    String? localityName,
    int? totalObservers,
    String? observer,
    String? notes,
    bool? isDiscarded,
    TransportMode? transportMode,
    List<Species>? speciesList,
    int? speciesCount,
    int? speciesWithinCount,
    int? speciesOutOfInventoryCount,
    int? individualsCount,
    int? individualsWithinCount,
    int? individualsOutOfInventoryCount,
    List<Vegetation>? vegetationList,
    List<Weather>? weatherList,
    List<InventoryPause>? pausesList,
  }) {
    return Inventory(
      id: id ?? this.id,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      maxSpecies: maxSpecies ?? this.maxSpecies,
      isPaused: isPaused ?? this.isPaused,
      isFinished: isFinished ?? this.isFinished,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startLongitude: startLongitude ?? this.startLongitude,
      startLatitude: startLatitude ?? this.startLatitude,
      endLongitude: endLongitude ?? this.endLongitude,
      endLatitude: endLatitude ?? this.endLatitude,
      currentInterval: currentInterval ?? this.currentInterval,
      intervalsWithoutNewSpecies: intervalsWithoutNewSpecies ?? this.intervalsWithoutNewSpecies,
      currentIntervalSpeciesCount: currentIntervalSpeciesCount ?? this.currentIntervalSpeciesCount,
      totalPausedTimeInSeconds: totalPausedTimeInSeconds ?? this.totalPausedTimeInSeconds,
      pauseStartTime: pauseStartTime ?? this.pauseStartTime,
      localityName: localityName ?? this.localityName,
      totalObservers: totalObservers ?? this.totalObservers,
      observer: observer ?? this.observer,
      notes: notes ?? this.notes,
      isDiscarded: isDiscarded ?? this.isDiscarded,
      transportMode: transportMode ?? this.transportMode,
      speciesList: speciesList ?? this.speciesList,
      speciesCount: speciesCount ?? this.speciesCount,
      speciesWithinCount: speciesWithinCount ?? this.speciesWithinCount,
      speciesOutOfInventoryCount: speciesOutOfInventoryCount ?? this.speciesOutOfInventoryCount,
      individualsCount: individualsCount ?? this.individualsCount,
      individualsWithinCount: individualsWithinCount ?? this.individualsWithinCount,
      individualsOutOfInventoryCount: individualsOutOfInventoryCount ?? this.individualsOutOfInventoryCount,
      vegetationList: vegetationList ?? this.vegetationList,
      weatherList: weatherList ?? this.weatherList,
      pausesList: pausesList ?? this.pausesList,
    );
  }

  /// Converts this [Inventory] to a SQLite-compatible map. Sub-lists
  /// ([speciesList], [vegetationList], [weatherList]) are NOT included; they
  /// are persisted separately by their own DAOs.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'duration': duration,
      'maxSpecies': maxSpecies,
      'isPaused': isPaused ? 1 : 0,
      'isFinished': isFinished ? 1 : 0,
      'elapsedTime': elapsedTime,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'startLongitude': startLongitude,
      'startLatitude': startLatitude,
      'endLongitude': endLongitude,
      'endLatitude': endLatitude,
      'currentInterval': currentInterval,
      'intervalsWithoutNewSpecies': intervalsWithoutNewSpecies,
      'currentIntervalSpeciesCount': currentIntervalSpeciesCount,
      'totalPausedTimeInSeconds': totalPausedTimeInSeconds,
      'pauseStartTime': pauseStartTime?.toIso8601String(),
      'localityName': localityName,
      'totalObservers': totalObservers,
      'observer': observer,
      'notes': notes,
      'isDiscarded': isDiscarded ? 1 : 0,
      'transportMode': transportMode.index,
    };
  }

  @override
  String toString() {
    return 'Inventory{'
        'id: $id, '
        'type: $type.index, '
        'transportMode: $transportMode.index, '
        'duration: $duration, '
        'maxSpecies: $maxSpecies, '
        'isPaused: $isPaused, '
        'isFinished: $isFinished, '
        'elapsedTime: $elapsedTime, '
        'startTime: $startTime, '
        'endTime: $endTime, '
        'startLongitude: $startLongitude, '
        'startLatitude: $startLatitude, '
        'endLongitude: $endLongitude, '
        'endLatitude: $endLatitude, '
        'currentInterval: $currentInterval, '
        'intervalsWithoutNewSpecies: $intervalsWithoutNewSpecies, '
        'currentIntervalSpeciesCount: $currentIntervalSpeciesCount, '
        'totalPausedTimeInSeconds: $totalPausedTimeInSeconds, '
        'pauseStartTime: $pauseStartTime, '
        'localityName: $localityName, '
        'totalObservers: $totalObservers, '
        'observer: $observer, '
        'notes: $notes, '
        'isDiscarded: $isDiscarded }';
  }

  /// Converts this [Inventory] to a JSON-compatible map for export, including
  /// the nested [speciesList], [vegetationList], and [weatherList].
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'duration': duration,
      'maxSpecies': maxSpecies,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'startLongitude': startLongitude,
      'startLatitude': startLatitude,
      'endLongitude': endLongitude,
      'endLatitude': endLatitude,
      'localityName': localityName,
      'totalObservers': totalObservers,
      'observer': observer,
      'notes': notes,
      'isDiscarded': isDiscarded,
      'transportMode': transportMode.index,
      'currentInterval': currentInterval,
      'intervalsWithoutNewSpecies': intervalsWithoutNewSpecies,
      'currentIntervalSpeciesCount': currentIntervalSpeciesCount,
      'totalPausedTimeInSeconds': totalPausedTimeInSeconds,
      'pauseStartTime': pauseStartTime?.toIso8601String(),
      'speciesList': speciesList.map((species) => species.toJson()).toList(),
      'vegetationList': vegetationList.map((vegetation) => vegetation.toJson()).toList(),
      'weatherList': weatherList.map((weather) => weather.toJson()).toList(),
      'pausesList': pausesList.map((pause) => pause.toJson()).toList(),
    };
  }

  /// Creates an [Inventory] instance from a JSON map, including nested
  /// [Species], [Vegetation], [Weather], and [InventoryPause] lists.
  factory Inventory.fromJson(Map<String, dynamic> json) {
    final inventoryId = json['id'] as String;
    final parsedPauses = (json['pausesList'] as List?)
            ?.map((item) => InventoryPause.fromJson(item as Map<String, dynamic>, fallbackInventoryId: inventoryId))
            .toList() ??
        const <InventoryPause>[];
    final rawTotalPaused = (json['totalPausedTimeInSeconds'] as num?)?.toDouble() ?? 0.0;

    return Inventory(
      id: inventoryId,
      type: InventoryType.values[json['type']],
      duration: json['duration'],
      maxSpecies: json['maxSpecies'],
      startTime: json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      startLongitude: json['startLongitude'] ?? 0,
      startLatitude: json['startLatitude'] ?? 0,
      endLongitude: json['endLongitude'] ?? 0,
      endLatitude: json['endLatitude'] ?? 0,
      localityName: json['localityName'],
      totalObservers: json['totalObservers'] ?? 1,
      observer: json['observer'],
      notes: json['notes'],
      isDiscarded: json['isDiscarded'] ?? false,
      transportMode:
          json['transportMode'] != null
              ? TransportMode.values[json['transportMode']]
              : ((InventoryType.values[json['type']] == InventoryType.invPointCount ||
                      json['type'] == InventoryType.invPointDetection.index)
                  ? TransportMode.tmodeNotApplicable
                  : TransportMode.tmodeWalking),
      currentInterval: json['currentInterval'] ?? 1,
      intervalsWithoutNewSpecies: json['intervalsWithoutNewSpecies'] ?? 0,
      currentIntervalSpeciesCount: json['currentIntervalSpeciesCount'] ?? 0,
      totalPausedTimeInSeconds: rawTotalPaused,
      pauseStartTime: json['pauseStartTime'] != null ? DateTime.parse(json['pauseStartTime']) : null,
      speciesList: (json['speciesList'] as List).map((item) => Species.fromJson(item)).toList(),
      vegetationList: (json['vegetationList'] as List).map((item) => Vegetation.fromJson(item)).toList(),
      weatherList: (json['weatherList'] as List).map((item) => Weather.fromJson(item)).toList(),
      pausesList: parsedPauses,
    );
  }

  /// Updates [elapsedTime] and notifies all listeners and [ValueNotifier]s.
  void updateElapsedTime(double newElapsedTime) {
    elapsedTime = newElapsedTime;
    elapsedTimeNotifier.value = elapsedTime;
    elapsedTimeNotifier.notifyListeners();
    notifyListeners();
  }

  /// Updates [currentInterval] and notifies all listeners and [ValueNotifier]s.
  void updateCurrentInterval(int newInterval) {
    currentInterval = newInterval;
    currentIntervalNotifier.value = currentInterval;
    currentIntervalNotifier.notifyListeners();
    notifyListeners();
  }

  /// Updates [intervalsWithoutNewSpecies] and notifies all listeners and
  /// [ValueNotifier]s.
  void updateIntervalsWithoutNewSpecies(int newInterval) {
    intervalsWithoutNewSpecies = newInterval;
    intervalWithoutSpeciesNotifier.value = intervalsWithoutNewSpecies;
    intervalWithoutSpeciesNotifier.notifyListeners();
    notifyListeners();
  }

  /// Updates [isFinished] and notifies all listeners and [ValueNotifier]s.
  ///
  /// When [newIsFinished] is `false`, also resets the internal auto-finish flag.
  void updateIsFinished(bool newIsFinished) {
    isFinished = newIsFinished;
    if (newIsFinished == false) {
      _autoFinished = false;
    }
    isFinishedNotifier.value = isFinished;
    isFinishedNotifier.notifyListeners();
    notifyListeners();
  }

  /// Applies persisted values from [source] into this in-memory instance.
  ///
  /// This keeps the same object identity (and therefore any active runtime
  /// timer subscription) while refreshing DB-backed fields.
  ///
  /// When [includeCollections] is `true`, nested lists ([speciesList],
  /// [vegetationList], [weatherList], [pausesList]) are also replaced with [source] values.
  /// When [includePauses] is `true`, [pausesList] is synchronized even if other
  /// collections are not loaded (such as during lightweight summary refreshes).
  void applyPersistedState(
    Inventory source, {
    bool includeCollections = false,
    bool includePauses = false,
  }) {
    duration = source.duration;
    maxSpecies = source.maxSpecies;
    isPaused = source.isPaused;
    isFinished = source.isFinished;
    elapsedTime = source.elapsedTime;
    startTime = source.startTime;
    endTime = source.endTime;
    startLongitude = source.startLongitude;
    startLatitude = source.startLatitude;
    endLongitude = source.endLongitude;
    endLatitude = source.endLatitude;
    localityName = source.localityName;
    totalObservers = source.totalObservers;
    observer = source.observer;
    notes = source.notes;
    isDiscarded = source.isDiscarded;
    transportMode = source.transportMode;
    currentInterval = source.currentInterval;
    intervalsWithoutNewSpecies = source.intervalsWithoutNewSpecies;
    currentIntervalSpeciesCount = source.currentIntervalSpeciesCount;
    totalPausedTimeInSeconds = source.totalPausedTimeInSeconds;
    pauseStartTime = source.pauseStartTime;
    speciesCount = source.speciesCount;
    speciesWithinCount = source.speciesWithinCount;
    speciesOutOfInventoryCount = source.speciesOutOfInventoryCount;
    individualsCount = source.individualsCount;
    individualsWithinCount = source.individualsWithinCount;
    individualsOutOfInventoryCount = source.individualsOutOfInventoryCount;

    if (includeCollections) {
      speciesList = source.speciesList;
      vegetationList = source.vegetationList;
      weatherList = source.weatherList;
      pausesList = List<InventoryPause>.from(source.pausesList);
    } else if (includePauses) {
      pausesList = List<InventoryPause>.from(source.pausesList);
    }

    _elapsedTimeNotifier.value = elapsedTime;
    _currentIntervalNotifier.value = currentInterval;
    _intervalWithoutSpeciesNotifier.value = intervalsWithoutNewSpecies;
    _isFinishedNotifier.value = isFinished;
  }

  /// Returns the currently open pause (`endTime == null`), if any.
  InventoryPause? get activePause {
    for (int i = pausesList.length - 1; i >= 0; i--) {
      if (pausesList[i].isOpen) {
        return pausesList[i];
      }
    }
    return null;
  }

  /// Synchronizes summary pause fields ([isPaused], [pauseStartTime], and
  /// [totalPausedTimeInSeconds]) from [pausesList].
  void syncPauseSummary({DateTime? now}) {
    if (pausesList.isEmpty) {
      if (!isPaused) {
        pauseStartTime = null;
      }
      return;
    }

    final open = activePause;
    isPaused = open != null;
    pauseStartTime = open?.startTime;

    // When paused, persist closed pause duration up to the pause start so
    // totalPausedTimeInSeconds matches completed pauses until resumed/stopped.
    final referenceTime = open != null
        ? open.startTime
        : (isFinished ? (endTime ?? now ?? DateTime.now()) : (now ?? DateTime.now()));
    totalPausedTimeInSeconds = InventoryTimingCalculator.totalPausedSeconds(
      this,
      now: referenceTime,
    );
  }

  /// Recomputes elapsed time, interval counters, and total paused duration
  /// deterministically using [InventoryTimingCalculator] and updates notifiers.
  InventoryTimingSnapshot recalculateTimingState({
    DateTime? now,
    List<Species>? speciesList,
    DateTime? lastSpeciesTime,
  }) {
    final evaluationNow = now ?? DateTime.now();
    final snapshot = InventoryTimingCalculator.calculateState(
      this,
      now: evaluationNow,
      speciesList: speciesList ?? this.speciesList,
      lastSpeciesTime: lastSpeciesTime,
    );

    elapsedTime = snapshot.elapsedSeconds;
    currentInterval = snapshot.currentInterval;
    intervalsWithoutNewSpecies = snapshot.intervalsWithoutNewSpecies;
    currentIntervalSpeciesCount = snapshot.currentIntervalSpeciesCount;
    if (pausesList.isNotEmpty) {
      final open = activePause;
      final referenceTime = open != null
          ? open.startTime
          : (isFinished ? (endTime ?? evaluationNow) : evaluationNow);
      totalPausedTimeInSeconds = InventoryTimingCalculator.totalPausedSeconds(
        this,
        now: referenceTime,
      );
    }

    _elapsedTimeNotifier.value = elapsedTime;
    _elapsedTimeNotifier.notifyListeners();
    _currentIntervalNotifier.value = currentInterval;
    _currentIntervalNotifier.notifyListeners();
    _intervalWithoutSpeciesNotifier.value = intervalsWithoutNewSpecies;
    _intervalWithoutSpeciesNotifier.notifyListeners();
    notifyListeners();

    return snapshot;
  }

  /// Starts the inventory countdown timer, ticking every 5 seconds.
  ///
  /// Does nothing if [duration] is `0`. On each tick, timing state is
  /// recomputed deterministically from [startTime] and [pausesList] via
  /// [recalculateTimingState] and persisted through [inventoryDao]. For
  /// [InventoryType.invIntervalQualitative] inventories, interval transitions
  /// and the three-intervals-without-new-species auto-finish rule are evaluated.
  /// For [InventoryType.invTimedQualitative] and fixed-duration timed types,
  /// the inventory finishes automatically when `elapsedTime >= duration * 60`.
  /// When finished automatically, [stopTimer] is called and a local notification
  /// is shown.
  Future<void> startTimer(BuildContext context, InventoryDao inventoryDao) async {
    debugPrint(
      'START_TIMER_CALLED for inventory $id. Current state: isFinished=$isFinished, isPaused=$isPaused, duration=$duration',
    );
    // If duration was not defined, do not start the timer
    if (duration == 0) {
      debugPrint('...START_TIMER_ABORTED for $id: duration is 0.');
      updateElapsedTime(0.0);
      return;
    }
    // If duration is defined and the inventory is not finished, start the timer
    if (duration > 0 && !isFinished) {
      _autoFinished = false;
      updateCurrentInterval(currentInterval);

      // Cancel any existing timer before starting a new one
      debugPrint('...Cancelling existing timer for $id before starting new one.');
      _timer?.cancel();
      _timer = null;

      debugPrint('...SUCCESS: Starting new timer for $id with 5-second interval.');
      _timer = Stream<void>.periodic(const Duration(seconds: 5)).listen((_) async {
        // Only process things if inventory is not paused or finished
        if (!isPaused && !isFinished) {
          final now = DateTime.now();

          if (startTime != null) {
            final previousInterval = currentInterval;
            final previousIntervalsWithoutNewSpecies = intervalsWithoutNewSpecies;
            final previousCurrentIntervalSpeciesCount = currentIntervalSpeciesCount;
            final oldElapsedTime = elapsedTime;

            final snapshot = recalculateTimingState(now: now);
            debugPrint(
              'TIMER_TICK for $id: elapsedTime changed from ${oldElapsedTime.toStringAsFixed(2)} to ${elapsedTime.toStringAsFixed(2)}, '
              'currentInterval=$currentInterval, intervalsWithoutNewSpecies=$intervalsWithoutNewSpecies.',
            );

            await inventoryDao.updateInventoryElapsedTime(id, elapsedTime);
            if (type == InventoryType.invIntervalQualitative) {
              if (currentInterval != previousInterval) {
                await inventoryDao.updateInventoryCurrentInterval(id, currentInterval);
              }
              if (intervalsWithoutNewSpecies != previousIntervalsWithoutNewSpecies) {
                await inventoryDao.updateInventoryIntervalsWithoutSpecies(id, intervalsWithoutNewSpecies);
              }
              if (currentIntervalSpeciesCount != previousCurrentIntervalSpeciesCount) {
                await inventoryDao.updateInventoryCurrentIntervalSpeciesCount(id, currentIntervalSpeciesCount);
              }
            }

            if (snapshot.shouldAutoFinish && !isFinished) {
              _autoFinished = true;
              debugPrint('>>> Auto-finish condition met for $id. Calling stopTimer()...');
              await stopTimer(context.mounted ? context : null, inventoryDao);
              await showNotification(flutterLocalNotificationsPlugin);
              debugPrint('stopTimer called automatically: $elapsedTime of ${duration * 60}');
            }
          } else {
            // Fallback when startTime is missing
            updateElapsedTime(elapsedTime + 5);
            await inventoryDao.updateInventoryElapsedTime(id, elapsedTime);
            if (elapsedTime >= duration * 60 && !isFinished) {
              _autoFinished = true;
              await stopTimer(context.mounted ? context : null, inventoryDao);
              await showNotification(flutterLocalNotificationsPlugin);
            }
          }
        }
      });
    }
    notifyListeners();
  }

  /// Pauses the running timer, inserting an open [InventoryPause] interval and
  /// persisting the inventory state via [inventoryDao].
  ///
  /// Does nothing if the inventory is already paused.
  Future<void> pauseTimer(InventoryDao inventoryDao) async {
    if (isPaused) {
      debugPrint('PAUSE IGNORED for $id: Already paused.');
      return;
    }
    debugPrint('PAUSING inventory $id...');
    _timer?.pause();

    final now = DateTime.now();
    final newPause = InventoryPause(
      inventoryId: id,
      startTime: now,
    );
    pausesList.add(newPause);
    isPaused = true;
    pauseStartTime = now;

    recalculateTimingState(now: now);
    debugPrint('...PAUSED inventory $id at $pauseStartTime. Current elapsedTime: $elapsedTime');

    await inventoryDao.insertInventoryPause(newPause);
    await inventoryDao.updateInventory(this);
  }

  /// Resumes a paused timer, closing any open [InventoryPause] interval,
  /// recalculating [totalPausedTimeInSeconds] and elapsed state, and persisting
  /// via [inventoryDao].
  ///
  /// Restarts the timer from scratch (via [startTimer]) if no paused timer
  /// subscription exists. Does nothing if the inventory is not currently paused.
  Future<void> resumeTimer(BuildContext context, InventoryDao inventoryDao) async {
    if (!isPaused) {
      debugPrint('RESUME IGNORED for $id: Not currently paused.');
      return;
    }
    debugPrint('RESUMING inventory $id...');

    final now = DateTime.now();
    final currentOpenPause = activePause;

    if (currentOpenPause != null) {
      // Keep compatibility if pauseStartTime was updated directly before resuming.
      if (pauseStartTime != null && pauseStartTime != currentOpenPause.startTime) {
        currentOpenPause.startTime = pauseStartTime!;
        if (currentOpenPause.id != null) {
          await inventoryDao.updateInventoryPause(currentOpenPause);
        }
      }
      for (final pause in pausesList) {
        if (pause.isOpen) {
          pause.endTime = now;
        }
      }
      await inventoryDao.closeOpenPausesForInventory(id, now);
    } else if (pauseStartTime != null) {
      // Legacy active inventory without rows in `inventory_pauses`.
      if (pausesList.isEmpty && totalPausedTimeInSeconds > 0) {
        final pauseDurationMs = now.difference(pauseStartTime!).inMilliseconds;
        if (pauseDurationMs > 0) {
          totalPausedTimeInSeconds += pauseDurationMs / 1000.0;
        }
      } else {
        final closedPause = InventoryPause(
          inventoryId: id,
          startTime: pauseStartTime!,
          endTime: now,
        );
        pausesList.add(closedPause);
        await inventoryDao.insertInventoryPause(closedPause);
      }
    }

    isPaused = false;
    pauseStartTime = null;
    syncPauseSummary(now: now);
    recalculateTimingState(now: now);

    debugPrint(
      '...RESUMED inventory $id at $now. totalPausedTimeInSeconds=$totalPausedTimeInSeconds, elapsedTime=$elapsedTime',
    );
    await inventoryDao.updateInventory(this);

    if (_timer?.isPaused == true) {
      debugPrint('...Resuming existing timer for $id.');
      _timer?.resume();
    } else if (duration > 0 && !isFinished && context.mounted) {
      debugPrint('...No existing timer found for $id, calling startTimer() to recreate it.');
      await startTimer(context, inventoryDao);
    }
  }

  /// Cancels the running timer subscription, if any.
  void cancelTimer() {
    debugPrint('CANCEL_TIMER for inventory $id');
    _timer?.cancel();
    _timer = null;
  }

  /// Stops the timer, closes any open pause interval, marks the inventory as
  /// finished, records [endTime] (`DateTime.now()`) and end coordinates, and
  /// persists the final state via [inventoryDao].
  ///
  /// Does nothing if the inventory is already finished.
  Future<void> stopTimer(BuildContext? context, InventoryDao inventoryDao) async {
    if (isFinished) {
      debugPrint('STOP_TIMER_IGNORED for $id: Already finished.');
      return;
    }
    debugPrint('STOPPING_TIMER for inventory $id...');

    _timer?.cancel();
    _timer = null;

    final now = DateTime.now();

    // Close any ongoing pause before marking the inventory as finished.
    final currentOpenPause = activePause;
    if (currentOpenPause != null) {
      if (pauseStartTime != null && pauseStartTime != currentOpenPause.startTime) {
        currentOpenPause.startTime = pauseStartTime!;
        if (currentOpenPause.id != null) {
          await inventoryDao.updateInventoryPause(currentOpenPause);
        }
      }
      for (final pause in pausesList) {
        if (pause.isOpen) {
          pause.endTime = now;
        }
      }
      await inventoryDao.closeOpenPausesForInventory(id, now);
    } else if (isPaused && pauseStartTime != null) {
      if (pausesList.isEmpty && totalPausedTimeInSeconds > 0) {
        final pauseDurationMs = now.difference(pauseStartTime!).inMilliseconds;
        if (pauseDurationMs > 0) {
          totalPausedTimeInSeconds += pauseDurationMs / 1000.0;
        }
      } else {
        final closedPause = InventoryPause(
          inventoryId: id,
          startTime: pauseStartTime!,
          endTime: now,
        );
        pausesList.add(closedPause);
        await inventoryDao.insertInventoryPause(closedPause);
      }
    }

    isFinished = true;
    isFinishedNotifier.value = isFinished;
    isPaused = false;
    pauseStartTime = null;
    endTime = now;

    syncPauseSummary(now: now);
    recalculateTimingState(now: now);

    if (context != null && context.mounted) {
      Position? position = await getPosition(context);
      if (position != null) {
        endLatitude = position.latitude;
        endLongitude = position.longitude;
      }
    }

    await inventoryDao.updateInventory(this);
    onInventoryStopped?.call(id);
    notifyListeners();
  }

  /// Shows a local push notification informing the user that this inventory
  /// was finished automatically.
  Future<void> showNotification(FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'studio.cbeier.xolmis',
      'Xolmis',
      channelDescription: 'Xolmis notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      ticker: 'ticker',
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
      id: 0,
      title: 'Inventário Encerrado',
      body: 'O inventário $id foi encerrado automaticamente.',
      notificationDetails: platformChannelSpecifics,
      payload: 'item x',
    );
  }
}
