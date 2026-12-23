
import 'package:flutter/material.dart';
import 'scoring_engine.dart';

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
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF22D3EE),
        useMaterial3: true,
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

  ScoringConfig config = ScoringConfig();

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
                        labelText: 'Team name',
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
                          setDialogState(() => placement = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: killsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total kills',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final kills =
                        int.tryParse(killsController.text.trim());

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

    if (result != null) {
      setState(() => results.add(result));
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
                    labelText: 'Points per kill',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: placementController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Placement points (1st to 10th)',
                    helperText: 'Enter 10 numbers separated by commas',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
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
                    points.any((value) => value == null || value! < 0)) {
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

  @override
  Widget build(BuildContext context) {
    final standings =
        ScoringEngine.calculateOverall(results, config);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TEZ POINTSCAL',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: editScoringRules,
            icon: const Icon(Icons.settings),
            tooltip: 'Scoring settings',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addResult,
        icon: const Icon(Icons.add),
        label: const Text('Add Result'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MANUAL TOURNAMENT CALCULATOR',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF22D3EE),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Teams: ${standings.length}'),
                  Text('Match entries: ${results.length}'),
                  Text('Points per kill: ${config.killPoint}'),
                  const SizedBox(height: 8),
                  const Text(
                    'Placement points: 1st to 10th',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Wrap(
                    spacing: 8,
                    children: List.generate(
                      10,
                      (i) => Chip(
                        label: Text(
                          '${i + 1}: ${config.placementPoints[i + 1] ?? 0}',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'OVERALL STANDINGS',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (standings.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No match results yet.\nTap Add Result to begin.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            ...List.generate(standings.length, (index) {
              final team = standings[index];

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title: Text(
                    team.teamName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Matches: ${team.matches}  |  '
                    'Booyahs: ${team.booyahs}\n'
                    'Place: ${team.placementPoints}  |  '
                    'Kills: ${team.killPoints}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    '${team.totalPoints}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF22D3EE),
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          const Text(
            'MATCH HISTORY',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          ...List.generate(results.length, (index) {
            final result = results[index];

            return Card(
              child: ListTile(
                title: Text(result.teamName),
                subtitle: Text(
                  'Placement: ${result.placement}  |  '
                  'Kills: ${result.kills}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() => results.removeAt(index));
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

