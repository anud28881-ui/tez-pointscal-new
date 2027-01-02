
import 'package:flutter/material.dart';

import 'tournament_model.dart';
import 'tournament_service.dart';
import 'tournament_details_screen.dart';
import '../scoring_engine.dart';
import '../app_appearance.dart';

class TournamentScreen extends StatefulWidget {
  final AppAppearance appearance;

  const TournamentScreen({
    super.key,
    required this.appearance,
  });

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> {
  List<TournamentModel> tournaments = [];

  bool isLoading = true;
  bool isCreating = false;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    loadTournaments();
  }

  Future<void> loadTournaments() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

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
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<String?> showTournamentNameDialog({
    required String title,
    required String buttonText,
    String initialName = '',
  }) async {
    final controller = TextEditingController(text: initialName);

    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Tournament Name',
              hintText: 'Example: ANUDEEP Championship',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              final name = value.trim();

              if (name.isNotEmpty) {
                Navigator.pop(dialogContext, name);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();

                if (name.isEmpty) return;

                Navigator.pop(dialogContext, name);
              },
              child: Text(buttonText),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> createTournament() async {
    if (isCreating || isProcessing) return;

    final name = await showTournamentNameDialog(
      title: 'Create Tournament',
      buttonText: 'Create',
    );

    if (!mounted || name == null || name.trim().isEmpty) return;

    setState(() {
      isCreating = true;
      isProcessing = true;
    });

    try {
      final id = await TournamentService.create(
        name: name.trim(),
        config: ScoringConfig(),
      );

      final data = await TournamentService.loadAll();

      if (!mounted) return;

      setState(() {
        tournaments = data;
      });

      showMessage('Tournament created successfully.');

      TournamentModel? createdTournament;

      for (final item in data) {
        if (item.id == id) {
          createdTournament = item;
          break;
        }
      }

      if (createdTournament != null) {
        await openTournament(createdTournament);
      }
    } catch (e) {
      showMessage('Tournament creation failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          isCreating = false;
          isProcessing = false;
        });
      }
    }
  }

  Future<void> openTournament(TournamentModel tournament) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TournamentDetailsScreen(
          tournament: tournament,
          appearance: widget.appearance,
        ),
      ),
    );

    if (mounted) {
      await loadTournaments();
    }
  }

  Future<void> renameTournament(TournamentModel tournament) async {
    if (isProcessing) return;

    final name = await showTournamentNameDialog(
      title: 'Rename Tournament',
      buttonText: 'Save',
      initialName: tournament.name,
    );

    if (!mounted || name == null || name.trim().isEmpty) return;

    if (name.trim() == tournament.name) return;

    setState(() => isProcessing = true);

    try {
      await TournamentService.rename(
        tournamentId: tournament.id,
        name: name.trim(),
      );

      await loadTournaments();

      if (mounted) {
        showMessage('Tournament renamed successfully.');
      }
    } catch (e) {
      showMessage('Rename failed: $e');
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Future<void> deleteTournament(TournamentModel tournament) async {
    if (isProcessing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Tournament?'),
        content: Text(
          'Delete "${tournament.name}" and its saved matches? '
          'This action cannot be undone.',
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

    if (!mounted || confirmed != true) return;

    setState(() => isProcessing = true);

    try {
      await TournamentService.delete(tournament.id);

      await loadTournaments();

      if (mounted) {
        showMessage('Tournament deleted successfully.');
      }
    } catch (e) {
      showMessage('Delete failed: $e');
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Widget buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 64,
              color: Colors.white54,
            ),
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
    );
  }

  Widget buildTournamentList() {
    return RefreshIndicator(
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF26364D),
                child: Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                ),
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
                enabled: !isProcessing,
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
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: 10),
                        Text('Rename'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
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
            tooltip: 'Refresh tournaments',
            onPressed: isLoading || isProcessing
                ? null
                : loadTournaments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isCreating || isProcessing
            ? null
            : createTournament,
        icon: isCreating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.add),
        label: const Text('Create Tournament'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : tournaments.isEmpty
              ? buildEmptyState()
              : buildTournamentList(),
    );
  }
}
