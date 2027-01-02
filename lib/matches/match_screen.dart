
import 'package:flutter/material.dart';

import '../scoring_engine.dart';
import 'match_service.dart';

class MatchScreen extends StatefulWidget {
  final String tournamentId;

  const MatchScreen({
    super.key,
    required this.tournamentId,
  });

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  final List<MatchResult> results = [];

  final TextEditingController matchNameController =
      TextEditingController();

  final TextEditingController teamNameController =
      TextEditingController();

  final TextEditingController killsController =
      TextEditingController();

  int placement = 1;
  bool isSaving = false;

  @override
  void dispose() {
    matchNameController.dispose();
    teamNameController.dispose();
    killsController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> addTeamResult() async {
    final name = teamNameController.text.trim();
    final kills = int.tryParse(killsController.text.trim());

    if (name.isEmpty || kills == null || kills < 0) {
      showMessage('Enter a valid team name and kill count.');
      return;
    }

    if (results.any(
      (result) =>
          result.teamName.trim().toLowerCase() ==
          name.toLowerCase(),
    )) {
      showMessage('This team is already added to this match.');
      return;
    }

    setState(() {
      results.add(
        MatchResult(
          teamName: name,
          placement: placement,
          kills: kills,
        ),
      );

      teamNameController.clear();
      killsController.clear();
      placement = 1;
    });

    FocusScope.of(context).unfocus();
  }

  Future<void> saveMatch() async {
    final matchName = matchNameController.text.trim();

    if (matchName.isEmpty) {
      showMessage('Enter a match name.');
      return;
    }

    if (results.isEmpty) {
      showMessage('Add at least one team result.');
      return;
    }

    setState(() => isSaving = true);

    try {
      await MatchService.create(
        tournamentId: widget.tournamentId,
        matchName: matchName,
        results: List<MatchResult>.from(results),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Match saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);
      showMessage('Could not save match: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        title: const Text('CREATE MATCH'),
        backgroundColor: const Color(0xFF101827),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: matchNameController,
            decoration: const InputDecoration(
              labelText: 'Match Name',
              hintText: 'Example: Match 1',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'ADD TEAM RESULT',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: teamNameController,
            decoration: const InputDecoration(
              labelText: 'Team Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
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
                setState(() => placement = value);
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: killsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Total Kills',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: addTeamResult,
            icon: const Icon(Icons.add),
            label: const Text('Add Team Result'),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MATCH RESULTS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('${results.length} teams'),
            ],
          ),
          const SizedBox(height: 10),
          if (results.isEmpty)
            const Card(
              color: Color(0xFF121B2A),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No team results added yet.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...List.generate(results.length, (index) {
              final result = results[index];

              return Card(
                color: const Color(0xFF121B2A),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${result.placement}'),
                  ),
                  title: Text(result.teamName),
                  subtitle: Text(
                    'Placement: ${result.placement} | '
                    'Kills: ${result.kills}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () {
                      setState(() => results.removeAt(index));
                    },
                  ),
                ),
              );
            }),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: isSaving ? null : saveMatch,
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(isSaving ? 'Saving...' : 'SAVE MATCH'),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
