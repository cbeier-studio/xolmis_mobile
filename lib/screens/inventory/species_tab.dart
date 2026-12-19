import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xolmis/screens/inventory/edit_species_screen.dart';

import '../../data/models/inventory.dart';
import '../../data/daos/inventory_dao.dart';
import '../../data/daos/species_dao.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/species_provider.dart';
import '../../providers/poi_provider.dart';

import '../../core/core_consts.dart';
import '../../utils/utils.dart';
import '../statistics/species_chart_screen.dart';
import '../../widgets/species_list_item.dart';
import '../../widgets/mini_species_accumulation_chart.dart';
import '../../generated/l10n.dart';

/// Inventory tab that manages species records and related actions.
class SpeciesTab extends StatefulWidget {
  final Inventory inventory;
  final SpeciesDao speciesDao;
  final InventoryDao inventoryDao;

  const SpeciesTab({super.key, required this.inventory, required this.speciesDao, required this.inventoryDao});

  @override
  State<SpeciesTab> createState() => _SpeciesTabState();
}

/// Holds filtering, sorting, and CRUD logic for species in one inventory.
class _SpeciesTabState extends State<SpeciesTab> with AutomaticKeepAliveClientMixin {
  late SpeciesSortField _sortOption =
      widget.inventory.type == InventoryType.invTransectDetection ||
              widget.inventory.type == InventoryType.invPointDetection
          ? SpeciesSortField.time
          : SpeciesSortField.name;
  late SortOrder _sortOrder =
      widget.inventory.type == InventoryType.invTransectDetection ||
              widget.inventory.type == InventoryType.invPointDetection
          ? SortOrder.descending
          : SortOrder.ascending;
  final SearchController _searchController = SearchController();
  bool _isAddingSpecies = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  bool get _allowsDuplicatedSpeciesNames =>
      widget.inventory.type == InventoryType.invTransectDetection ||
      widget.inventory.type == InventoryType.invPointDetection;

  bool _isCountingInventoryType(InventoryType type) =>
      type == InventoryType.invTransectCount || type == InventoryType.invPointCount;

  Set<String> _existingSpeciesNamesExcluding(Species species) {
    final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
    return speciesProvider
        .getSpeciesForInventory(widget.inventory.id)
        .where((item) => item.id != species.id)
        .map((item) => item.name)
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return _buildSpeciesList(widget.speciesDao, widget.inventoryDao);
  }

