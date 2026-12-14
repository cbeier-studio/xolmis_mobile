import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:side_sheet/side_sheet.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xolmis/utils/import_utils.dart';
import 'package:xolmis/utils/utils.dart';

import 'providers/inventory_provider.dart';
import 'providers/nest_provider.dart';
import 'providers/specimen_provider.dart';
import 'providers/journal_provider.dart';

import 'data/database/database_helper.dart';
import 'data/daos/inventory_dao.dart';
import 'data/daos/species_dao.dart';
import 'services/incoming_file_service.dart';
import 'services/species_update_service.dart';

import 'main.dart';
import 'screens/inventory/inventories_screen.dart';
import 'screens/journal/journals_screen.dart';
import 'screens/nest/nests_screen.dart';
import 'screens/onboarding/inventory_export_onboarding_screen.dart';
import 'screens/specimen/specimens_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/statistics/stats_screen.dart';

import 'core/core_consts.dart';
import 'generated/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// Top-level shell that manages app navigation and startup orchestration.
class MainScreen extends StatefulWidget {
  /// Optional service override for receiving external JSON files (used in tests).
  final IncomingFileService? incomingFileService;

  const MainScreen({super.key, this.incomingFileService});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

/// Configuration for one navigation destination in the main shell.
class _NavigationItem {
  final String Function(BuildContext) labelBuilder;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function(BuildContext, GlobalKey<ScaffoldState>) screenBuilder;
  final BadgeProviderType? badgeProviderType;

  _NavigationItem({
    required this.labelBuilder,
    required this.icon,
    required this.selectedIcon,
    required this.screenBuilder,
    this.badgeProviderType,
  });
}

/// State object that coordinates app lifecycle recovery and module navigation.
class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final List<_NavigationItem> _navItems;
  int _selectedIndex = StartupModule.inventories.index;
  bool _showInventoryExportOnboarding = false;
  String _appVersion = '';
  late InventoryProvider inventoryProvider;
  late InventoryDao inventoryDao;
  late SpeciesDao speciesDao;
  late final IncomingFileService _incomingFileService;
  StreamSubscription<IncomingFile>? _incomingFileSubscription;
  final List<IncomingFile> _pendingIncomingFiles = <IncomingFile>[];
  bool _isHandlingIncomingFile = false;

