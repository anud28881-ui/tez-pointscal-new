
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'auth_screen.dart';
import 'storage_service.dart';
import 'cloud_storage_service.dart';
import 'scoring_engine.dart';
import 'app_appearance.dart';
import 'customize_screen.dart';
import 'tournaments/tournament_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ANUDEEPApp());
}

class ANUDEEPApp extends StatelessWidget {
  const ANUDEEPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ANUDEEP',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090E18),
        colorSchemeSeed: const Color(0xFF22D3EE),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// ============================================================
// MAIN APP SHELL
// ============================================================

class ANUDEEPMainShell extends StatefulWidget {
  const ANUDEEPMainShell({super.key});

  @override
  State<ANUDEEPMainShell> createState() =>
      _ANUDEEPMainShellState();
}

class _ANUDEEPMainShellState extends State<ANUDEEPMainShell> {
  late final AppAppearance appearance;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    appearance = AppAppearance();
    appearance.load();
  }

  @override
  void dispose() {
    appearance.dispose();
    super.dispose();
  }

  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void openTournamentManager() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TournamentScreen(
          appearance: appearance,
        ),
      ),
    );
  }

  void openCustomization() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomizeScreen(
          appearance: appearance,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ANUDEEPHomeScreen(
        onOpenManual: () => changeTab(1),
        onOpenAutomated: () => changeTab(2),
        onOpenTournaments: openTournamentManager,
        onOpenSettings: () => changeTab(3),
      ),
      ManualCalculatorScreen(
        appearance: appearance,
      ),
      const AutomatedScreen(),
      SettingsScreen(
        onCustomize: openCustomization,
        onOpenTournaments: openTournamentManager,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF121B2A),
        indicatorColor: const Color(0xFF22D3EE).withOpacity(0.18),
        selectedIndex: selectedIndex,
        onDestinationSelected: changeTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Manual',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Automated',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HOME DASHBOARD
// ============================================================

class ANUDEEPHomeScreen extends StatelessWidget {
  final VoidCallback onOpenManual;
  final VoidCallback onOpenAutomated;
  final VoidCallback onOpenTournaments;
  final VoidCallback onOpenSettings;

  const ANUDEEPHomeScreen({
    super.key,
    required this.onOpenManual,
    required this.onOpenAutomated,
    required this.onOpenTournaments,
    required this.onOpenSettings,
  });

  Widget dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = const Color(0xFF22D3EE),
  }) {
    return Card(
      color: const Color(0xFF121B2A),
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 27,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090E18),
        title: const Text(
          'ANUDEEP',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF123D55),
                  Color(0xFF142238),
                  Color(0xFF121B2A),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF22D3EE).withOpacity(0.4),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.sports_esports,
                  color: Color(0xFF22D3EE),
                  size: 42,
                ),
                SizedBox(height: 16),
                Text(
                  'ESPORTS MANAGEMENT',
                  style: TextStyle(
                    color: Color(0xFF22D3EE),
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Welcome to ANUDEEP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Manage tournaments, calculate match points '
                  'and organize your esports results.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'QUICK ACCESS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          dashboardCard(
            icon: Icons.emoji_events,
            title: 'Tournament Manager',
            subtitle: 'Create and manage tournaments',
            onTap: onOpenTournaments,
          ),
          const SizedBox(height: 12),
          dashboardCard(
            icon: Icons.calculate,
            title: 'Manual Calculator',
            subtitle: 'Enter team placement and kill results',
            onTap: onOpenManual,
          ),
          const SizedBox(height: 12),
          dashboardCard(
            icon: Icons.auto_awesome,
            title: 'Automated Calculator',
            subtitle: 'Open the automated result processing area',
            onTap: onOpenAutomated,
            color: Colors.purpleAccent,
          ),
          const SizedBox(height: 12),
          dashboardCard(
            icon: Icons.palette_outlined,
            title: 'Appearance Settings',
            subtitle: 'Customize themes, backgrounds and logo',
            onTap: onOpenSettings,
            color: Colors.orangeAccent,
          ),
          const SizedBox(height: 25),
          const Center(
            child: Text(
              'ANUDEEP ESPORTS',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ============================================================
// MANUAL CALCULATOR
// ============================================================

class ManualCalculatorScreen extends StatefulWidget {
  final AppAppearance appearance;

  const ManualCalculatorScreen({
    super.key,
    required this.appearance,
  });

  @override
  State<ManualCalculatorScreen> createState() =>
      _ManualCalculatorScreenState();
}

class _ManualCalculatorScreenState
    extends State<ManualCalculatorScreen> {
  final List<MatchResult> results = [];

  AppAppearance get appearance => widget.appearance;

  ScoringConfig config = ScoringConfig();

  bool isLoading = true;
  bool isSaving = false;
  bool hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    loadSavedData();
  }

  Future<void> loadSavedData() async {
    try {
      final localResults = await StorageService.loadResults();
      final localConfig = await StorageService.loadConfig();

      List<MatchResult> finalResults = localResults;
      ScoringConfig finalConfig = localConfig;

      try {
        final cloudResults = await CloudStorageService.loadResults();
        final cloudConfig = await CloudStorageService.loadConfig();

        if (cloudResults != null) {
          finalResults = cloudResults;
        }

        if (cloudConfig != null) {
          finalConfig = cloudConfig;
        }

        debugPrint('ANUDEEP cloud restore completed.');
      } catch (e) {
        debugPrint('Cloud restore unavailable: $e');
      }

      if (!mounted) return;

      setState(() {
        results
          ..clear()
          ..addAll(finalResults);

        config = finalConfig;
        isLoading = false;
        hasUnsavedChanges = false;
      });
    } catch (e) {
      debugPrint('Data restore error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not restore saved data.'),
        ),
      );
    }
  }

  Future<void> saveAppData() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      await StorageService.saveResults(results);
      await StorageService.saveConfig(config);

      try {
        await CloudStorageService.saveResults(results);
        await CloudStorageService.saveConfig(config);

        if (!mounted) return;

        setState(() {
          hasUnsavedChanges = false;
          isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ANUDEEP: Data saved locally and to cloud!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } catch (cloudError) {
        debugPrint('Cloud backup failed: $cloudError');

        if (!mounted) return;

        setState(() {
          isSaving = false;
          hasUnsavedChanges = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Saved on device, but cloud backup failed. '
              'Press SAVE to retry.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Local save failed: $e');

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save data. Please try again.'),
        ),
      );
    }
  }

  Future<void> openCustomization() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomizeScreen(
          appearance: appearance,
        ),
      ),
    );
  }

  void openTournamentManager() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TournamentScreen(
          appearance: appearance,
        ),
      ),
    );
  }

  Future<void> addResult() async {
    final nameController = TextEditingController();
    final killsController = TextEditingController();

    int placement = 1;

    final result = await showDialog<MatchResult>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Match Result'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Team Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: placement,
                      decoration: const InputDecoration(
                        labelText: 'Placement',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(
                        50,
                        (index) => DropdownMenuItem(
                          value: index + 1,
                          child: Text('Position ${index + 1}'),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            placement = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: killsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total Kills',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final kills = int.tryParse(
                      killsController.text.trim(),
                    );

                    if (name.isEmpty || kills == null || kills < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Enter a team name and valid kills.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      MatchResult(
                        teamName: name,
                        placement: placement,
                        kills: kills,
                      ),
                    );
                  },
                  child: const Text('Add Result'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    killsController.dispose();

    if (result != null && mounted) {
      setState(() {
        results.add(result);
        hasUnsavedChanges = true;
      });
    }
  }

  Future<void> editScoringRules() async {
    final killController = TextEditingController(
      text: config.killPoint.toString(),
    );

    final placementController = TextEditingController(
      text: List.generate(
        10,
        (i) => config.placementPoints[i + 1] ?? 0,
      ).join(','),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Scoring Settings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: killController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Points Per Kill',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: placementController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Placement Points (1st to 10th)',
                    helperText:
                        'Enter 10 numbers separated by commas',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final killPoint = int.tryParse(
                  killController.text.trim(),
                );

                final points = placementController.text
                    .split(',')
                    .map((value) => int.tryParse(value.trim()))
                    .toList();

                if (killPoint == null ||
                    killPoint < 0 ||
                    points.length != 10 ||
                    points.any(
                      (value) => value == null || value < 0,
                    )) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter valid scoring values.'),
                    ),
                  );
                  return;
                }

                setState(() {
                  config = ScoringConfig(
                    killPoint: killPoint,
                    placementPoints: {
                      for (int i = 0; i < 10; i++)
                        i + 1: points[i]!,
                    },
                  );

                  hasUnsavedChanges = true;
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Apply Rules'),
            ),
          ],
        );
      },
    );

    killController.dispose();
    placementController.dispose();
  }

  Widget buildTournamentHeader() {
    final logo = appearance.logoPath;

    return Column(
      children: [
        if (logo != null && File(logo).existsSync())
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Image.file(
              File(logo),
              height: 65,
              fit: BoxFit.contain,
            ),
          ),
        Text(
          'ANUDEEP ESPORTS PRESENTS',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(appearance.textColor),
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'OVERALL STANDINGS',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(appearance.textColor),
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget tableCell(
    String value,
    double width, {
    required Color background,
    Color? foreground,
    bool bold = false,
    double height = 54,
  }) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(
          color: Colors.white.withOpacity(0.35),
          width: 0.6,
        ),
      ),
      child: Text(
        value,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: foreground ?? Color(appearance.textColor),
          fontSize: 12,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
        ),
      ),
    );
  }

  Widget buildLeaderboard(List<TeamStanding> standings) {
    const widths = [
      55.0,
      150.0,
      110.0,
      105.0,
      110.0,
    ];

    const headers = [
      'RANK',
      'TEAM NAME',
      'PLACEMENT\nPOINTS',
      'KILLS POINTS',
      'TOTAL POINTS',
    ];

    final rowCount =
        standings.length < 12 ? 12 : standings.length;

    final backgroundPath = appearance.tableBackgroundPath;

    final hasBackground = backgroundPath != null &&
        File(backgroundPath).existsSync();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Color(appearance.tableBaseColor),
        image: hasBackground
            ? DecorationImage(
                image: FileImage(File(backgroundPath)),
                fit: BoxFit.cover,
              )
            : null,
        border: Border.all(
          color: Color(appearance.accentColor),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          buildTournamentHeader(),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              children: [
                Row(
                  children: List.generate(
                    5,
                    (i) => tableCell(
                      headers[i],
                      widths[i],
                      background: Color(appearance.headerColor),
                      bold: true,
                      height: 48,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                ...List.generate(rowCount, (index) {
                  final hasTeam = index < standings.length;
                  final team = hasTeam ? standings[index] : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      children: [
                        tableCell(
                          (index + 1).toString().padLeft(2, '0'),
                          widths[0],
                          background: Color(appearance.rowColor)
                              .withOpacity(0.88),
                          bold: true,
                        ),
                        tableCell(
                          team?.teamName ?? '—',
                          widths[1],
                          background: Color(appearance.rowColor)
                              .withOpacity(0.88),
                          bold: true,
                        ),
                        tableCell(
                          hasTeam ? '${team!.placementPoints}' : '—',
                          widths[2],
                          background: Color(appearance.rowColor)
                              .withOpacity(0.88),
                        ),
                        tableCell(
                          hasTeam ? '${team!.killPoints}' : '—',
                          widths[3],
                          background: Color(appearance.rowColor)
                              .withOpacity(0.88),
                        ),
                        tableCell(
                          hasTeam ? '${team!.totalPoints}' : '—',
                          widths[4],
                          background: Color(appearance.accentColor),
                          bold: true,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMatchHistory() {
    if (results.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'No match results added yet.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Column(
      children: List.generate(results.length, (index) {
        final result = results[index];

        return Card(
          color: const Color(0xFF121B2A),
          child: ListTile(
            title: Text(result.teamName),
            subtitle: Text(
              'Placement: ${result.placement} | '
              'Kills: ${result.kills} | '
              'Total: ${result.calculateTotal(config)}',
            ),
            trailing: IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
              onPressed: () {
                setState(() {
                  results.removeAt(index);
                  hasUnsavedChanges = true;
                });
              },
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF090E18),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final standings = ScoringEngine.calculateOverall(
      results,
      config,
    );

    return AnimatedBuilder(
      animation: appearance,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF090E18),
          appBar: AppBar(
            backgroundColor: const Color(0xFF090E18),
            foregroundColor: Colors.white,
            title: const Text(
              'ANUDEEP MANUAL',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: openTournamentManager,
                icon: const Icon(Icons.emoji_events),
                tooltip: 'Tournament Manager',
              ),
              IconButton(
                onPressed: openCustomization,
                icon: const Icon(Icons.palette_outlined),
                tooltip: 'Customize Leaderboard',
              ),
              IconButton(
                onPressed: editScoringRules,
                icon: const Icon(Icons.settings),
                tooltip: 'Scoring Settings',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: addResult,
            icon: const Icon(Icons.add),
            label: const Text('Add Result'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              buildLeaderboard(standings),
              const SizedBox(height: 22),
              const Text(
                'SCORING SETTINGS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    label: Text('Kill: ${config.killPoint}'),
                  ),
                  ...List.generate(
                    10,
                    (i) => Chip(
                      label: Text(
                        '${i + 1}: '
                        '${config.placementPoints[i + 1] ?? 0}',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'MATCH HISTORY',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              buildMatchHistory(),
              const SizedBox(height: 90),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: const BoxDecoration(
                color: Color(0xFF121B2A),
                border: Border(
                  top: BorderSide(
                    color: Color(0xFF263449),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasUnsavedChanges)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'You have unsaved changes',
                        style: TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 12,
                        ),
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'All changes saved',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: isSaving ? null : saveAppData,
                      icon: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        isSaving ? 'SAVING...' : 'SAVE',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// AUTOMATED CALCULATOR
// ============================================================

class AutomatedScreen extends StatelessWidget {
  const AutomatedScreen({super.key});

  Widget featureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      color: const Color(0xFF121B2A),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Icon(
          icon,
          color: const Color(0xFF22D3EE),
          size: 30,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            description,
            style: const TextStyle(color: Colors.white60),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090E18),
        title: const Text(
          'AUTOMATED CALCULATOR',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(
            Icons.auto_awesome,
            color: Color(0xFF22D3EE),
            size: 60,
          ),
          const SizedBox(height: 15),
          const Text(
            'AI RESULT PROCESSING',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'The automated calculator workspace.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 25),
          featureCard(
            icon: Icons.image_outlined,
            title: 'Screenshot Result Reading',
            description:
                'Upload match result screenshots for text extraction.',
          ),
          featureCard(
            icon: Icons.groups_outlined,
            title: 'Team and Player List',
            description:
                'Prepare team and player information for result matching.',
          ),
          featureCard(
            icon: Icons.psychology_outlined,
            title: 'AI Result Verification',
            description:
                'Review extracted information before calculating points.',
          ),
          featureCard(
            icon: Icons.calculate_outlined,
            title: 'Automatic Point Calculation',
            description:
                'Calculate placement points, kill points and total points.',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.orangeAccent.withOpacity(0.5),
              ),
            ),
            child: const Text(
              'Automated OCR and AI processing are not connected yet. '
              'This screen is the workspace for that next development '
              'step; it does not currently read screenshots.',
              style: TextStyle(
                color: Colors.orangeAccent,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SETTINGS
// ============================================================

class SettingsScreen extends StatelessWidget {
  final VoidCallback onCustomize;
  final VoidCallback onOpenTournaments;

  const SettingsScreen({
    super.key,
    required this.onCustomize,
    required this.onOpenTournaments,
  });

  Widget settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF121B2A),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: const Color(0xFF22D3EE),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white60),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.white54,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090E18),
        title: const Text(
          'SETTINGS',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'APP CUSTOMIZATION',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          settingsTile(
            icon: Icons.palette_outlined,
            title: 'Themes and Appearance',
            subtitle: 'Change colors and leaderboard themes',
            onTap: onCustomize,
          ),
          settingsTile(
            icon: Icons.image_outlined,
            title: 'Backgrounds and Logo',
            subtitle: 'Manage leaderboard backgrounds and logo',
            onTap: onCustomize,
          ),
          const SizedBox(height: 24),
          const Text(
            'TOURNAMENT MANAGEMENT',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          settingsTile(
            icon: Icons.emoji_events_outlined,
            title: 'Tournament Manager',
            subtitle: 'Create, edit and manage tournaments',
            onTap: onOpenTournaments,
          ),
          const SizedBox(height: 25),
          const Center(
            child: Text(
              'ANUDEEP ESPORTS',
              style: TextStyle(
                color: Colors.white38,
                letterSpacing: 2,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