  // Add a species to the inventory
  /// Adds a new species to the current inventory and persists it.
  Future<void> _addSpeciesToInventory(
    String speciesName,
    SpeciesDao speciesDao,
    InventoryDao inventoryDao, {
    int? count,
  }) async {
    final normalizedSpeciesName = speciesName.trim();
    if (normalizedSpeciesName.isEmpty || _isAddingSpecies) {
      return;
    }

    _isAddingSpecies = true;
    try {
      final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
      final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);

      final isDetectionInventory =
          widget.inventory.type == InventoryType.invTransectDetection ||
          widget.inventory.type == InventoryType.invPointDetection;

      // If the species is already in the inventory, accumulate count or return
      if (!isDetectionInventory) {
        await speciesProvider.ensureSpeciesLoadedForInventory(widget.inventory.id);
        final existingSpecies =
            speciesProvider.findSpeciesInInventory(widget.inventory.id, normalizedSpeciesName) ??
            await speciesDao.findSpeciesByNameInInventory(widget.inventory.id, normalizedSpeciesName);

        if (existingSpecies != null) {
          // If count is null or zero, show appropriate message/dialog
          if (count == null || count == 0) {
            final isCountingInventory =
                widget.inventory.type == InventoryType.invTransectCount ||
                widget.inventory.type == InventoryType.invPointCount;

            if (isCountingInventory) {
              // For counting inventories, ask if user wants to add one individual
              if (mounted) {
                final shouldAdd = await _showAddIndividualConfirmationDialog(context, existingSpecies.name);
                if (!shouldAdd) return;
              }
            } else {
              // For other inventories, show species already exists message
              if (mounted) {
                _showSpeciesAlreadyExistsMessage();
              }
              return;
            }
          }

          final additionalCount =
              count ??
              (widget.inventory.type == InventoryType.invTransectCount ||
                      widget.inventory.type == InventoryType.invPointCount
                  ? 1
                  : 0);

          final updatedSpecies = existingSpecies.copyWith(count: existingSpecies.count + additionalCount);
          await speciesProvider.updateSpecies(widget.inventory.id, updatedSpecies);
          await _updateSpeciesList(widget.inventory.id);
          if (mounted) {
            context.read<InventoryProvider>().updateSpeciesCount(widget.inventory.id);
          }
          return;
        }
      }

      // Set the initial count
      final initialCount =
          count ??
          (widget.inventory.type == InventoryType.invTransectCount ||
                  widget.inventory.type == InventoryType.invPointCount ||
                  isDetectionInventory
              ? 1
              : 0);

      // Create the new species
      Species newSpecies = Species(
        inventoryId: widget.inventory.id,
        name: normalizedSpeciesName,
        sampleTime: DateTime.now(),
        isOutOfInventory: widget.inventory.isFinished,
        isDoubtful: false,
        count: initialCount,
        pois: [],
      );

      // Add species details
      if (isDetectionInventory) {
        if (!mounted) return;
        final editedSpecies = await Navigator.push<Species>(
          context,
          MaterialPageRoute(
            builder:
                (context) =>
                    EditSpeciesScreen(species: newSpecies, allowDuplicatedSpeciesNames: _allowsDuplicatedSpeciesNames),
          ),
        );
        if (editedSpecies == null) return;
        newSpecies = editedSpecies;
      }

      // Insert the new species in the database
      if (!mounted) return;
      await speciesProvider.addSpecies(
        context,
        widget.inventory.id,
        newSpecies,
        allowDuplicates: isDetectionInventory,
      );
      if (newSpecies.id == null || newSpecies.id == 0) {
        await _updateSpeciesList(widget.inventory.id);
        return;
      }
      widget.inventory.speciesList = speciesProvider.getSpeciesForInventory(widget.inventory.id);

      if (!widget.inventory.isFinished) {
        // Species added in an active inventory are always propagated to other active inventories.
        if (inventoryProvider.activeInventories.isNotEmpty) {
          await _addSpeciesToOtherActiveInventories(
            normalizedSpeciesName,
            speciesProvider,
            inventoryProvider,
            speciesDao,
            inventoryDao,
            count: count,
          );
        }

        if (widget.inventory.type == InventoryType.invIntervalQualitative) {
          // Increment the current interval species count for interval qualitative inventories
          widget.inventory.currentIntervalSpeciesCount++;
          await inventoryDao.updateInventoryCurrentIntervalSpeciesCount(
            widget.inventory.id,
            widget.inventory.currentIntervalSpeciesCount,
          );
        } else if (widget.inventory.type == InventoryType.invTimedQualitative) {
          // Restart the inventory timer for timed qualitative inventories
          _restartInventoryTimer(inventoryProvider, widget.inventory, inventoryDao);
        }
      } else {
        // Only use policy when species is added from an inactive inventory.
        if (inventoryProvider.activeInventories.isNotEmpty) {
          final shouldPropagate = await _shouldPropagateSpeciesToOtherInventories(
            normalizedSpeciesName,
            inventoryProvider,
          );
          if (!mounted) return;

          if (shouldPropagate) {
            await _addSpeciesToOtherActiveInventories(
              normalizedSpeciesName,
              speciesProvider,
              inventoryProvider,
              speciesDao,
              inventoryDao,
              count: count,
            );
          }
        }
      }

      // Check is Mackinnon list was completed and ask to start the next list
      // checkMackinnonCompletion(context, widget.inventory, inventoryDao);

      // Reload the species list for the current inventory
      await _updateSpeciesList(widget.inventory.id);
    } finally {
      _isAddingSpecies = false;
    }
  }

  void _showSpeciesAlreadyExistsMessage() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).errorSpeciesAlreadyExists)));
  }

  /// Shows a confirmation dialog to add one individual to an existing species count
  Future<bool> _showAddIndividualConfirmationDialog(BuildContext context, String speciesName) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(S.of(context).confirmAdd),
              content: Text(S.of(context).confirmAddIndividual(speciesName)),
              actions: <Widget>[
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(S.of(context).cancel)),
                TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(S.of(context).add)),
              ],
            );
          },
        ) ??
        false;
  }

  /// Shows a confirmation dialog before incrementing an existing species count
  /// in another active quantitative inventory.
  Future<bool> _showAddIndividualToOtherInventoryConfirmationDialog(
    BuildContext context,
    String speciesName,
    String inventoryId,
    int count,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(S.of(context).confirmAdd),
              content: Text(S.of(context).confirmAddIndividualToOtherInventory(speciesName, inventoryId, count)),
              actions: <Widget>[
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(S.of(context).no)),
                TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(S.of(context).yes)),
              ],
            );
          },
        ) ??
        false;
  }

  /// Returns true when there are active inventories eligible to receive propagated species.
  bool _hasEligiblePropagationTarget(InventoryProvider inventoryProvider) {
    return inventoryProvider.activeInventories.any(
      (inventory) =>
          inventory.id != widget.inventory.id &&
          inventory.type != InventoryType.invBanding &&
          inventory.type != InventoryType.invTransectDetection &&
          inventory.type != InventoryType.invPointDetection,
    );
  }

  /// Reads the species propagation policy from preferences.
  Future<SpeciesPropagationPolicy> _getSpeciesPropagationPolicy() async {
    final prefs = await SharedPreferences.getInstance();
    final policyIndex =
        prefs.getInt(kSpeciesPropagationPolicyPreferenceKey) ?? kDefaultSpeciesPropagationPolicy.index;

    if (policyIndex < 0 || policyIndex >= SpeciesPropagationPolicy.values.length) {
      return kDefaultSpeciesPropagationPolicy;
    }

    return SpeciesPropagationPolicy.values[policyIndex];
  }

  /// Resolves if species should be propagated according to the selected policy.
  Future<bool> _shouldPropagateSpeciesToOtherInventories(
    String speciesName,
    InventoryProvider inventoryProvider,
  ) async {
    if (!_hasEligiblePropagationTarget(inventoryProvider)) {
      return false;
    }

    final propagationPolicy = await _getSpeciesPropagationPolicy();
    switch (propagationPolicy) {
      case SpeciesPropagationPolicy.alwaysPropagate:
        return true;
      case SpeciesPropagationPolicy.neverPropagate:
        return false;
      case SpeciesPropagationPolicy.askEveryTime:
        if (!mounted) return false;
        return _showPropagateSpeciesConfirmationDialog(context, speciesName);
    }
  }

  /// Shows a confirmation dialog when propagation policy is set to ask every time.
  Future<bool> _showPropagateSpeciesConfirmationDialog(BuildContext context, String speciesName) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(S.of(context).confirmPropagateSpecies),
              content: Text(S.of(context).confirmPropagateSpeciesMessage(speciesName)),
              actions: <Widget>[
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(S.of(context).no)),
                TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(S.of(context).yes)),
              ],
            );
          },
        ) ??
        false;
  }

  // Add species to other active inventories
  Future<void> _addSpeciesToOtherActiveInventories(
    String speciesName,
    SpeciesProvider speciesProvider,
    InventoryProvider inventoryProvider,
    SpeciesDao speciesDao,
    InventoryDao inventoryDao, {
    int? count,
  }) async {
    final normalizedSpeciesName = speciesName.trim();
    if (normalizedSpeciesName.isEmpty) {
      return;
    }

    for (final inventory in inventoryProvider.activeInventories) {
      // ignore the current inventory
      if (inventory.id == widget.inventory.id) {
        continue;
      }
      // ignore some inventory types
      if (inventory.type == InventoryType.invBanding ||
          inventory.type == InventoryType.invTransectDetection ||
          inventory.type == InventoryType.invPointDetection) {
        continue;
      }

      // Ensure the target inventory species cache is hydrated before checking duplicates
      await speciesProvider.ensureSpeciesLoadedForInventory(inventory.id);
      final existingSpecies =
          speciesProvider.findSpeciesInInventory(inventory.id, normalizedSpeciesName) ??
          await speciesDao.findSpeciesByNameInInventory(inventory.id, normalizedSpeciesName);

      // If species already exists in the other inventory, accumulate count
      if (existingSpecies != null) {
        final isTargetCountingInventory = _isCountingInventoryType(inventory.type);
        final additionalCount = count ?? (isTargetCountingInventory ? 1 : 0);
        if (additionalCount <= 0) {
          continue;
        }

        if (isTargetCountingInventory) {
          if (!mounted) return;
          final shouldIncrement = await _showAddIndividualToOtherInventoryConfirmationDialog(
            context,
            existingSpecies.name,
            inventory.id,
            additionalCount,
          );
          if (!shouldIncrement) {
            continue;
          }
        }

        final updatedSpecies = existingSpecies.copyWith(count: existingSpecies.count + additionalCount);
        await speciesProvider.updateSpecies(inventory.id, updatedSpecies);
        await speciesProvider.loadSpeciesForInventory(inventory.id);
        inventory.speciesList = speciesProvider.getSpeciesForInventory(inventory.id);
        inventoryProvider.updateSpeciesCount(inventory.id);
        continue;
      }

      // add species to other active inventories if they don't already exist
      // Set the initial count
      final initialCount = count ?? (_isCountingInventoryType(inventory.type) ? 1 : 0);
      // Create the new species
      final newSpeciesForOtherInventory = Species(
        inventoryId: inventory.id,
        name: normalizedSpeciesName,
        sampleTime: DateTime.now(),
        isOutOfInventory: inventory.isFinished,
        isDoubtful: false,
        count: initialCount,
        pois: [],
      );
      // Insert the new species through the provider with duplicate protection
      if (!mounted) return;
      await speciesProvider.addSpecies(
        context,
        newSpeciesForOtherInventory.inventoryId,
        newSpeciesForOtherInventory,
        allowDuplicates: false,
      );
      if (newSpeciesForOtherInventory.id == null || newSpeciesForOtherInventory.id == 0) {
        await speciesProvider.loadSpeciesForInventory(inventory.id);
        inventory.speciesList = speciesProvider.getSpeciesForInventory(inventory.id);
        inventoryProvider.updateSpeciesCount(inventory.id);
        continue;
      }

      if (inventory.type == InventoryType.invIntervalQualitative) {
        // Increment the current interval species count for interval qualitative inventories
        inventory.currentIntervalSpeciesCount++;
        await inventoryDao.updateInventoryCurrentIntervalSpeciesCount(
          inventory.id,
          inventory.currentIntervalSpeciesCount,
        );
      } else if (inventory.type == InventoryType.invTimedQualitative) {
        // Restart the inventory timer for timed qualitative inventories
        _restartInventoryTimer(inventoryProvider, inventory, inventoryDao);
      } else {
        // Or just update the inventory in the database
        inventoryProvider.updateInventory(inventory);
      }
      // Reload the species list for the other inventory
      await speciesProvider.loadSpeciesForInventory(inventory.id);
      inventory.speciesList = speciesProvider.getSpeciesForInventory(inventory.id);
      inventoryProvider.updateSpeciesCount(inventory.id);
    }
  }

  // Restart the inventory timer
  Future<void> _restartInventoryTimer(
    InventoryProvider inventoryProvider,
    Inventory inventory,
    InventoryDao inventoryDao,
  ) async {
    // If paused, properly close the open pause interval before restarting
    if (inventory.isPaused && mounted) {
      await inventoryProvider.resumeInventoryTimer(context, inventory, inventoryDao);
    }
    // Update the elapsed time to 0 and save it in the database
    inventory.updateElapsedTime(0);
    await inventoryProvider.updateInventoryElapsedTime(inventory.id, inventory.elapsedTime);
    // Update the isFinished state to false and save it in the database
    inventory.updateIsFinished(false);
    await inventoryProvider.updateInventory(inventory);

    // Start the timer if it is not already running
    if (mounted) {
      inventory.startTimer(context, inventoryDao);
    }
  }

  // Reload the species list for the current inventory
  Future<void> _updateSpeciesList(String inventoryId) async {
    final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
    await speciesProvider.loadSpeciesForInventory(inventoryId);
    widget.inventory.speciesList = speciesProvider.getSpeciesForInventory(inventoryId);
    debugPrint(
      '[SPECIES_TAB] Species list reloaded for inventory $inventoryId with ${widget.inventory.speciesList.length} species',
    );
  }

  // Delete the selected species from the list
  Future<void> _deleteSpecies(Species species) async {
    final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
    final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
    final confirmed = await _showDeleteConfirmationDialog(context);

    if (!confirmed) return;

    if (mounted) {
      await speciesProvider.removeSpecies(context, widget.inventory.id, species.id!);
      widget.inventory.speciesList.remove(species);
    }

    // Ask to delete the species from other active inventories
    final shouldAskAboutOtherInventories =
        !widget.inventory.isFinished &&
        inventoryProvider.activeInventories.length > 1 &&
        widget.inventory.type != InventoryType.invTransectDetection &&
        widget.inventory.type != InventoryType.invPointDetection;

    if (shouldAskAboutOtherInventories) {
      if (mounted) {
        bool confirmDeleteFromOthers = await _showDeleteFromOtherListsConfirmationDialog(context, species.name);
        if (confirmDeleteFromOthers) {
          await _deleteSpeciesFromOtherActiveInventories(species, speciesProvider);
        }
      }
    }
  }

  // Delete species from other active inventories
  Future<void> _deleteSpeciesFromOtherActiveInventories(Species species, SpeciesProvider speciesProvider) async {
    final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
    for (final inventory in inventoryProvider.activeInventories) {
      if (inventory.id == species.inventoryId ||
          inventory.type == InventoryType.invBanding ||
          inventory.type == InventoryType.invTransectDetection ||
          inventory.type == InventoryType.invPointDetection) {
        continue;
      }

      await speciesProvider.ensureSpeciesLoadedForInventory(inventory.id);
      final existingSpecies = speciesProvider.findSpeciesInInventory(inventory.id, species.name);
      if (existingSpecies != null) {
        if (!mounted) return;
        await speciesProvider.removeSpeciesFromInventory(context, inventory.id, existingSpecies.name);

        await inventoryProvider.updateInventory(inventory);

        await speciesProvider.loadSpeciesForInventory(inventory.id);
        inventory.speciesList = speciesProvider.getSpeciesForInventory(inventory.id);
      }
    }
  }

  // Show dialog to confirm species deletion
  Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(S.of(context).confirmDelete),
              content: Text(S.of(context).confirmDeleteMessage(1, 'female', S.of(context).species(1).toLowerCase())),
              actions: <Widget>[
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(S.of(context).cancel)),
                TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(S.of(context).delete, style: TextStyle(color: Theme.of(context).colorScheme.error))),
              ],
            );
          },
        ) ??
        false;
  }

  // Show dialog to confirm deletion of species from other active inventories
  Future<bool> _showDeleteFromOtherListsConfirmationDialog(BuildContext context, String speciesName) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(S.of(context).confirmDeleteSpecies),
              content: Text(S.of(context).confirmDeleteSpeciesMessage(speciesName)),
              actions: <Widget>[
                TextButton(
                  child: Text(S.of(context).no),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                ),
                TextButton(
                  child: Text(S.of(context).yes, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  onPressed: () {
                    Navigator.of(context).pop(true);
                  },
                ),
              ],
            );
          },
        ) ??
        false; // Return false if the dialog was closed without a selection
  }

  // Show dialog to add a personalized species name
  Future<void> _showAddSpeciesDialog(BuildContext context, SpeciesDao speciesDao, InventoryDao inventoryDao) async {
    String? newSpeciesName = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        String speciesName = '';
        return AlertDialog(
          title: Text(S.of(context).addCustomSpecies),
          content: TextField(
            textCapitalization: TextCapitalization.sentences,
            onChanged: (value) {
              speciesName = value;
            },
            decoration: InputDecoration(labelText: S.of(context).speciesName, border: OutlineInputBorder()),
          ),
          actions: <Widget>[
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(S.of(context).cancel)),
            TextButton(onPressed: () => Navigator.of(context).pop(speciesName), child: Text(S.of(context).save)),
          ],
        );
      },
    );

    final trimmedInput = newSpeciesName?.trim();
    if (trimmedInput != null && trimmedInput.isNotEmpty) {
      int? parsedCount;
      String speciesName = trimmedInput;
      final match = RegExp(r'^(\d+)[, ]+(.*)$').firstMatch(trimmedInput);
      if (match != null) {
        parsedCount = int.tryParse(match.group(1)!);
        speciesName = match.group(2)!.trim();
      }
      if (speciesName.isNotEmpty) {
        await _addSpeciesToInventory(speciesName, speciesDao, inventoryDao, count: parsedCount);
      }
    }
  }

  // Build the species list
  Widget _buildSpeciesList(SpeciesDao speciesDao, InventoryDao inventoryDao) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: SearchAnchor(
                searchController: _searchController,
                isFullScreen: MediaQuery.of(context).size.width < 600,
                builder: (context, controller) {
                  return TextField(
                    controller: controller,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      filled: true,
                      hintText: '${S.of(context).addSpecies}',
                      prefixIcon: const Icon(Icons.add_outlined),
                      border: const OutlineInputBorder(),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.sort_outlined),
                            tooltip: S.of(context).sortBy,
                            onPressed: () => _showSortOptionsBottomSheet(),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_box_outlined),
                            tooltip: S.of(context).addCustomSpecies,
                            onPressed: () => _showAddSpeciesDialog(context, widget.speciesDao, widget.inventoryDao),
                          ),
                          const SizedBox(width: 8),
                          MiniSpeciesAccumulationChart(inventory: widget.inventory),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                    readOnly: true,
                    onTap: () {
                      controller.openView();
                    },
                  );
                },
                suggestionsBuilder: (context, controller) {
                  final text = controller.text;
                  if (text.isEmpty) {
                    return [];
                  }

                  int? parsedCount;
                  String query = text;

                  // Regex to match "123,query" or "123 query"
                  final match = RegExp(r'^(\d+)[, ]+(.*)$').firstMatch(text);
                  if (match != null) {
                    parsedCount = int.tryParse(match.group(1)!);
                    query = match.group(2)!;
                  }

                  if (query.isEmpty) {
                    return [];
                  }

                  return List<String>.from(
                    allSpeciesNames,
                  ).where((species) => speciesMatchesQuery(species, query.toLowerCase())).map((species) {
                    return ListTile(
                      title: Text(species),
                      trailing: parsedCount != null ? Text('x$parsedCount') : null,
                      onTap: () async {
                        if (_isAddingSpecies) return;
                        debugPrint(
                          '[SPECIES_TAB] Selected species from search suggestions: $species with count $parsedCount',
                        );
                        controller.closeView(species);
                        controller.clear();
                        await _addSpeciesToInventory(species, speciesDao, inventoryDao, count: parsedCount);
                        if (!context.mounted) return;
                        checkMackinnonCompletion(context, widget.inventory, inventoryDao);
                      },
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
        Expanded(
          child: Consumer<SpeciesProvider>(
            builder: (context, speciesProvider, child) {
              final speciesList = speciesProvider.getSpeciesForInventory(widget.inventory.id);
              speciesList.sort((a, b) {
                int comparison;

                // Helper function to handle nulls. Null values are treated as "smaller".
                int compareNullables<T extends Comparable>(T? a, T? b) {
                  if (a == null && b == null) return 0; // Both are equal
                  if (a == null) return -1; // a is "smaller"
                  if (b == null) return 1; // b is "smaller"
                  return a.compareTo(b);
                }

                switch (_sortOption) {
                  case SpeciesSortField.name:
                    comparison = compareNullables(a.name, b.name);
                    break;
                  case SpeciesSortField.time:
                    comparison = compareNullables(a.sampleTime, b.sampleTime);
                    break;
                }

                // Apply the sort order (ascending or descending)
                return _sortOrder == SortOrder.ascending ? comparison : -comparison;
              });

              if (speciesList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.checklist_outlined, size: 48, color: Theme.of(context).colorScheme.surfaceDim),
                      const SizedBox(height: 8),
                      Text(S.of(context).noSpeciesFound),
                      const SizedBox(height: 8),
                      ActionChip(
                        label: Text(S.of(context).addSpecies),
                        avatar: const Icon(Icons.add_outlined),
                        onPressed: () {
                          _searchController.openView();
                        },
                      ),
                    ],
                  ),
                );
              } else {
                return LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final screenWidth = constraints.maxWidth;
                    final isLargeScreen = screenWidth > 600;

                    if (isLargeScreen) {
                      // If the screen is large, use a ListView with a maximum width
                      return Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 840),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: speciesList.length,
                            itemBuilder: (context, index) {
                              final species = speciesList[index];
                              return SpeciesListItem(
                                species: species,
                                onLongPress: () => _showBottomSheet(context, species),
                              );
                            },
                          ),
                        ),
                      );
                    } else {
                      // If the screen is small, use a ListView with no maximum width
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: speciesList.length,
                        itemBuilder: (context, index) {
                          final species = speciesList[index];
                          return SpeciesListItem(
                            species: species,
                            onLongPress: () => _showBottomSheet(context, species),
                          );
                        },
                      );
                    }
                  },
                );
              }
            },
          ),
        ),
      ],
    );
  }

  void _showBottomSheet(BuildContext context, Species species) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: BottomSheet(
            onClosing: () {},
            builder: (BuildContext context) {
              return Container(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          species.name,
                          style: TextTheme.of(context).bodyLarge?.copyWith(
                              fontFamily: Platform.isIOS ? 'CupertinoSystemDisplay' : null,
                              fontStyle: FontStyle.italic
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Divider(),
                      GridView.count(
                        crossAxisCount: MediaQuery.sizeOf(context).width < 600 ? 4 : 5,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: <Widget>[
                          buildGridMenuItem(context, Icons.edit_outlined, S.of(context).details, () async {
                            Navigator.of(context).pop();
                            final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
                            final editedSpecies = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => EditSpeciesScreen(
                                      species: species,
                                      allowDuplicatedSpeciesNames: _allowsDuplicatedSpeciesNames,
                                      existingSpeciesNames: _existingSpeciesNamesExcluding(species),
                                    ),
                              ),
                            );
                            if (editedSpecies != null && editedSpecies is Species) {
                              await speciesProvider.updateSpecies(widget.inventory.id, editedSpecies);
                              if (context.mounted) {
                                context.read<InventoryProvider>().updateSpeciesCount(widget.inventory.id);
                              }
                            }
                          }),
                          if (species.isOutOfInventory)
                            buildGridMenuItem(context, Icons.inventory_outlined, S.of(context).addSpeciesToSample, () {
                              Navigator.of(context).pop();
                              _addSpeciesToSample(context, species);
                            }),
                          if (!species.isOutOfInventory)
                            buildGridMenuItem(
                              context,
                              Icons.content_paste_go_outlined,
                              S.of(context).removeSpeciesFromSample,
                              () async {
                                Navigator.of(context).pop();
                                _removeSpeciesFromSample(context, species);
                              },
                            ),
                          buildGridMenuItem(context, Icons.add_location_outlined, S.of(context).addPoi, () async {
                            Navigator.of(context).pop();
                            final poiProvider = Provider.of<PoiProvider>(context, listen: false);
                            // Get the current location
                            Position? position = await getPosition(context);

                            if (position != null) {
                              // Create a new POI
                              final poi = Poi(
                                speciesId: species.id!,
                                sampleTime: DateTime.now(),
                                longitude: position.longitude,
                                latitude: position.latitude,
                              );

                              // Insert the POI in the database
                              if (context.mounted) {
                                poiProvider.addPoi(context, species.id!, poi);
                              }
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    persist: true,
                                    showCloseIcon: true,
                                    backgroundColor: Theme.of(context).colorScheme.error,
                                    content: Text(S.of(context).errorGettingLocation),
                                  ),
                                );
                              }
                            }
                          }),
                          buildGridMenuItem(context, Icons.delete_outlined, S.of(context).delete, () async {
                            Navigator.of(context).pop();
                            await _deleteSpecies(species);
                          }, color: Theme.of(context).colorScheme.error),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Add the species to the sample
  void _addSpeciesToSample(BuildContext context, Species species) {
    final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);

    species.isOutOfInventory = false;
    speciesProvider.updateSpecies(species.inventoryId, species);
    context.read<InventoryProvider>().updateSpeciesCount(species.inventoryId);
  }

  // Remove the species from the sample
  void _removeSpeciesFromSample(BuildContext context, Species species) {
    final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);

    species.isOutOfInventory = true;
    speciesProvider.updateSpecies(species.inventoryId, species);
    context.read<InventoryProvider>().updateSpeciesCount(species.inventoryId);
  }

  void _showSortOptionsBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.of(context).sortBy, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8.0,
                        children: <Widget>[
                          ChoiceChip(
                            label: Text(S.of(context).speciesName),
                            showCheckmark: false,
                            selected: _sortOption == SpeciesSortField.name,
                            onSelected: (bool selected) {
                              setModalState(() {
                                _sortOption = SpeciesSortField.name;
                              });
                              setState(() {
                                _sortOption = SpeciesSortField.name;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: Text(S.of(context).sampleTime),
                            showCheckmark: false,
                            selected: _sortOption == SpeciesSortField.time,
                            onSelected: (bool selected) {
                              setModalState(() {
                                _sortOption = SpeciesSortField.time;
                              });
                              setState(() {
                                _sortOption = SpeciesSortField.time;
                              });
                            },
                          ),
                        ],
                      ),
                      const Divider(),
                      Text(S.of(context).direction, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 8),
                      SegmentedButton<SortOrder>(
                        segments: [
                          ButtonSegment(
                            value: SortOrder.ascending,
                            label: Text(S.of(context).ascending),
                            icon: Icon(Icons.south_outlined),
                          ),
                          ButtonSegment(
                            value: SortOrder.descending,
                            label: Text(S.of(context).descending),
                            icon: Icon(Icons.north_outlined),
                          ),
                        ],
                        selected: {_sortOrder},
                        showSelectedIcon: false,
                        onSelectionChanged: (Set<SortOrder> newSelection) {
                          setModalState(() {
                            _sortOrder = newSelection.first;
                          });
                          setState(() {
                            _sortOrder = newSelection.first;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showMoreOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: BottomSheet(
            onClosing: () {},
            builder: (BuildContext context) {
              return Container(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      GridView.count(
                        crossAxisCount: MediaQuery.sizeOf(context).width < 600 ? 4 : 5,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: <Widget>[
                          buildGridMenuItem(
                            context,
                            Icons.show_chart_outlined,
                            S.of(context).speciesAccumulationCurve,
                            () async {
                              Navigator.of(context).pop();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SpeciesChartScreen(inventory: widget.inventory),
                                ),
                              );
                            },
                          ),
                          // Action to import nests from JSON
                          buildGridMenuItem(context, Icons.add_box_outlined, S.of(context).addSpecies, () async {
                            Navigator.of(context).pop();
                            _showAddSpeciesDialog(context, widget.speciesDao, widget.inventoryDao);
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