  @override
  void initState() {
    super.initState();

    inventoryProvider = context.read<InventoryProvider>();
    inventoryDao = context.read<InventoryDao>();
    speciesDao = context.read<SpeciesDao>();
    _incomingFileService = widget.incomingFileService ?? IncomingFileService();

    // Register the observer to listen to changes in the app state
    WidgetsBinding.instance.addObserver(this);
    debugPrint('[MAIN_SCREEN] initState: WidgetsBindingObserver registered.');

    _setupIncomingFileListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('[MAIN_SCREEN] initState: addPostFrameCallback triggered. Scheduling _resumeAllActiveTimers.');
      Future.delayed(Duration.zero, ()
      {
        // Synchronize and restart the timers when start the screen
        _resumeAllActiveTimers();
      });
      _checkInitialIncomingFile();
    });

    // Initialize _navItems here if labels depend on S.of(context)
    // Or make labelBuilder accept S instance if _navItems is static/final top-level
    _navItems = [
      _NavigationItem(
        labelBuilder: (context) => S.of(context).inventories,
        icon: Icons.list_alt_outlined,
        selectedIcon: Icons.list_alt,
        screenBuilder:
            (context, scaffoldKey) =>
                InventoriesScreen(scaffoldKey: scaffoldKey),
        // countSelector: (context) => Provider.of<InventoryProvider>(context, listen: false).inventoriesCount,
        badgeProviderType: BadgeProviderType.inventory,
      ),
      _NavigationItem(
        labelBuilder: (context) => S.of(context).nests,
        icon: Icons.egg_outlined,
        selectedIcon: Icons.egg,
        screenBuilder:
            (context, scaffoldKey) => NestsScreen(scaffoldKey: scaffoldKey),
        badgeProviderType: BadgeProviderType.nest,
      ),
      _NavigationItem(
        labelBuilder:
            (context) => S
                .of(context)
                .specimens(2),
        icon: Icons.local_offer_outlined,
        selectedIcon: Icons.local_offer,
        screenBuilder:
            (context, scaffoldKey) => SpecimensScreen(scaffoldKey: scaffoldKey),
      ),
      _NavigationItem(
        labelBuilder: (context) => S.of(context).fieldJournal,
        icon: Icons.book_outlined,
        selectedIcon: Icons.book,
        screenBuilder:
            (context, scaffoldKey) => JournalsScreen(scaffoldKey: scaffoldKey),
      ),
      _NavigationItem(
        labelBuilder: (context) => S.of(context).statistics,
        icon: Icons.assessment_outlined,
        selectedIcon: Icons.assessment,
        screenBuilder:
            (context, scaffoldKey) =>
                StatsScreen(scaffoldKey: scaffoldKey),
      ),
    ];

    _loadStartupModulePreference();
    _loadInventoryExportOnboardingPreference();
    _initializeApp();
  }

  /// Loads the preferred startup module index from persisted settings.
  Future<void> _loadStartupModulePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt(kStartupModulePreferenceKey);

    if (savedIndex == null || savedIndex < 0 || savedIndex >= _navItems.length) {
      return;
    }

    if (!mounted || _selectedIndex == savedIndex) return;

    setState(() {
      _selectedIndex = savedIndex;
    });
  }

  /// Boots startup flows such as permissions, version info, and initial fetches.
  void _initializeApp() async {
    _requestNotificationPermission();
    _fetchAppVersion();

    await _checkForSpeciesUpdate();

    try {
      Provider.of<NestProvider>(context, listen: false).fetchNests();
      Provider.of<SpecimenProvider>(context, listen: false).fetchSpecimens();
      Provider.of<FieldJournalProvider>(
        context,
        listen: false,
      ).fetchJournalEntries();
    } catch (e, s) {
      debugPrint("Error during initial provider fetch invocation: $e\n$s");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Ensure widget is still in the tree
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              persist: true,
              showCloseIcon: true,
              backgroundColor: Theme.of(context).colorScheme.error,
              content: Text(
                "Error during initial provider fetch invocation: $e\n$s",
              ),
            ),
          );
        }
      });
      debugPrint("Error fetching initial data: $e");
    }
  }

  /// Loads whether the one-time inventory export onboarding should be displayed.
  Future<void> _loadInventoryExportOnboardingPreference() async {
    final prefs = await SharedPreferences.getInstance();

    final hasRunBefore = prefs.getBool('hasRunBefore') ?? false;
    final packageInfo = await PackageInfo.fromPlatform();
    final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

    if (!hasRunBefore) {
      // Brand new installation: mark app as having run and set onboarding seen version to current build
      // so brand new installations never see upgrade onboardings.
      await prefs.setBool('hasRunBefore', true);
      await prefs.setInt('inventoryExportOnboardingSeenVersion', currentBuild);
      await prefs.setBool(kInventoryExportOnboardingSeenPreferenceKey, true);
      return;
    }

    if (currentBuild < kInventoryExportOnboardingVersion) {
      return;
    }

    final seenVersion = prefs.getInt('inventoryExportOnboardingSeenVersion') ?? 0;
    final hasSeenOnboarding =
        prefs.getBool(kInventoryExportOnboardingSeenPreferenceKey) ?? false;

    if (seenVersion >= kInventoryExportOnboardingVersion ||
        hasSeenOnboarding ||
        !mounted) {
      return;
    }

    setState(() {
      _showInventoryExportOnboarding = true;
    });
  }

  /// Persists the onboarding acknowledgement and reveals the main shell.
  Future<void> _dismissInventoryExportOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        'inventoryExportOnboardingSeenVersion', kInventoryExportOnboardingVersion);
    await prefs.setBool(kInventoryExportOnboardingSeenPreferenceKey, true);

    if (!mounted) return;

    setState(() {
      _showInventoryExportOnboarding = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _processPendingIncomingFiles();
    });
  }

  /// Subscribes to warm-start incoming JSON file events from Android/iOS.
  void _setupIncomingFileListener() {
    _incomingFileSubscription = _incomingFileService.incomingFiles.listen(
      _enqueueIncomingFile,
      onError: (Object error) {
        debugPrint('[MAIN_SCREEN] Incoming file stream error: $error');
      },
    );
  }

  /// Queries any cold-start incoming JSON file delivered when launching the app.
  Future<void> _checkInitialIncomingFile() async {
    final initialFile = await _incomingFileService.getInitialFile();
    if (initialFile != null && mounted) {
      _enqueueIncomingFile(initialFile);
    }
  }

  /// Queues an incoming file for confirmation and import once the shell is ready.
  void _enqueueIncomingFile(IncomingFile file) {
    _pendingIncomingFiles.add(file);
    _processPendingIncomingFiles();
  }

  /// Processes queued incoming JSON files sequentially with user confirmation.
  Future<void> _processPendingIncomingFiles() async {
    if (!mounted ||
        _isHandlingIncomingFile ||
        _showInventoryExportOnboarding ||
        _pendingIncomingFiles.isEmpty) {
      return;
    }

    _isHandlingIncomingFile = true;
    final incomingFile = _pendingIncomingFiles.removeAt(0);

    try {
      final importedSchema = await importJsonFileWithConfirmation(
        context,
        filePath: incomingFile.path,
        fileName: incomingFile.fileName,
      );

      if (importedSchema != null && mounted) {
        final targetIndex = importedSchema.targetModule.index;
        if (targetIndex >= 0 &&
            targetIndex < _navItems.length &&
            _selectedIndex != targetIndex) {
          setState(() {
            _selectedIndex = targetIndex;
          });
        }
      }
    } finally {
      await _incomingFileService.deleteStagedFile(incomingFile.path);
      _isHandlingIncomingFile = false;
      if (mounted && _pendingIncomingFiles.isNotEmpty) {
        unawaited(_processPendingIncomingFiles());
      }
    }
  }

  @override
  void dispose() {
    // Remove the observer to avoid memory leaks
    debugPrint('[MAIN_SCREEN] dispose: InventoriesScreen is being disposed.');
    _incomingFileSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Handles lifecycle transitions to restore timers after app resume.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    debugPrint('[MAIN_SCREEN] App Lifecycle Changed: $state');
    // If the app was resumed (came back to foreground)
    if (state == AppLifecycleState.resumed) {
      // Synchronize and restart all active timers
      debugPrint('[MAIN_SCREEN] App Resumed! Triggering _resumeAllActiveTimers...');
      _resumeAllActiveTimers();
    }
  }

  /// Rebuilds active inventory timer state after app lifecycle interruptions.
  void _resumeAllActiveTimers() async {
    if (!mounted) {
      debugPrint('[RESUME_LOGIC] _resumeAllActiveTimers ABORTED: Screen not mounted.');
      return;
    }
    debugPrint('[RESUME_LOGIC] ----------------------------------');
    debugPrint('[RESUME_LOGIC] Starting _resumeAllActiveTimers...');

    // 1. Fetch lightweight summary quickly
    debugPrint('[RESUME_LOGIC] Step 1: Calling fetchInventoriesSummary...');
    await inventoryProvider.fetchInventoriesSummary(context);
    debugPrint('[RESUME_LOGIC] ...Step 1 Complete: fetchInventoriesSummary finished.');

    // 2. Load complete details ONLY for active inventories (usually few)
    debugPrint('[RESUME_LOGIC] Step 1.5: Loading complete details for ${inventoryProvider.activeInventories.length} active inventories...');
    for (var inventory in inventoryProvider.activeInventories) {
      await inventoryProvider.loadInventoryDetails(inventory.id);
    }
    debugPrint('[RESUME_LOGIC] ...Step 1.5 Complete: Details loaded for active inventories.');

    debugPrint('[RESUME_LOGIC] Step 2: Starting loop through ${inventoryProvider.activeInventories.length} active inventories to recalculate state.');
    for (var inventory in inventoryProvider.activeInventories) {
      debugPrint('[RESUME_LOGIC]  -> Processing inventory: ${inventory.id}');
      if (inventory.isFinished) {
        debugPrint('[RESUME_LOGIC]  -> SKIPPED ${inventory.id}: isFinished=true');
        continue;
      }

      if (inventory.startTime == null) {
        debugPrint('[RESUME_LOGIC]  -> SKIPPED ${inventory.id}: startTime is null.');
        continue;
      }

      final DateTime? lastSpeciesTime =
          (inventory.type == InventoryType.invIntervalQualitative ||
                  inventory.type == InventoryType.invTimedQualitative)
              ? await speciesDao.getLastSpeciesTimeByInventory(inventory.id)
              : null;

      final now = DateTime.now();
      final snapshot = inventory.recalculateTimingState(
        now: now,
        lastSpeciesTime: lastSpeciesTime,
      );

      debugPrint(
        '[RESUME_LOGIC]  -> Recalculated state for ${inventory.id}: '
        'isPaused=${inventory.isPaused}, elapsedTime=${inventory.elapsedTime.toStringAsFixed(2)}, '
        'totalNetActive=${snapshot.totalNetActiveSeconds.toStringAsFixed(2)}, '
        'totalPaused=${snapshot.totalPausedSeconds.toStringAsFixed(2)}, '
        'currentInterval=${inventory.currentInterval}, '
        'intervalsWithoutNewSpecies=${inventory.intervalsWithoutNewSpecies}',
      );

      // Keep frozen paused inventories synced in memory/UI without restarting their timer.
      if (inventory.isPaused) {
        debugPrint('[RESUME_LOGIC]  -> PAUSED ${inventory.id}: frozen state synced, timer not started.');
        continue;
      }

      await inventoryDao.updateInventory(inventory);

      if (snapshot.shouldAutoFinish) {
        debugPrint('[RESUME_LOGIC] !!! FINISH CONDITION MET for ${inventory.id} during resume.');
        await inventory.stopTimer(mounted ? context : null, inventoryDao);
        await inventory.showNotification(flutterLocalNotificationsPlugin);
        debugPrint('[RESUME_LOGIC]  -> Inventory ${inventory.id} finished automatically during resume.');
        continue;
      }

      if (inventory.duration > 0 && mounted) {
        // Restart the Stream.periodic for the UI
        inventoryProvider.startInventoryTimer(context, inventory, inventoryDao);
      }
    }

    // Force the UI to rebuild
    if (mounted) {
      debugPrint('[RESUME_LOGIC] Step 3: Recalculation loop finished. Calling setState() to rebuild UI.');
      setState(() {});
    }
    debugPrint('[RESUME_LOGIC] _resumeAllActiveTimers finished.');
    debugPrint('[RESUME_LOGIC] ----------------------------------');
  }

  /// Requests notification permission used for inventory completion alerts.
  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.request();
    if (status.isGranted) {
      // Permission granted
      debugPrint("Notification permission granted.");
    } else if (status.isDenied) {
      // Permission denied
      // Optionally show a dialog explaining why the permission is useful
      debugPrint("Notification permission denied.");
    } else if (status.isPermanentlyDenied) {
      // Permission permanently denied
      // Guide user to app settings if they want to enable it later
      debugPrint("Notification permission permanently denied.");
      // Example: openAppSettings(); (from permission_handler)
    }
  }

  /// Opens settings as a side sheet on wide layouts or as a pushed screen otherwise.
  void _navigateToSettings(BuildContext context) {
    final rootContext = _scaffoldKey.currentContext ?? context;
    final screenWidth = MediaQuery.sizeOf(rootContext).width;
    final shouldUseSideSheet = Responsive.isMediumScreen(rootContext) || Responsive.isLargeScreen(rootContext);  // screenWidth >= kTabletBreakpoint;
    final isDrawerOpen = _scaffoldKey.currentState?.isDrawerOpen ?? false;
    final settingsSheetWidth =
        (screenWidth * 0.38).clamp(420.0, 620.0);

    if (isDrawerOpen) {
      Navigator.of(context).pop();
    }

    if (shouldUseSideSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        SideSheet.right(
          context: rootContext,
          width: settingsSheetWidth,
          body: const SettingsScreen(),
        );
      });
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  /// Reads and formats the app version/build shown in the navigation drawer.
  Future<void> _fetchAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    });
  }

  /// Wraps a navigation widget with a reactive badge when applicable.
  Widget _buildBadgeWrapper(
    BuildContext context, {
    required Widget child,
    required BadgeProviderType? providerType,
    required bool isForIcon, // To adjust badge properties if needed
  }) {
    if (providerType == null) return child;

    switch (providerType) {
      case BadgeProviderType.inventory:
        return Selector<InventoryProvider, int>(
          selector: (_, provider) => provider.inventoriesCount,
          builder: (ctx, count, _) {
            return count > 0
                ? Badge.count(
                  count: count,
                  alignment:
                      isForIcon
                          ? AlignmentDirectional.topEnd
                          : AlignmentDirectional.centerEnd,
                  offset:
                      isForIcon
                          ? null
                          : const Offset(
                            24,
                            -8,
                          ), // Specific offset for text labels
                  child: child,
                )
                : child;
          },
        );
      case BadgeProviderType.nest:
        return Selector<NestProvider, int>(
          selector: (_, provider) => provider.nestsCount,
          builder: (ctx, count, _) {
            return count > 0
                ? Badge.count(
                  count: count,
                  alignment:
                      isForIcon
                          ? AlignmentDirectional.topEnd
                          : AlignmentDirectional.centerEnd,
                  offset: isForIcon ? null : const Offset(24, -8),
                  child: child,
                )
                : child;
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showInventoryExportOnboarding) {
      return InventoryExportOnboardingScreen(
        onClose: _dismissInventoryExportOnboarding,
      );
    }

    // final screenWidth = MediaQuery.sizeOf(context).width;
    final useSideNavRail = Responsive.isMediumScreen(context) || Responsive.isLargeScreen(context);  // screenWidth >= kDesktopBreakpoint;
    final useFixedNavDrawer = Responsive.isLargeScreen(context); // screenWidth >= kDesktopBreakpoint;

    // Generate NavigationRailDestinations
    List<NavigationRailDestination> railDestinations =
        _navItems.asMap().entries.map((entry) {
          _NavigationItem item = entry.value;

          return NavigationRailDestination(
            icon: _buildBadgeWrapper(
              context,
              child: Icon(item.icon),
              providerType: item.badgeProviderType,
              isForIcon: true,
            ),
            selectedIcon: _buildBadgeWrapper(
              context,
              child: Icon(item.selectedIcon),
              providerType: item.badgeProviderType,
              isForIcon: true,
            ),
            label: Text(item.labelBuilder(context)),
          );
        }).toList();

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildNavigationDrawer(context),
      body: Row(
        children: [
          if (useSideNavRail || useFixedNavDrawer)
            NavigationRail(
              scrollable: true,
              trailingAtBottom: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon:
                        Theme.of(context).brightness == Brightness.light
                            ? const Icon(Icons.settings_outlined)
                            : const Icon(Icons.settings),
                    onPressed: () => _navigateToSettings(context),
                  ),
                  IconButton(
                    icon:
                    Theme.of(context).brightness == Brightness.light
                        ? const Icon(Icons.help_outline)
                        : const Icon(Icons.help),
                    onPressed: () {
                      final locale = Localizations.localeOf(context);
                      final url = locale.languageCode == 'pt'
                          ? 'https://xolmis.app/docs/mobile/pt'
                          : 'https://xolmis.app/docs/mobile';
                      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                    },
                  ),
                ],
              ),
              groupAlignment: 0.0,
              destinations: railDestinations,
              selectedIndex: _selectedIndex,
              labelType: NavigationRailLabelType.none,
              onDestinationSelected: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),
          if (useSideNavRail || useFixedNavDrawer)
            VerticalDivider(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(_selectedIndex),
                child: _navItems[_selectedIndex].screenBuilder.call(
                  context,
                  _scaffoldKey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the drawer used on compact layouts.
  NavigationDrawer _buildNavigationDrawer(BuildContext context) {
    final headerTextColor =
        Theme.of(context).brightness == Brightness.dark
            ? Colors.black
            : Colors.white;
    final textTheme = Theme.of(context).textTheme;

    return NavigationDrawer(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (int index) {
        setState(() {
          _selectedIndex = index;
        });
        Navigator.pop(context);
      },
      header: DrawerHeader(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Xolmis',
              style:
                  textTheme.headlineSmall?.copyWith(color: headerTextColor) ??
                  TextStyle(fontSize: 30, color: headerTextColor),
            ),
            Text(
              _appVersion,
              style:
                  textTheme.bodyMedium?.copyWith(color: headerTextColor) ??
                  TextStyle(color: headerTextColor),
            ),
          ],
        ),
      ),
      footer: SafeArea(
        child: Column(
          children: [
            ListTile(
          leading:
              Theme.of(context).brightness == Brightness.light
                  ? const Icon(Icons.settings_outlined)
                  : const Icon(Icons.settings),
          title: Text(
            S.of(context).settings,
            style: textTheme.labelLarge,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24.0),
          onTap: () => _navigateToSettings(context),
        ),
            ListTile(
              leading:
              Theme.of(context).brightness == Brightness.light
                  ? const Icon(Icons.help_outline)
                  : const Icon(Icons.help),
              title: Text(
                S.of(context).onlineHelp,
                style: textTheme.labelLarge,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24.0),
              onTap: () {
                final isDrawerOpen = _scaffoldKey.currentState?.isDrawerOpen ?? false;
                if (isDrawerOpen) {
                  Navigator.of(context).pop();
                }
                final locale = Localizations.localeOf(context);
                final url = locale.languageCode == 'pt'
                    ? 'https://xolmis.app/docs/mobile/pt'
                    : 'https://xolmis.app/docs/mobile';
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              },
            ),
      ],
        ),
      ),
      children: <Widget>[
        // Generate NavigationDrawerDestinations from _navItems
        ..._navItems.asMap().entries.map((entry) {
          _NavigationItem item = entry.value;

          return NavigationDrawerDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.selectedIcon),
            label: _buildBadgeWrapper(
              context,
              child: Text(item.labelBuilder(context)),
              providerType: item.badgeProviderType,
              isForIcon: false,
            ),
          );
        }),
      ],
    );
  }

  /// Check if a species nomenclature update is necessary and run it.
  Future<void> _checkForSpeciesUpdate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Lê o ano da última atualização. O padrão é 0 para garantir que a primeira verificação sempre ocorra.
      final lastUpdateVersion = prefs.getInt('speciesUpdateVersion') ?? 0;

      if (lastUpdateVersion < kCurrentSpeciesUpdateVersion) {
        debugPrint(
            'Iniciando atualização de espécies: da versão $lastUpdateVersion para $kCurrentSpeciesUpdateVersion');

        // Injeta a instância do DatabaseHelper no serviço
        final speciesUpdater =
        SpeciesUpdateService(dbHelper: DatabaseHelper.instance);

        // Executa a atualização para o ano definido na constante
        final summary =
        await speciesUpdater.applySpeciesUpdates(kCurrentSpeciesUpdateVersion);

        // Se a atualização foi bem-sucedida (não lançou exceção), grava a nova versão.
        await prefs.setInt(
            'speciesUpdateVersion', kCurrentSpeciesUpdateVersion);

        debugPrint('Atualização de espécies para o ano $kCurrentSpeciesUpdateVersion concluída com sucesso.');
        debugPrint(summary.toString());
      } else {
        debugPrint(
            'Nenhuma atualização de espécies necessária. Versão atual: $lastUpdateVersion');
      }
    } catch (e, s) {
      // Se a atualização falhar, a versão não é gravada, e a tentativa ocorrerá na próxima inicialização.
      debugPrint('Falha crítica durante a verificação de atualização de espécies: $e\n$s');
      // Opcional: mostrar uma notificação de erro para o usuário se a falha for crítica
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            persist: true,
            showCloseIcon: true,
            content: Text(S.of(context).speciesUpgradeFailed),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
