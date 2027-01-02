
import 'package:flutter/material.dart';

import 'tournament_model.dart';
import 'tournament_service.dart';
import 'tournament_details_screen.dart';
import '../scoring_engine.dart';

class TournamentScreen extends StatefulWidget {
  const TournamentScreen({super.key});

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> {
  List<TournamentModel> tournaments = [];
  bool isLoading = true;
  bool isCreating = false;

  @override
  void initState() {
    super.initState();
    loadTournaments();
  }

  Future<void> loadTournaments() async {
    try {
      final data = await TournamentService.loadAll();

      if (!mounted) return;

      setState(() {
        tournaments = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('Could not load tournaments: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> createTournament() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create Tournament'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Tournament Name',
            hintText: 'Example: ANUDEEP Championship',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isEmpty) return;
              Navigator.pop(dialogContext, value);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (name == null || name.trim().isEmpty || isCreating) return;

    setState(() => isCreating = true);

    try {
      final id = await TournamentService.create(
        name: name.trim(),
        config: ScoringConfig(),
      );

      await loadTournaments();

      if (!mounted) return;

      showMessage('Tournament created successfully.');

      final tournament = tournaments.where((item) => item.id == id);

      if (tournament.isNotEmpty) {
        openTournament(tournament.first);
      }
    } catch (e) {
      showMessage('Tournament creation failed: $e');
    } finally {
      if (mounted) setState(() => isCreating = false);
    }
  }

  Future<void> openTournament(TournamentModel tournament) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TournamentDetailsScreen(
          tournament: tournament,
        ),
      ),
    );

    await loadTournaments();
  }

  Future<void> renameTournament(TournamentModel tournament) async {
    final controller = TextEditingController(text: tournament.name);

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename Tournament'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'New Tournament Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) {
                Navigator.pop(dialogContext, value);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (name == null) return;

    try {
      await TournamentService.rename(tournament.id, name);
      await loadTournaments();
      if (mounted) showMessage('Tournament renamed.');
    } catch (e) {
      if (mounted) showMessage('Rename failed: $e');
    }
  }

  Future<void> deleteTournament(TournamentModel tournament) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Tournament?'),
        content: Text(
          'Delete "${tournament.name}" and its saved matches?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await TournamentService.delete(tournament.id);
      await loadTournaments();
      if (mounted) showMessage('Tournament deleted.');
    } catch (e) {
      if (mounted) showMessage('Delete failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        title: const Text('ANUDEEP TOURNAMENTS'),
        backgroundColor: const Color(0xFF101827),
        actions: [
          IconButton(
            onPressed: loadTournaments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isCreating ? null : createTournament,
        icon: isCreating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
        label: const Text('Create Tournament'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tournaments.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.emoji_events_outlined, size: 64),
                        SizedBox(height: 16),
                        Text(
                          'No tournaments created yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 17),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Create your first tournament using the button below.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadTournaments,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: tournaments.length,
                    itemBuilder: (context, index) {
                      final tournament = tournaments[index];

                      return Card(
                        color: const Color(0xFF121B2A),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.emoji_events),
                          ),
                          title: Text(
                            tournament.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            tournament.createdAt == null
                                ? 'Tournament'
                                : 'Created: ${tournament.createdAt!.toLocal()}',
                          ),
                          onTap: () => openTournament(tournament),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'rename') {
                                renameTournament(tournament);
                              } else if (value == 'delete') {
                                deleteTournament(tournament);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'rename',
                                child: Text('Rename'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
