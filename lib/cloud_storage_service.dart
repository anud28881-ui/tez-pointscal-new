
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

  static DocumentReference<Map<String, dynamic>>
      _document(String documentId) {
    return _db
        .collection('users')
        .doc(_userId)
        .collection('appData')
        .doc(documentId);
  }

  // SAVE MATCH RESULTS TO FIREBASE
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

  // LOAD MATCH RESULTS FROM FIREBASE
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

  // SAVE SCORING CONFIGURATION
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

  // LOAD SCORING CONFIGURATION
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
}
