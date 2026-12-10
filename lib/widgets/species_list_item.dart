import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import '../data/models/inventory.dart';
import '../providers/inventory_provider.dart';
import '../providers/species_provider.dart';
import '../providers/poi_provider.dart';

import '../screens/inventory/species_detail_screen.dart';
import '../utils/utils.dart';
import '../generated/l10n.dart';

/// Displays a species record with count controls and POI shortcuts.
class SpeciesListItem extends StatefulWidget {
  final Species species;
  final VoidCallback onLongPress;

  /// Creates a tile for [species] and wires the long-press callback.
  const SpeciesListItem({
    super.key,
    required this.species,
    required this.onLongPress,
  });

  /// Creates the mutable state for [SpeciesListItem].
  @override
  SpeciesListItemState createState() => SpeciesListItemState();
}

/// State implementation for [SpeciesListItem].
class SpeciesListItemState extends State<SpeciesListItem> {
  bool _isAddingPoi = false;
  bool _isLifer = false;

  @override
  void initState() {
    super.initState();
    _loadLiferStatus();
  }

  @override
  void didUpdateWidget(covariant SpeciesListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.species.id != widget.species.id ||
        oldWidget.species.name != widget.species.name ||
        oldWidget.species.sampleTime != widget.species.sampleTime) {
      _loadLiferStatus();
    }
  }

  Future<void> _loadLiferStatus() async {
    final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
    final isLifer = await speciesProvider.isFirstRecordForSpecies(widget.species);

    if (!mounted) return;
    setState(() {
      _isLifer = isLifer;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.species.name,
              style: TextStyle(
                fontFamily: Platform.isIOS ? 'CupertinoSystemDisplay' : null,
                fontStyle: FontStyle.italic,
                color: allSpeciesNames.contains(widget.species.name)
                    ? null
                    : Colors.red,
              ),
            ),
          ),
          if (_isLifer)
            Tooltip(
              message: 'Lifer',
              child: Icon(
                Icons.stars,
                color: Colors.amber[700],
                size: 18,
              ),
            ),
          Builder(
            builder: (context) {
              final status = allSpeciesConservationStatus[widget.species.name];
              if (status == null || status.trim().isEmpty || status.toUpperCase() == 'LC') {
                return const SizedBox.shrink();
              }
              final upperStatus = status.toUpperCase();
              Color bgColor;
              Color textColor = Colors.white;
              switch (upperStatus) {
                case 'CR':
                  bgColor = Colors.red[900]!;
                  break;
                case 'EN':
                  bgColor = Colors.red;
                  break;
                case 'VU':
                  bgColor = Colors.orange[900]!;
                  break;
                case 'NT':
                  bgColor = Colors.amber[700]!;
                  textColor = Colors.black87;
                  break;
                case 'DD':
                  bgColor = Colors.grey[700]!;
                  break;
                default:
                  bgColor = Colors.grey;
                  break;
              }
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Tooltip(
                  message: 'Status: $status',
                  child: Badge(
                    backgroundColor: bgColor,
                    textColor: textColor,
                    label: Text(status),
                  ),
                ),
              );
            },
          ),
          if (widget.species.isDoubtful)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Tooltip(
                message: S.of(context).doubtfulRecord,
                child: Badge(
                  // backgroundColor: Theme.of(context).colorScheme.errorContainer,
                  // textColor: Theme.of(context).colorScheme.onErrorContainer,
                  label: const Text('?'),
                  smallSize: 14,
                ),
              ),
            ),
        ],
      ),
      subtitle: _buildSubtitle(),
      tileColor: widget.species.isOutOfInventory
          ? Theme.of(context).highlightColor
          : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_outlined),
              tooltip: S.of(context).decreaseIndividuals,
              onPressed: () async {
                if (mounted && widget.species.count > 0) {
                  final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
                  final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
                  await speciesProvider.decrementIndividualsCount(widget.species);
                  inventoryProvider.updateSpeciesCount(widget.species.inventoryId);
                }
              },
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8.0),
              onTap: _showEditCountDialog,
              child: Selector<SpeciesProvider, int>(
                selector: (context, speciesProvider) => speciesProvider.individualsCountNotifier.value,
                builder: (context, count, child) {
                  return Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.grey,
                        width: 1.0,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        widget.species.count.toString(),
                        key: ValueKey<int>(widget.species.count),
                        style: TextTheme.of(context).bodyMedium,
                      ),
                    ),
                  );
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_outlined),
              tooltip: S.of(context).increaseIndividuals,
              onPressed: () async {
                if (mounted) {
                  final speciesProvider = Provider.of<SpeciesProvider>(context, listen: false);
                  final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
                  await speciesProvider.incrementIndividualsCount(widget.species);
                  inventoryProvider.updateSpeciesCount(widget.species.inventoryId);
                }
              },
            ),
            Consumer<PoiProvider>(
              builder: (context, poiProvider, child) {
                final pois = poiProvider.getPoisForSpecies(widget.species.id ?? 0);
                return IconButton(
                  icon: _isAddingPoi
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      year2023: false,
                    ),
                  ) // Show a CircularProgressIndicator while _isAddingPoi is true
                      : pois.isNotEmpty
                      ? Badge.count(
                    backgroundColor: Colors.deepPurple[100],
                    textColor: Colors.deepPurple[800],
                    count: pois.length,
                    child: const Icon(Icons.add_location_outlined),
                  )
                      : const Icon(Icons.add_location_outlined),
                  tooltip: S.of(context).addPoi,
                  onPressed: _isAddingPoi ? null : () async {
                    setState(() {
                      _isAddingPoi = true;
                    });

                    // Get the current location
                    Position? position = await getPosition(context);

                    if (position != null) {
                      // Create a new POI
                      final poi = Poi(
                        speciesId: widget.species.id!,
                        sampleTime: DateTime.now(),
                        longitude: position.longitude,
                        latitude: position.latitude,
                      );

                      // Insert the POI in the database
                      if (context.mounted) {
                        poiProvider.addPoi(context, widget.species.id!, poi);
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

                    setState(() {
                      _isAddingPoi = false;
                    });
                  },
                );
              },
            ),
          ],
        ),
        onLongPress: widget.onLongPress,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SpeciesDetailScreen(species: widget.species),
            ),
          );
        },
    );
  }

  /// Builds the optional subtitle shown below the species name.
  Widget? _buildSubtitle() {
    final species = widget.species;
    final parts = <String>[];

    if (species.distance != null) {
      parts.add('Dist: ${species.distance} m');
    }
    if (species.flightHeight != null) {
      parts.add('Alt: ${species.flightHeight} m ${species.flightDirection ?? ''}');
    }
    if (species.notes != null && species.notes!.isNotEmpty) {
      parts.add(species.notes!);
    }

    if (parts.isEmpty) {
      return null; // Do not show subtitle if there is no data
    }

    return Text(
      parts.join(' | '), // Join parts with separator
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Shows a dialog that lets the user edit the species individual count.
  Future<void> _showEditCountDialog() async {
    final int? newCount = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        return EditCountDialog(initialCount: widget.species.count);
      },
    );

    if (!mounted || newCount == null) return;

    // Update the value of species.count
    setState(() {
      widget.species.count = newCount;
    });

    // Notify the providers
    Provider.of<SpeciesProvider>(context, listen: false)
        .updateIndividualsCount(widget.species);
    Provider.of<InventoryProvider>(context, listen: false)
        .updateSpeciesCount(widget.species.inventoryId);
  }
}

/// Dialog widget for editing the species individual count.
class EditCountDialog extends StatefulWidget {
  final int initialCount;

  const EditCountDialog({super.key, required this.initialCount});

  @override
  State<EditCountDialog> createState() => _EditCountDialogState();
}

class _EditCountDialogState extends State<EditCountDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCount.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.of(context).editCount),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: S.of(context).individualsCount,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                final parsed = int.tryParse(value);
                if (parsed != null) {
                  Navigator.of(context).pop(parsed);
                }
              },
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(S.of(context).cancel),
        ),
        TextButton(
          onPressed: () {
            final parsed = int.tryParse(_controller.text);
            Navigator.of(context).pop(parsed);
          },
          child: Text(S.of(context).save),
        ),
      ],
    );
  }
}