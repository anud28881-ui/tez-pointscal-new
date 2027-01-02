
import 'dart:io';

import 'package:flutter/material.dart';

import 'storage_service.dart';
import 'cloud_storage_service.dart';
import 'scoring_engine.dart';
import 'app_appearance.dart';
import 'customize_screen.dart';
import 'tournaments/tournament_screen.dart';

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
    String value, {
    required int flex,
    required Color background,
    required double fontSize,
    bool bold = false,
    double height = 54,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          // Fully opaque cells hide any text in the background image.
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
            color: Color(appearance.textColor),
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget buildLeaderboard(List<TeamStanding> standings) {
    final backgroundPath = appearance.tableBackgroundPath;

    final hasBackground = backgroundPath != null &&
        File(backgroundPath).existsSync();

    final rowCount =
        standings.length < 12 ? 12 : standings.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth - 16;
        final smallScreen = availableWidth < 360;

        final headerFont = smallScreen ? 8.0 : 10.0;
        final rowFont = smallScreen ? 10.0 : 12.0;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          clipBehavior: Clip.antiAlias,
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

              // Responsive columns: all five fit the available width.
              Row(
                children: [
                  tableCell(
                    'RANK',
                    flex: 12,
                    background: Color(appearance.headerColor),
                    fontSize: headerFont,
                    bold: true,
                    height: 48,
                  ),
                  tableCell(
                    'TEAM NAME',
                    flex: 28,
                    background: Color(appearance.headerColor),
                    fontSize: headerFont,
                    bold: true,
                    height: 48,
                  ),
                  tableCell(
                    'PLACEMENT\nPOINTS',
                    flex: 20,
                    background: Color(appearance.headerColor),
                    fontSize: headerFont,
                    bold: true,
                    height: 48,
                  ),
                  tableCell(
                    'KILLS\nPOINTS',
                    flex: 18,
                    background: Color(appearance.headerColor),
                    fontSize: headerFont,
                    bold: true,
                    height: 48,
                  ),
                  tableCell(
                    'TOTAL\nPOINTS',
                    flex: 22,
                    background: Color(appearance.headerColor),
                    fontSize: headerFont,
                    bold: true,
                    height: 48,
                  ),
                ],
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
                        flex: 12,
                        background: Color(appearance.rowColor),
                        fontSize: rowFont,
                        bold: true,
                      ),
                      tableCell(
                        team?.teamName ?? '—',
                        flex: 28,
                        background: Color(appearance.rowColor),
                        fontSize: rowFont,
                        bold: true,
                      ),
                      tableCell(
                        hasTeam ? '${team!.placementPoints}' : '—',
                        flex: 20,
                        background: Color(appearance.rowColor),
                        fontSize: rowFont,
                      ),
                      tableCell(
                        hasTeam ? '${team!.killPoints}' : '—',
                        flex: 18,
                        background: Color(appearance.rowColor),
                        fontSize: rowFont,
                      ),
                      tableCell(
                        hasTeam ? '${team!.totalPoints}' : '—',
                        flex: 22,
                        background: Color(appearance.accentColor),
                        fontSize: rowFont,
                        bold: true,
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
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
