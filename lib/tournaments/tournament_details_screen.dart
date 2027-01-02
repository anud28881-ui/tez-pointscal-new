
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

import 'tournament_model.dart';
import 'tournament_service.dart';

import '../matches/match_screen.dart';
import '../matches/match_service.dart';
import '../matches/match_model.dart';

import '../standings/standings_screen.dart';
import '../poster/standings_poster_generator.dart';
import '../scoring_engine.dart';
import '../app_appearance.dart';

class TournamentDetailsScreen extends StatefulWidget {
  final TournamentModel tournament;
  final AppAppearance appearance;

  const TournamentDetailsScreen({
    super.key,
    required this.tournament,
    required this.appearance,
  });

  @override
  State<TournamentDetailsScreen> createState() =>
      _TournamentDetailsScreenState();
}

class _TournamentDetailsScreenState
    extends State<TournamentDetailsScreen> {
  ScoringConfig? config;
  List<MatchModel> matches = [];

  bool isLoading = true;
  bool isExportingPoster = false;
  bool isSavingRules = false;
  bool isDeletingMatch = false;

  @override
  void initState() {
    super.initState();
    loadTournamentData();
  }

  Future<void> loadTournamentData() async {
    try {
      final loadedConfig =
          await TournamentService.loadConfig(
        widget.tournament.id,
      );

      final loadedMatches =
          await MatchService.loadAll(
        widget.tournament.id,
      );

      if (!mounted) return;

      setState(() {
        config = loadedConfig ?? ScoringConfig();
        matches = loadedMatches;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
      showMessage('Could not load tournament: $e');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> createMatch() async {
    if (isLoading || isDeletingMatch) return;

    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MatchScreen(
          tournamentId: widget.tournament.id,
        ),
      ),
    );

    if (!mounted) return;

    if (created == true) {
      await loadTournamentData();
    }
  }

  Future<void> openStandings() async {
    if (config == null || matches.isEmpty) {
      showMessage(
        'Add matches before viewing standings.',
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StandingsScreen(
          tournament: widget.tournament,
          matches: matches,
          config: config!,
        ),
      ),
    );
  }

  Future<void> exportStandingsPoster() async {
    if (config == null || isExportingPoster) return;

    if (matches.isEmpty) {
      showMessage(
        'Add matches before exporting standings.',
      );
      return;
    }

    setState(() => isExportingPoster = true);

    try {
      final file = await StandingsPosterGenerator.generate(
        tournament: widget.tournament,
        matches: matches,
        config: config!,
        appearance: widget.appearance,
      );

      if (!mounted) return;

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(file.path),
          ],
          text:
              '${widget.tournament.name} - ANUDEEP Tournament Standings',
        ),
      );
    } catch (e) {
      showMessage('Poster export failed: $e');
    } finally {
      if (mounted) {
        setState(() => isExportingPoster = false);
      }
    }
  }

  Future<void> editScoring() async {
    if (isSavingRules) return;

    final current = config ?? ScoringConfig();

    final killController = TextEditingController(
      text: current.killPoint.toString(),
    );

    final placementController = TextEditingController(
      text: List.generate(
        10,
        (i) => current.placementPoints[i + 1] ?? 0,
      ).join(','),
    );

    ScoringConfig? updated;

    try {
      updated = await showDialog<ScoringConfig>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Tournament Scoring Rules'),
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
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText:
                        'Placement points (1st to 10th)',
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
                final kill = int.tryParse(
                  killController.text.trim(),
                );

                final points = placementController.text
                    .split(',')
                    .map((v) => int.tryParse(v.trim()))
                    .toList();

                if (kill == null ||
                    kill < 0 ||
                    points.length != 10 ||
                    points.any(
                      (v) => v == null || v < 0,
                    )) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter valid scoring values.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  ScoringConfig(
                    killPoint: kill,
                    placementPoints: {
                      for (int i = 0; i < 10; i++)
                        i + 1: points[i]!,
                    },
                  ),
                );
              },
              child: const Text('Save Rules'),
            ),
          ],
        ),
      );
    } finally {
      killController.dispose();
      placementController.dispose();
    }

    if (!mounted || updated == null) return;

    setState(() => isSavingRules = true);

    try {
      await TournamentService.saveConfig(
        tournamentId: widget.tournament.id,
        config: updated,
      );

      if (!mounted) return;

      setState(() => config = updated);

      showMessage(
        'Tournament scoring rules saved.',
      );
    } catch (e) {
      showMessage(
        'Could not save scoring rules: $e',
      );
    } finally {
      if (mounted) {
        setState(() => isSavingRules = false);
      }
    }
  }

  Future<void> deleteMatch(MatchModel match) async {
    if (isDeletingMatch) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Match?'),
        content: Text(
          'Delete "${match.matchName}" and its results?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    setState(() => isDeletingMatch = true);

    try {
      await MatchService.delete(
        tournamentId: widget.tournament.id,
        matchId: match.id,
      );

      await loadTournamentData();

      if (mounted) {
        showMessage('Match deleted successfully.');
      }
    } catch (e) {
      showMessage('Could not delete match: $e');
    } finally {
      if (mounted) {
        setState(() => isDeletingMatch = false);
      }
    }
  }

  Widget buildDashboard() {
    return Card(
      color: const Color(0xFF121B2A),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TOURNAMENT DASHBOARD',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tournament: ${widget.tournament.name}',
            ),
            Text('Matches: ${matches.length}'),
            Text(
              'Points per kill: ${config?.killPoint ?? 1}',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: isSavingRules
                      ? null
                      : editScoring,
                  icon: const Icon(Icons.settings),
                  label: const Text('Scoring Rules'),
                ),
                FilledButton.icon(
                  onPressed: openStandings,
                  icon: const Icon(Icons.leaderboard),
                  label: const Text('Standings'),
                ),
                FilledButton.icon(
                  onPressed: config == null ||
                          isExportingPoster
                      ? null
                      : exportStandingsPoster,
                  icon: isExportingPoster
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.image),
                  label: Text(
                    isExportingPoster
                        ? 'Generating...'
                        : 'Export Poster',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMatchList() {
    if (matches.isEmpty) {
      return const Card(
        color: Color(0xFF121B2A),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'No matches yet. Add your first match.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      children: matches.map((match) {
        return Card(
          color: const Color(0xFF121B2A),
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.sports_esports),
            ),
            title: Text(match.matchName),
            subtitle: Text(
              '${match.results.length} team results',
            ),
            trailing: IconButton(
              tooltip: 'Delete match',
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
              onPressed: isDeletingMatch
                  ? null
                  : () => deleteMatch(match),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        title: Text(widget.tournament.name),
        backgroundColor: const Color(0xFF101827),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: isLoading
                ? null
                : loadTournamentData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadTournamentData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  buildDashboard(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'MATCHES',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: isDeletingMatch
                            ? null
                            : createMatch,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Match'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  buildMatchList(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }
}
