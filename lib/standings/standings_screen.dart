
import 'package:flutter/material.dart';

import '../scoring_engine.dart';
import '../tournaments/tournament_model.dart';
import '../matches/match_model.dart';

class StandingsScreen extends StatelessWidget {
  final TournamentModel tournament;
  final List<MatchModel> matches;
  final ScoringConfig config;

  const StandingsScreen({
    super.key,
    required this.tournament,
    required this.matches,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final allResults = matches
        .expand((match) => match.results)
        .toList();

    final standings = ScoringEngine.calculateOverall(
      allResults,
      config,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Overall Standings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tournament.name,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${matches.length} Matches • '
              '${standings.length} Teams',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: standings.isEmpty
                  ? const Center(
                      child: Text(
                        'No match results available yet.',
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: DataTable(
                          headingRowColor:
                              WidgetStateProperty.all(
                            Colors.cyan.withValues(alpha: 0.15),
                          ),
                          columns: const [
                            DataColumn(label: Text('RANK')),
                            DataColumn(label: Text('TEAM NAME')),
                            DataColumn(label: Text('BOOYAH')),
                            DataColumn(label: Text('PLACE')),
                            DataColumn(label: Text('KILLS')),
                            DataColumn(label: Text('TOTAL')),
                          ],
                          rows: List.generate(
                            standings.length,
                            (index) {
                              final team = standings[index];

                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text('${index + 1}'),
                                  ),
                                  DataCell(
                                    Text(
                                      team.teamName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text('${team.booyahs}'),
                                  ),
                                  DataCell(
                                    Text(
                                      '${team.placementPoints}',
                                    ),
                                  ),
                                  DataCell(
                                    Text('${team.killPoints}'),
                                  ),
                                  DataCell(
                                    Text(
                                      '${team.totalPoints}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.cyan,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
