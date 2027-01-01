
import 'dart:io';

import 'package:flutter/material.dart';

import 'scoring_engine.dart';
import 'app_appearance.dart';
import 'customize_screen.dart';

void main() {
  runApp(const TezPointScalApp());
}

class TezPointScalApp extends StatelessWidget {
  const TezPointScalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TEZ POINTSCAL',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF22D3EE),
        scaffoldBackgroundColor: const Color(0xFF090E18),
      ),
      home: const ManualCalculatorScreen(),
    );
  }
}

class ManualCalculatorScreen extends StatefulWidget {
  const ManualCalculatorScreen({super.key});

  @override
  State<ManualCalculatorScreen> createState() =>
      _ManualCalculatorScreenState();
}

class _ManualCalculatorScreenState
    extends State<ManualCalculatorScreen> {
  final List<MatchResult> results = [];

  final AppAppearance appearance = AppAppearance();

  ScoringConfig config = ScoringConfig();

  @override
  void initState() {
    super.initState();
    appearance.load();
  }

  @override
  void dispose() {
    appearance.dispose();
    super.dispose();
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
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final kills =
                        int.tryParse(killsController.text.trim());

                    if (name.isEmpty ||
                        kills == null ||
                        kills < 0) {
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

    if (result != null) {
      setState(() {
        results.add(result);
      });
    }
  }

  Future<void> editScoringRules() async {
    final killController =
        TextEditingController(text: config.killPoint.toString());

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
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final killPoint =
                    int.tryParse(killController.text.trim());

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
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('Save Rules'),
            ),
          ],
        );
      },
    );

    killController.dispose();
    placementController.dispose();
  }

  Color get textColor {
    return Color(appearance.backgroundColor).computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;
  }

  Widget buildTournamentHeader() {
    final logo = appearance.logoPath;

    return Column(
      children: [
        if (logo != null && File(logo).existsSync())
          Image.file(
            File(logo),
            height: 75,
            width: 130,
            fit: BoxFit.contain,
          ),
        const Text(
          'TEZ ESPORTS PRESENTS',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'OVERALL\nSTANDINGS',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 29,
            height: 1,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 220,
          height: 9,
          decoration: BoxDecoration(
            color: Color(appearance.accentColor),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }

  Widget buildLeaderboard(List<TeamStanding> standings) {
    final rowCount =
        standings.length < 12 ? 12 : standings.length;

    const widths = [55.0, 150.0, 105.0, 100.0, 110.0];
    const headers = [
      'RANK',
      'TEAM NAME',
      'PLACEMENT\nPOINTS',
      'KILLS POINTS',
      'TOTAL POINTS',
    ];

    Widget tableCell(
      String value,
      double width, {
      Color? color,
      bool bold = false,
      Color? background,
    }) {
      return Container(
        width: width,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          border: Border(
            right: BorderSide(
              color: Colors.white.withOpacity(0.35),
              width: 1,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color ?? Colors.white,
              fontWeight:
                  bold ? FontWeight.w900 : FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        children: [
          Row(
            children: List.generate(
              5,
              (i) => tableCell(
                headers[i],
                widths[i],
                bold: true,
                background: Colors.black,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 3),
          ...List.generate(rowCount, (index) {
            final hasTeam = index < standings.length;

            final team = hasTeam ? standings[index] : null;

            final placementPoints =
                team?.placementPoints ?? 0;
            final killPoints = team?.killPoints ?? 0;
            final totalPoints = team?.totalPoints ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  tableCell(
                    (index + 1).toString().padLeft(2, '0'),
                    widths[0],
                    bold: true,
                    background: Colors.black,
                  ),
                  tableCell(
                    team?.teamName ?? '—',
                    widths[1],
                    bold: true,
                    background: Colors.black,
                  ),
                  tableCell(
                    hasTeam ? '$placementPoints' : '—',
                    widths[2],
                    background: Colors.black,
                  ),
                  tableCell(
                    hasTeam ? '$killPoints' : '—',
                    widths[3],
                    background: Colors.black,
                  ),
                  tableCell(
                    hasTeam ? '$totalPoints' : '—',
                    widths[4],
                    bold: true,
                    background: Color(appearance.accentColor),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget buildMatchHistory() {
    if (results.isEmpty) {
      return const Text('No match results added yet.');
    }

    return Column(
      children: List.generate(results.length, (index) {
        final result = results[index];

        return Card(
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
    final standings =
        ScoringEngine.calculateOverall(results, config);

    return AnimatedBuilder(
      animation: appearance,
      builder: (context, child) {
        final background = appearance.backgroundPath;
        final hasBackground = background != null &&
            File(background).existsSync();

        return Scaffold(
          backgroundColor:
              Color(appearance.backgroundColor),
          appBar: AppBar(
            backgroundColor: Colors.black.withOpacity(0.85),
            foregroundColor: Colors.white,
            title: const Text(
              'TEZ POINTSCAL',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: openCustomization,
                icon: const Icon(Icons.palette_outlined),
                tooltip: 'Customize App',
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
          body: Stack(
            children: [
              Positioned.fill(
                child: hasBackground
                    ? Image.file(
                        File(background),
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: Color(
                          appearance.backgroundColor,
                        ),
                      ),
              ),
              Positioned.fill(
                child: Container(
                  color: Color(
                    appearance.backgroundColor,
                  ).withOpacity(0.16),
                ),
              ),
              ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  buildTournamentHeader(),
                  const SizedBox(height: 20),

                  buildLeaderboard(standings),

                  const SizedBox(height: 24),

                  Text(
                    'SCORING SETTINGS',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        label: Text(
                          'Kill: ${config.killPoint}',
                        ),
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

                  const SizedBox(height: 24),

                  Text(
                    'MATCH HISTORY',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),

                  buildMatchHistory(),

                  const SizedBox(height: 90),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
