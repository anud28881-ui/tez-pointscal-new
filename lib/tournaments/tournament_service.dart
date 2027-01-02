
import '../cloud_storage_service.dart';
import '../scoring_engine.dart';
import 'tournament_model.dart';

class TournamentService {
  // CREATE TOURNAMENT
  static Future<String> create({
    required String name,
    required ScoringConfig config,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Tournament name is required.');
    }

    return CloudStorageService.createTournament(
      name: name.trim(),
      config: config,
    );
  }

  // LOAD ALL TOURNAMENTS
  static Future<List<TournamentModel>> loadAll() async {
    final data = await CloudStorageService.loadTournaments();

    return data
        .map((item) => TournamentModel.fromMap(item))
        .toList();
  }

  // RENAME TOURNAMENT
  static Future<void> rename({
    required String tournamentId,
    required String name,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Tournament name is required.');
    }

    return CloudStorageService.renameTournament(
      tournamentId: tournamentId,
      newName: name.trim(),
    );
  }

  // DELETE TOURNAMENT
  static Future<void> delete(String tournamentId) {
    return CloudStorageService.deleteTournament(tournamentId);
  }

  // LOAD TOURNAMENT SCORING CONFIGURATION
  static Future<ScoringConfig?> loadConfig(
    String tournamentId,
  ) {
    return CloudStorageService.loadTournamentConfig(
      tournamentId,
    );
  }

  // SAVE TOURNAMENT SCORING CONFIGURATION
  static Future<void> saveConfig({
    required String tournamentId,
    required ScoringConfig config,
  }) {
    return CloudStorageService.saveTournamentConfig(
      tournamentId: tournamentId,
      config: config,
    );
  }
}
