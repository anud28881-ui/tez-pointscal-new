
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'scoring_engine.dart';

class CloudStorageService {
  static final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  static String get _userId {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not signed in.');
    }

    return user.uid;
  }

  // EXISTING STORAGE (BACKWARD COMPATIBILITY)

  static DocumentReference<Map<String, dynamic>>
      _document(String documentId) {
    return _db
        .collection('users')
        .doc(_userId)
        .collection('appData')
        .doc(documentId);
  }

  static Future<void> saveResults(
    List<MatchResult> results,
  ) async {
    final data = results.map((result) {
      return {
        'teamName': result.teamName,
        'placement': result.placement,
        'kills': result.kills,
      };
    }).toList();

    await _document('results').set({
      'results': data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<List<MatchResult>?> loadResults() async {
    final snapshot = await _document('results').get();

    if (!snapshot.exists) return null;

    final rawResults = snapshot.data()?['results'];

    if (rawResults is! List) return null;

    return rawResults.map((item) {
      final result = Map<String, dynamic>.from(item as Map);

      return MatchResult(
        teamName: result['teamName'] as String,
        placement: (result['placement'] as num).toInt(),
        kills: (result['kills'] as num).toInt(),
      );
    }).toList();
  }

  static Future<void> saveConfig(
    ScoringConfig config,
  ) async {
    final placementPoints = config.placementPoints.map(
      (key, value) => MapEntry(key.toString(), value),
    );

    await _document('config').set({
      'killPoint': config.killPoint,
      'placementPoints': placementPoints,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<ScoringConfig?> loadConfig() async {
    final snapshot = await _document('config').get();

    if (!snapshot.exists) return null;

    final data = snapshot.data();

    if (data == null) return null;

    final rawPoints = Map<String, dynamic>.from(
      data['placementPoints'] as Map,
    );

    return ScoringConfig(
      killPoint: (data['killPoint'] as num).toInt(),
      placementPoints: rawPoints.map(
        (key, value) => MapEntry(
          int.parse(key),
          (value as num).toInt(),
        ),
      ),
    );
  }

  // TOURNAMENT COLLECTION

  static CollectionReference<Map<String, dynamic>>
      get _tournaments {
    return _db
        .collection('users')
        .doc(_userId)
        .collection('tournaments');
  }

  // CREATE TOURNAMENT

  static Future<String> createTournament({
    required String name,
    required ScoringConfig config,
  }) async {
    final tournament = _tournaments.doc();

    final placementPoints = config.placementPoints.map(
      (key, value) => MapEntry(key.toString(), value),
    );

    await tournament.set({
      'name': name.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'killPoint': config.killPoint,
      'placementPoints': placementPoints,
    });

    return tournament.id;
  }

  // LOAD ALL TOURNAMENTS

  static Future<List<Map<String, dynamic>>>
      loadTournaments() async {
    final snapshot = await _tournaments
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // UPDATE TOURNAMENT NAME

  static Future<void> renameTournament({
    required String tournamentId,
    required String newName,
  }) async {
    await _tournaments.doc(tournamentId).update({
      'name': newName.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE TOURNAMENT AND ITS MATCHES

  static Future<void> deleteTournament(
    String tournamentId,
  ) async {
    final tournament = _tournaments.doc(tournamentId);

    final matches = await tournament
        .collection('matches')
        .get();

    final batch = _db.batch();

    for (final match in matches.docs) {
      batch.delete(match.reference);
    }

    batch.delete(tournament);

    await batch.commit();
  }

  // SAVE TOURNAMENT SCORING CONFIGURATION

  static Future<void> saveTournamentConfig({
    required String tournamentId,
    required ScoringConfig config,
  }) async {
    final placementPoints = config.placementPoints.map(
      (key, value) => MapEntry(key.toString(), value),
    );

    await _tournaments.doc(tournamentId).update({
      'killPoint': config.killPoint,
      'placementPoints': placementPoints,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // LOAD TOURNAMENT SCORING CONFIGURATION

  static Future<ScoringConfig?> loadTournamentConfig(
    String tournamentId,
  ) async {
    final snapshot =
        await _tournaments.doc(tournamentId).get();

    if (!snapshot.exists) return null;

    final data = snapshot.data();

    if (data == null) return null;

    final rawPoints = data['placementPoints'];

    if (rawPoints is! Map) return null;

    final points = Map<String, dynamic>.from(rawPoints);

    return ScoringConfig(
      killPoint: (data['killPoint'] as num).toInt(),
      placementPoints: points.map(
        (key, value) => MapEntry(
          int.parse(key),
          (value as num).toInt(),
        ),
      ),
    );
  }

  // CREATE MATCH

  static Future<String> createMatch({
    required String tournamentId,
    required String matchName,
    required List<MatchResult> results,
  }) async {
    final match = _tournaments
        .doc(tournamentId)
        .collection('matches')
        .doc();

    final data = results.map((result) {
      return {
        'teamName': result.teamName,
        'placement': result.placement,
        'kills': result.kills,
      };
    }).toList();

    await match.set({
      'matchName': matchName.trim(),
      'results': data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return match.id;
  }

  // UPDATE MATCH RESULTS

  static Future<void> updateMatch({
    required String tournamentId,
    required String matchId,
    required String matchName,
    required List<MatchResult> results,
  }) async {
    final data = results.map((result) {
      return {
        'teamName': result.teamName,
        'placement': result.placement,
        'kills': result.kills,
      };
    }).toList();

    await _tournaments
        .doc(tournamentId)
        .collection('matches')
        .doc(matchId)
        .update({
      'matchName': matchName.trim(),
      'results': data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // LOAD ALL MATCHES IN A TOURNAMENT

  static Future<List<Map<String, dynamic>>>
      loadMatches(String tournamentId) async {
    final snapshot = await _tournaments
        .doc(tournamentId)
        .collection('matches')
        .orderBy('createdAt')
        .get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // DELETE MATCH

  static Future<void> deleteMatch({
    required String tournamentId,
    required String matchId,
  }) async {
    await _tournaments
        .doc(tournamentId)
        .collection('matches')
        .doc(matchId)
        .delete();
  }
}
