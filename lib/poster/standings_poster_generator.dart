
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../app_appearance.dart';
import '../scoring_engine.dart';
import '../tournaments/tournament_model.dart';
import '../matches/match_model.dart';

class StandingsPosterGenerator {
  static const int posterWidth = 1440;
  static const int posterHeight = 1536;
  static const int maxTeams = 12;

  static const int tableX = 123;
  static const int tableY = 436;
  static const int tableWidth = 1190;

  static const int headerHeight = 64;
  static const int rowHeight = 76;

  static const List<int> columnWidths = [
    80,
    600,
    125,
    125,
    125,
    135,
  ];

  static Future<File> generate({
    required TournamentModel tournament,
    required List<MatchModel> matches,
    required ScoringConfig config,
    AppAppearance? appearance,
  }) async {
    // ------------------------------------------
    // CALCULATE OVERALL STANDINGS
    // ------------------------------------------

    final allResults = matches
        .expand((match) => match.results)
        .toList();

    final standings = ScoringEngine.calculateOverall(
      allResults,
      config,
    );

    // ------------------------------------------
    // CREATE POSTER
    // ------------------------------------------

    final image = img.Image(
      width: posterWidth,
      height: posterHeight,
    );

    // Theme colors.
    final baseColor = appearance == null
        ? img.ColorRgb8(8, 15, 32)
        : _rgb(appearance.tableBaseColor);

    final headerColor = appearance == null
        ? img.ColorRgb8(0, 220, 255)
        : _rgb(appearance.headerColor);

    final rowColor = appearance == null
        ? img.ColorRgb8(17, 29, 52)
        : _rgb(appearance.rowColor);

    final accentColor = appearance == null
        ? img.ColorRgb8(0, 220, 255)
        : _rgb(appearance.accentColor);

    final textColor = appearance == null
        ? img.ColorRgb8(245, 249, 255)
        : _rgb(appearance.textColor);

    final white = img.ColorRgb8(255, 255, 255);
    final navy = img.ColorRgb8(8, 15, 32);
    final muted = img.ColorRgb8(160, 180, 205);
    final alternate = _alternate(rowColor);

    img.fill(image, color: navy);

    // ------------------------------------------
    // POSTER DECORATIONS
    // ------------------------------------------

    img.fillRect(
      image,
      x1: 0,
      y1: 0,
      x2: posterWidth - 1,
      y2: 18,
      color: accentColor,
    );

    img.fillRect(
      image,
      x1: 0,
      y1: 1500,
      x2: posterWidth - 1,
      y2: 1535,
      color: baseColor,
    );

    // ------------------------------------------
    // SELECTED TOURNAMENT LOGO
    // ------------------------------------------

    if (appearance?.logoPath != null) {
      final logoFile = File(appearance!.logoPath!);

      if (await logoFile.exists()) {
        final logoBytes = await logoFile.readAsBytes();
        final decodedLogo = img.decodeImage(logoBytes);

        if (decodedLogo != null) {
          final resizedLogo = img.copyResize(
            decodedLogo,
            width: 150,
            height: 150,
          );

          img.compositeImage(
            image,
            resizedLogo,
            dstX: 85,
            dstY: 85,
          );
        }
      }
    }

    // ------------------------------------------
    // MAIN HEADING
    // ------------------------------------------

    img.drawString(
      image,
      'ANUDEEP',
      font: img.arial48,
      x: 480,
      y: 115,
      color: accentColor,
    );

    img.drawString(
      image,
      'ESPORTS TOURNAMENT',
      font: img.arial24,
      x: 510,
      y: 190,
      color: white,
    );

    // ------------------------------------------
    // EVENT NAME BOX
    // ------------------------------------------

    img.fillRect(
      image,
      x1: 516,
      y1: 328,
      x2: 915,
      y2: 385,
      color: accentColor,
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
      color: _isLight(appearance?.accentColor ?? 0xFF00DCFF)
          ? navy
          : white,
    );

    // ------------------------------------------
    // TABLE BACKGROUND IMAGE
    // ------------------------------------------

    final backgroundPath = appearance?.tableBackgroundPath;

    bool backgroundLoaded = false;

    if (backgroundPath != null) {
      final backgroundFile = File(backgroundPath);

      if (await backgroundFile.exists()) {
        final bytes = await backgroundFile.readAsBytes();
        final decodedBackground = img.decodeImage(bytes);

        if (decodedBackground != null) {
          // Resize selected background to the table area.
          final resizedBackground = img.copyResize(
            decodedBackground,
            width: tableWidth,
            height: headerHeight + (maxTeams * rowHeight),
          );

          img.compositeImage(
            image,
            resizedBackground,
            dstX: tableX,
            dstY: tableY,
          );

          backgroundLoaded = true;
        }
      }
    }

    // Default table background when no image is selected.
    if (!backgroundLoaded) {
      img.fillRect(
        image,
        x1: tableX,
        y1: tableY,
        x2: tableX + tableWidth - 1,
        y2: tableY + headerHeight + (maxTeams * rowHeight) - 1,
        color: baseColor,
      );
    }

    // ------------------------------------------
    // TABLE HEADER
    // ------------------------------------------

    img.fillRect(
      image,
      x1: tableX,
      y1: tableY,
      x2: tableX + tableWidth - 1,
      y2: tableY + headerHeight - 1,
      color: headerColor,
    );

    final headers = [
      'RANK',
      'TEAM NAME',
      'BOOYAH',
      'PLACE',
      'KILLS',
      'TOTAL',
    ];

    int currentX = tableX;

    for (int i = 0; i < headers.length; i++) {
      img.drawString(
        image,
        headers[i],
        font: img.arial24,
        x: currentX + 8,
        y: tableY + 20,
        color: textColor,
      );

      currentX += columnWidths[i];
    }

    // ------------------------------------------
    // TEAM ROWS
    // ------------------------------------------

    for (int i = 0; i < maxTeams; i++) {
      final y = tableY + headerHeight + (i * rowHeight);

      // Alternate theme row colors.
      img.fillRect(
        image,
        x1: tableX,
        y1: y,
        x2: tableX + tableWidth - 1,
        y2: y + rowHeight - 2,
        color: i.isEven ? rowColor : alternate,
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
        img.drawString(
          image,
          values[column],
          font: img.arial24,
          x: x + 8,
          y: y + 24,
          color: column == 5 ? accentColor : textColor,
        );

        x += columnWidths[column];
      }

      img.drawLine(
        image,
        x1: tableX,
        y1: y + rowHeight - 1,
        x2: tableX + tableWidth - 1,
        y2: y + rowHeight - 1,
        color: muted,
      );
    }

    // ------------------------------------------
    // COLUMN DIVIDERS
    // ------------------------------------------

    int dividerX = tableX;

    for (final width in columnWidths) {
      dividerX += width;

      img.drawLine(
        image,
        x1: dividerX,
        y1: tableY,
        x2: dividerX,
        y2: tableY + headerHeight + (maxTeams * rowHeight),
        color: muted,
      );
    }

    // ------------------------------------------
    // TABLE BORDER
    // ------------------------------------------

    img.drawRect(
      image,
      x1: tableX,
      y1: tableY,
      x2: tableX + tableWidth - 1,
      y2: tableY + headerHeight + (maxTeams * rowHeight) - 1,
      color: accentColor,
    );

    // ------------------------------------------
    // FOOTER
    // ------------------------------------------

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
      color: accentColor,
    );

    // ------------------------------------------
    // EXPORT PNG
    // ------------------------------------------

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

  // ------------------------------------------
  // COLOR HELPERS
  // ------------------------------------------

  static img.ColorRgb8 _rgb(int color) {
    return img.ColorRgb8(
      (color >> 16) & 0xFF,
      (color >> 8) & 0xFF,
      color & 0xFF,
    );
  }

  static img.ColorRgb8 _alternate(img.Color color) {
    return img.ColorRgb8(
      (color.r.toInt() * 0.85).round(),
      (color.g.toInt() * 0.85).round(),
      (color.b.toInt() * 0.85).round(),
    );
  }

  static bool _isLight(int color) {
    final r = (color >> 16) & 0xFF;
    final g = (color >> 8) & 0xFF;
    final b = color & 0xFF;

    final luminance =
        (0.299 * r) + (0.587 * g) + (0.114 * b);

    return luminance > 150;
  }

  static String _shorten(String value, int maxLength) {
    if (value.length <= maxLength) {
      return value;
    }

    return '${value.substring(0, maxLength - 3)}...';
  }
}
