import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/models/inventory.dart';
import '../data/daos/species_dao.dart';

import 'poi_provider.dart';
import '../providers/inventory_provider.dart';

/// Manages species records grouped by inventory identifier.
class SpeciesProvider with ChangeNotifier {
  final SpeciesDao _speciesDao;
  PoiProvider? _poiProvider;

  SpeciesProvider(this._speciesDao, {PoiProvider? poiProvider}) : _poiProvider = poiProvider;

  /// Sets the [PoiProvider] reference used to synchronize POI caches.
  void setPoiProvider(PoiProvider poiProvider) {
    _poiProvider = poiProvider;
  }

  final Map<String, List<Species>> _speciesMap = {};
  final Map<String, Future<void>> _loadingFutures = {};
  final Set<String> _pendingSpeciesInsertions = {};

  static String _normalizeName(String name) => name.trim().toLowerCase();

  static String _insertionKey(String inventoryId, String speciesName) =>
      '$inventoryId::${_normalizeName(speciesName)}';

  /// Emits the current individual count for the active species record.
  final ValueNotifier<int> individualsCountNotifier = ValueNotifier<int>(0);

  /// Notifies listeners without reloading data.
  void refreshState() {
    notifyListeners();
  }

  /// Returns the inventory identifiers that currently have cached species.
  List<String> getAllInventoryIds() {
    return _speciesMap.keys.toList();
  }

  /// Returns whether species records for [inventoryId] are currently cached.
  bool hasLoadedSpeciesForInventory(String inventoryId) {
    return _speciesMap.containsKey(inventoryId);
  }

  /// Replaces the cached species list for [inventoryId] without querying storage.
  void setSpeciesListForInventory(String inventoryId, List<Species> speciesList) {
    if (inventoryId.isEmpty) {
      return;
    }
    final copiedList = List<Species>.from(speciesList);
    _speciesMap[inventoryId] = copiedList;

    if (_poiProvider != null) {
      for (final species in copiedList) {
        if (species.id != null) {
          _poiProvider!.setPoiListForSpecies(species.id!, species.pois);
        }
      }
    }

    notifyListeners();
  }

  /// Moves cached species records from [oldId] to [newId] after an inventory rename.
  void renameInventoryCache(String oldId, String newId) {
    if (oldId == newId || !_speciesMap.containsKey(oldId)) {
      return;
    }
    final speciesList = _speciesMap.remove(oldId)!;
    _speciesMap[newId] =
        speciesList.map((species) => species.copyWith(inventoryId: newId)).toList();
    notifyListeners();
  }

  /// Removes cached species records associated with [inventoryId].
  void removeInventoryCache(String inventoryId) {
    if (_speciesMap.remove(inventoryId) != null) {
      notifyListeners();
    }
  }

  /// Loads all species records associated with [inventoryId].
  Future<void> loadSpeciesForInventory(String inventoryId) async {
    if (inventoryId.isEmpty) {
      debugPrint('[PROVIDER] !!! Invalid inventoryId: empty or null');
      return;
    }

    late final Future<void> loadFuture;
    loadFuture = () async {
      try {
        final speciesList = await _speciesDao.getSpeciesByInventory(inventoryId, false);
        _speciesMap[inventoryId] = speciesList;

        if (_poiProvider != null) {
          for (final species in speciesList) {
            if (species.id != null) {
              _poiProvider!.setPoiListForSpecies(species.id!, species.pois);
            }
          }
        }

        debugPrint('[PROVIDER] Loaded ${speciesList.length} species for inventory $inventoryId');
      } catch (e) {
        debugPrint('[PROVIDER] !!! ERROR loading species list for inventory $inventoryId: $e');
      } finally {
        if (identical(_loadingFutures[inventoryId], loadFuture)) {
          _loadingFutures.remove(inventoryId);
        }
        notifyListeners();
      }
    }();

    _loadingFutures[inventoryId] = loadFuture;
    await loadFuture;
  }

  /// Ensures species records for [inventoryId] are loaded in cache before returning them.
  Future<List<Species>> ensureSpeciesLoadedForInventory(String inventoryId) async {
    if (inventoryId.isEmpty) {
      return [];
    }

    final pendingLoad = _loadingFutures[inventoryId];
    if (pendingLoad != null) {
      await pendingLoad;
    }

    if (!_speciesMap.containsKey(inventoryId)) {
      await loadSpeciesForInventory(inventoryId);
    }

    return _speciesMap[inventoryId] ?? [];
  }

