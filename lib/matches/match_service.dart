
import '../cloud_storage_service.dart';
import '../scoring_engine.dart';
import 'match_model.dart';

class MatchService {
  static Future<String> create({
    required String tournamentId,
    required String matchName,
    required List<MatchResult> results,
  }) {
    if (matchName.trim().isEmpty) {
      throw ArgumentError('Match name is required.');
    }

    if (tournamentId.isEmpty) {
      throw ArgumentError('Tournament ID is required.');
    }

    if (results.isEmpty) {
      throw ArgumentError('Add at least one team result.');
    }

    return CloudStorageService.createMatch(
      tournamentId: tournamentId,
      matchName: matchName,
      results: results,
    );
  }

  static Future<List<MatchModel>> loadAll(
    String tournamentId,
  ) async {
    final data = await CloudStorageService.loadMatches(
      tournamentId,
    );

    return data.map((item) {
      return MatchModel.fromMap(
        item,
        tournamentId: tournamentId,
      );
    }).toList();
  }

  static Future<void> update({
    required String tournamentId,
    required String matchId,
    required String matchName,
    required List<MatchResult> results,
  }) {
    if (matchName.trim().isEmpty) {
      throw ArgumentError('Match name is required.');
    }

    if (results.isEmpty) {
      throw ArgumentError('Add at least one team result.');
    }

    return CloudStorageService.updateMatch(
      tournamentId: tournamentId,
      matchId: matchId,
      matchName: matchName,
      results: results,
    );
  }

  static Future<void> delete({
    required String tournamentId,
    required String matchId,
  }) {
    return CloudStorageService.deleteMatch(
      tournamentId: tournamentId,
      matchId: matchId,
    );
  }
}
