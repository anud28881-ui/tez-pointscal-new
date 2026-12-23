class ScoringConfig {
  int killPoint;

  Map<int, int> placementPoints;

  ScoringConfig({
    this.killPoint = 1,
    Map<int, int>? placementPoints,
  }) : placementPoints = placementPoints ?? {
    1: 12,
    2: 9,
    3: 8,
    4: 7,
    5: 6,
    6: 5,
    7: 4,
    8: 3,
    9: 2,
    10: 1,
  };

  int getPlacementPoints(int position) {
    return placementPoints[position] ?? 0;
  }
}

class MatchResult {
  final String teamName;
  final int placement;
  final int kills;

  const MatchResult({
    required this.teamName,
    required this.placement,
    required this.kills,
  });

  int calculatePlacement(ScoringConfig config) {
    return config.getPlacementPoints(placement);
  }

  int calculateKills(ScoringConfig config) {
    return kills * config.killPoint;
  }

  int calculateTotal(ScoringConfig config) {
    return calculatePlacement(config) +
        calculateKills(config);
  }

  int get booyah => placement == 1 ? 1 : 0;
}

class TeamStanding {
  final String teamName;
  int matches = 0;
  int booyahs = 0;
  int placementPoints = 0;
  int killPoints = 0;

  TeamStanding(this.teamName);

  int get totalPoints => placementPoints + killPoints;

  void addMatch(MatchResult result, ScoringConfig config) {
    matches++;
    booyahs += result.booyah;
    placementPoints += result.calculatePlacement(config);
    killPoints += result.calculateKills(config);
  }
}

class ScoringEngine {
  static List<TeamStanding> calculateOverall(
    List<MatchResult> results,
    ScoringConfig config,
  ) {
    final Map<String, TeamStanding> standings = {};

    for (final result in results) {
      final key = result.teamName.trim().toLowerCase();

      if (key.isEmpty) {
        throw ArgumentError('Team name cannot be empty');
      }

      if (result.placement < 1) {
        throw ArgumentError('Placement must be at least 1');
      }

      if (result.kills < 0) {
        throw ArgumentError('Kills cannot be negative');
      }

      if (config.killPoint < 0) {
        throw ArgumentError('Kill points cannot be negative');
      }

      if (!standings.containsKey(key)) {
        standings[key] = TeamStanding(result.teamName.trim());
      }

      standings[key]!.addMatch(result, config);
    }

    final ranking = standings.values.toList();

    ranking.sort((a, b) {
      final points = b.totalPoints.compareTo(a.totalPoints);
      if (points != 0) return points;

      final kills = b.killPoints.compareTo(a.killPoints);
      if (kills != 0) return kills;

      return b.booyahs.compareTo(a.booyahs);
    });

    return ranking;
  }
}
