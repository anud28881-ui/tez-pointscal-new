
import '../cloud_storage_service.dart';
import '../scoring_engine.dart';
import 'tournament_model.dart';

class TournamentService {
  static Future<String> create({
    required String name,
    required ScoringConfig config,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Tournament name is required.');
    }

    return CloudStorageService.createTournament(
      name: name,
      config: config,
    );
  }

  static Future<List<TournamentModel>> loadAll() async {
    final data = await CloudStorageService.loadTournaments();

    return data
        .map((item) => TournamentModel.fromMap(item))
        .toList();
  }

  static Future<void> rename({
    required String tournamentId,
    required String newName,
  }) {
    if (newName.trim().isEmpty) {
      throw ArgumentError('Tournament name is required.');
    }

    return CloudStorageService.renameTournament(
      tournamentId: tournamentId,
      newName: newName,
    );
  }

  static Future<void> delete(String tournamentId) {
    return CloudStorageService.deleteTournament(tournamentId);
  }

  static Future<ScoringConfig?> loadConfig(
    String tournamentId,
  ) {
    return CloudStorageService.loadTournamentConfig(
      tournamentId,
    );
  }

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
