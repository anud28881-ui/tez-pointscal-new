
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../scoring_engine.dart';
import '../tournaments/tournament_model.dart';
import '../matches/match_model.dart';

class StandingsPosterGenerator {
  static const int posterWidth = 1440;
  static const int posterHeight = 1536;
  static const int maxTeams = 12;

  static Future<File> generate({
    required TournamentModel tournament,
    required List<MatchModel> matches,
    required ScoringConfig config,
  }) async {
    final allResults = matches
        .expand((match) => match.results)
        .toList();

    final standings = ScoringEngine.calculateOverall(
      allResults,
      config,
    );

    final image = img.Image(
      width: posterWidth,
      height: posterHeight,
    );

    final navy = img.ColorRgb8(8, 15, 32);
    final panel = img.ColorRgb8(17, 29, 52);
    final cyan = img.ColorRgb8(0, 220, 255);
    final white = img.ColorRgb8(245, 249, 255);
    final muted = img.ColorRgb8(160, 180, 205);
    final alternate = img.ColorRgb8(23, 39, 65);

    img.fill(image, color: navy);

    // Background decorations.
    img.fillRect(
      image,
      x1: 0,
      y1: 0,
      x2: posterWidth - 1,
      y2: 18,
      color: cyan,
    );

    img.fillRect(
      image,
      x1: 0,
      y1: 1500,
      x2: posterWidth - 1,
      y2: 1535,
      color: panel,
    );

    // Main heading.
    img.drawString(
      image,
      'ANUDEEP',
      font: img.arial48,
      x: 480,
      y: 115,
      color: cyan,
    );

    img.drawString(
      image,
      'ESPORTS TOURNAMENT',
      font: img.arial24,
      x: 510,
      y: 190,
      color: white,
    );

    // Event name box.
    img.fillRect(
      image,
      x1: 516,
      y1: 328,
      x2: 915,
      y2: 385,
      color: cyan,
    );

    img.drawRect(
      image,
      x1: 516,
      y1: 328,
      x2: 915,
      y2: 385,
      color: white,
    );

    final eventName = _shorten(tournament.name, 30);

    img.drawString(
      image,
      eventName,
      font: img.arial24,
      x: 535,
      y: 345,
      color: navy,
    );

    // Table dimensions.
    const tableX = 123;
    const tableY = 436;
    const tableWidth = 1190;
    const headerHeight = 64;
    const rowHeight = 76;

    final columnWidths = [80, 600, 125, 125, 125, 135];

    final headers = [
      'RANK',
      'TEAM NAME',
      'BOOYAH',
      'PLACE',
      'KILLS',
      'TOTAL',
    ];

    // Table background.
    img.fillRect(
      image,
      x1: tableX,
      y1: tableY,
      x2: tableX + tableWidth,
      y2: tableY + headerHeight + (maxTeams * rowHeight),
      color: panel,
    );

    // Header.
    img.fillRect(
      image,
      x1: tableX,
      y1: tableY,
      x2: tableX + tableWidth,
      y2: tableY + headerHeight,
      color: cyan,
    );

    int currentX = tableX;

    for (int i = 0; i < headers.length; i++) {
      img.drawString(
        image,
        headers[i],
        font: img.arial24,
        x: currentX + 8,
        y: tableY + 20,
        color: navy,
      );

      currentX += columnWidths[i];
    }

    // Team rows.
    for (int i = 0; i < maxTeams; i++) {
      final y = tableY + headerHeight + (i * rowHeight);

      img.fillRect(
        image,
        x1: tableX,
        y1: y,
        x2: tableX + tableWidth,
        y2: y + rowHeight - 2,
        color: i.isEven ? panel : alternate,
      );

      final hasTeam = i < standings.length;

      final team = hasTeam ? standings[i] : null;

      final values = [
        hasTeam ? '${i + 1}' : '',
        hasTeam ? _shorten(team!.teamName, 42) : '',
        hasTeam ? '${team!.booyahs}' : '',
        hasTeam ? '${team!.placementPoints}' : '',
        hasTeam ? '${team!.killPoints}' : '',
        hasTeam ? '${team!.totalPoints}' : '',
      ];

      int x = tableX;

      for (int column = 0; column < values.length; column++) {
        final isTotal = column == 5;

        img.drawString(
          image,
          values[column],
          font: img.arial24,
          x: x + 8,
          y: y + 24,
          color: isTotal ? cyan : white,
        );

        x += columnWidths[column];
      }

      img.drawLine(
        image,
        x1: tableX,
        y1: y + rowHeight - 1,
        x2: tableX + tableWidth,
        y2: y + rowHeight - 1,
        color: muted,
      );
    }

    // Footer.
    img.drawString(
      image,
      'TOTAL MATCHES: ${matches.length}',
      font: img.arial24,
      x: 123,
      y: 1460,
      color: white,
    );

    img.drawString(
      image,
      'ANUDEEP ESPORTS',
      font: img.arial24,
      x: 1010,
      y: 1460,
      color: cyan,
    );

    final directory =
        await getApplicationDocumentsDirectory();

    final safeName = tournament.name
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

    final file = File(
      '${directory.path}/ANUDEEP_${safeName}_standings.png',
    );

    await file.writeAsBytes(
      img.encodePng(image),
      flush: true,
    );

    return file;
  }

  static String _shorten(String value, int maxLength) {
    if (value.length <= maxLength) {
      return value;
    }

    return '${value.substring(0, maxLength - 3)}...';
  }
}
