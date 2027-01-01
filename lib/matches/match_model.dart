
import 'package:cloud_firestore/cloud_firestore.dart';

import '../scoring_engine.dart';

class MatchModel {
  final String id;
  final String tournamentId;
  final String matchName;
  final List<MatchResult> results;
  final DateTime? createdAt;

  const MatchModel({
    required this.id,
    required this.tournamentId,
    required this.matchName,
    required this.results,
    this.createdAt,
  });

  factory MatchModel.fromMap(
    Map<String, dynamic> data, {
    required String tournamentId,
  }) {
    final rawResults = data['results'];
    final results = <MatchResult>[];

    if (rawResults is List) {
      for (final item in rawResults) {
        if (item is! Map) continue;

        final result = Map<String, dynamic>.from(item);

        results.add(
          MatchResult(
            teamName: result['teamName']?.toString() ?? '',
            placement:
                (result['placement'] as num?)?.toInt() ?? 0,
            kills: (result['kills'] as num?)?.toInt() ?? 0,
          ),
        );
      }
    }

    final rawDate = data['createdAt'];
    DateTime? date;

    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else if (rawDate is DateTime) {
      date = rawDate;
    }

    return MatchModel(
      id: data['id']?.toString() ?? '',
      tournamentId: tournamentId,
      matchName: data['matchName']?.toString() ?? 'Untitled Match',
      results: results,
      createdAt: date,
    );
  }
}