  /// Returns the cached species list for [inventoryId].
  List<Species> getSpeciesForInventory(String inventoryId) {
    return _speciesMap[inventoryId] ?? [];
  }

  /// Returns all records associated with [speciesName].
  Future<List<Species>> getAllRecordsBySpecies(String speciesName) async {
    return await _speciesDao.getAllRecordsBySpecies(speciesName);
  }

  /// Returns every species record stored in the database.
  Future<List<Species>> getAllSpeciesRecords() async {
    return await _speciesDao.getAllSpeciesRecords();
  }

  /// Returns the total number of species records stored in the database.
  Future<int> getTotalRecordsOfAllSpecies() async {
    return await _speciesDao.countAllSpeciesRecords();
  }

  /// Adds [species] to [inventoryId] and updates the inventory counts.
  ///
  /// When [allowDuplicates] is `false`, ensures the inventory cache is loaded
  /// and checks both memory and storage so duplicate species names (trimmed,
  /// case-insensitive) cannot be inserted concurrently or from a stale cache.
  Future<void> addSpecies(
    BuildContext context,
    String inventoryId,
    Species species, {
    bool allowDuplicates = true,
  }) async {
    final insertionKey = _insertionKey(inventoryId, species.name);
    if (!allowDuplicates) {
      if (_pendingSpeciesInsertions.contains(insertionKey)) {
        debugPrint(
          '[PROVIDER] Skipping concurrent duplicate insertion of ${species.name} in inventory $inventoryId',
        );
        return;
      }
      _pendingSpeciesInsertions.add(insertionKey);
    }

    try {
      if (!allowDuplicates) {
        await ensureSpeciesLoadedForInventory(inventoryId);
        final existingInMemory = findSpeciesInInventory(inventoryId, species.name);
        if (existingInMemory != null) {
          debugPrint(
            '[PROVIDER] Skipping duplicate species ${species.name} already in cache for inventory $inventoryId',
          );
          return;
        }
        final existingInDb = await _speciesDao.findSpeciesByNameInInventory(
          inventoryId,
          species.name,
        );
        if (existingInDb != null) {
          debugPrint(
            '[PROVIDER] Skipping duplicate species ${species.name} already in DB for inventory $inventoryId',
          );
          await loadSpeciesForInventory(inventoryId);
          return;
        }
      }

      debugPrint('[PROVIDER] Adding species ${species.name} to inventory $inventoryId');
      await _speciesDao.insertSpecies(inventoryId, species);

      // Check if the species list is empty for the inventory ID
      if (_speciesMap[inventoryId] == null) {
        debugPrint('[PROVIDER] Initializing species list for inventory $inventoryId');
        _speciesMap[inventoryId] = [];
      }

      // Add the species to the list
      debugPrint('[PROVIDER] Adding species ${species.name} to local list for inventory $inventoryId');
      _speciesMap[inventoryId]!.add(species);

      if (context.mounted) {
        debugPrint('[PROVIDER] Updating species count for inventory $inventoryId');
        Provider.of<InventoryProvider>(context, listen: false).updateSpeciesCount(inventoryId);
      }
      notifyListeners();
    } finally {
      if (!allowDuplicates) {
        _pendingSpeciesInsertions.remove(insertionKey);
      }
    }
  }

  /// Updates a species record in storage and in the local inventory cache.
  Future<void> updateSpecies(String inventoryId, Species species) async {
    debugPrint('[PROVIDER] Updating species ${species.name} in inventory $inventoryId');
    await _speciesDao.updateSpecies(species);
    // Update the species in the list
    final speciesList = _speciesMap[inventoryId];
    if (speciesList != null) {
      debugPrint('[PROVIDER] Updating species ${species.name} in local list for inventory $inventoryId');
      final index = speciesList.indexWhere((s) => s.id == species.id);
      if (index != -1) {
        speciesList[index] = species;
      }
    }

    notifyListeners();
  }

  /// Deletes a species by identifier and refreshes the parent inventory counts.
  Future<void> removeSpecies(BuildContext context, String inventoryId, int speciesId) async {
    debugPrint('[PROVIDER] Removing species $speciesId from inventory $inventoryId');
    await _speciesDao.deleteSpecies(speciesId);
    // Remove the species from the list
    final speciesList = _speciesMap[inventoryId];
    if (speciesList != null) {
      debugPrint('[PROVIDER] Removing species $speciesId from local list for inventory $inventoryId');
      speciesList.removeWhere((s) => s.id == speciesId);
    }

    notifyListeners();

    if (context.mounted) {
      debugPrint('[PROVIDER] Updating species count for inventory $inventoryId');
      Provider.of<InventoryProvider>(context, listen: false).updateSpeciesCount(inventoryId);
    }
  }

  /// Deletes all cached and persisted records for [speciesName] in an inventory.
  Future<void> removeSpeciesFromInventory(BuildContext context, String inventoryId, String speciesName) async {
    debugPrint('[PROVIDER] Removing species $speciesName from inventory $inventoryId');
    await _speciesDao.deleteSpeciesFromInventory(inventoryId, speciesName);
    // Remove the species from the list
    final speciesList = _speciesMap[inventoryId];
    if (speciesList != null) {
      debugPrint('[PROVIDER] Removing species $speciesName from local list for inventory $inventoryId');
      speciesList.removeWhere((s) => s.name == speciesName);
    }

    notifyListeners();

    if (context.mounted) {
      debugPrint('[PROVIDER] Updating species count for inventory $inventoryId');
      Provider.of<InventoryProvider>(context, listen: false).updateSpeciesCount(inventoryId);
    }
  }

  /// Updates the individual count for [species] in memory and storage.
  void updateIndividualsCount(Species species) async {
    // 1. Find the species in the list
    final speciesList = _speciesMap[species.inventoryId];
    if (speciesList == null) return;
    final index = speciesList.indexWhere((s) => s.id == species.id);

    if (index != -1) {
      // 2. Update the species count
      speciesList[index] = species.copyWith(count: species.count);
      updateSpecies(species.inventoryId, species);

      // 3. Notify the listeners
      notifyListeners();
    }
  }

  /// Increments the number of individuals recorded for [species].
  Future<void> incrementIndividualsCount(Species species) async {
    species.count++;
    await _speciesDao.updateSpecies(species);
    individualsCountNotifier.value = species.count;

    final speciesList = _speciesMap[species.inventoryId];
    if (speciesList != null) {
      final index = speciesList.indexWhere((s) => s.id == species.id);
      if (index != -1) {
        speciesList[index].count = species.count;
      }
    }
    notifyListeners();
  }

  /// Decrements the number of individuals recorded for [species].
  Future<void> decrementIndividualsCount(Species species) async {
    if (species.count > 0) {
      species.count--;
      await _speciesDao.updateSpecies(species);
      individualsCountNotifier.value = species.count;

      final speciesList = _speciesMap[species.inventoryId];
      if (speciesList != null) {
        final index = speciesList.indexWhere((s) => s.id == species.id);
        if (index != -1) {
          speciesList[index].count = species.count;
        }
      }
      notifyListeners();
    }
  }

  /// Returns the cached [Species] matching [speciesName] (trimmed,
  /// case-insensitive) in [inventoryId], or `null` if not found.
  Species? findSpeciesInInventory(String inventoryId, String speciesName) {
    final normalizedTarget = _normalizeName(speciesName);
    if (normalizedTarget.isEmpty) {
      return null;
    }
    final speciesList = getSpeciesForInventory(inventoryId);
    for (final species in speciesList) {
      if (_normalizeName(species.name) == normalizedTarget) {
        return species;
      }
    }
    return null;
  }

  /// Returns whether [speciesName] already exists in [inventoryId]
  /// (trimmed, case-insensitive).
  bool speciesExistsInInventory(String inventoryId, String speciesName) {
    return findSpeciesInInventory(inventoryId, speciesName) != null;
  }

  /// Returns whether [species] is the first record of that species in storage.
  Future<bool> isFirstRecordForSpecies(Species species) async {
    return await _speciesDao.isFirstRecordForSpecies(species);
  }
}