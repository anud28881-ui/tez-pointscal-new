
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --------------------------------------------------
// THEME MODEL
// --------------------------------------------------

class AppearanceTheme {
  final String name;
  final int base;
  final int header;
  final int row;
  final int accent;
  final int text;

  const AppearanceTheme({
    required this.name,
    required this.base,
    required this.header,
    required this.row,
    required this.accent,
    required this.text,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'base': base,
      'header': header,
      'row': row,
      'accent': accent,
      'text': text,
    };
  }

  factory AppearanceTheme.fromJson(Map<String, dynamic> json) {
    return AppearanceTheme(
      name: json['name']?.toString() ?? 'Custom Theme',
      base: (json['base'] as num?)?.toInt() ?? 0xFF171020,
      header: (json['header'] as num?)?.toInt() ?? 0xFF100A18,
      row: (json['row'] as num?)?.toInt() ?? 0xFF30163C,
      accent: (json['accent'] as num?)?.toInt() ?? 0xFFA855F7,
      text: (json['text'] as num?)?.toInt() ?? 0xFFFFFFFF,
    );
  }
}

// --------------------------------------------------
// APP APPEARANCE
// --------------------------------------------------

class AppAppearance extends ChangeNotifier {
  int tableBaseColor = 0xFFFFFFFF;
  int headerColor = 0xFF080808;
  int rowColor = 0xFF080808;
  int accentColor = 0xFFD90018;
  int textColor = 0xFFFFFFFF;

  String? tableBackgroundPath;
  final List<String> tableBackgroundPaths = [];

  String? logoPath;
  String selectedThemeName = 'TEZ SCRIMS';

  final List<AppearanceTheme> themes = [];

  final ImagePicker _picker = ImagePicker();

  static const String _backgroundListKey = 'tableBackgroundPaths';
  static const String _selectedBackgroundKey = 'tableBackgroundPath';
  static const String _themeNameKey = 'selectedThemeName';
  static const String _themesKey = 'anudeep_saved_themes';

  // --------------------------------------------------
  // DEFAULT THEMES
  // --------------------------------------------------

  static const List<AppearanceTheme> defaultThemes = [
    AppearanceTheme(
      name: 'TEZ SCRIMS',
      base: 0xFFFFFFFF,
      header: 0xFF080808,
      row: 0xFF080808,
      accent: 0xFFD90018,
      text: 0xFFFFFFFF,
    ),
    AppearanceTheme(
      name: 'Neon Cyan',
      base: 0xFF091421,
      header: 0xFF061018,
      row: 0xFF102B3B,
      accent: 0xFF22D3EE,
      text: 0xFFFFFFFF,
    ),
    AppearanceTheme(
      name: 'Purple Gaming',
      base: 0xFF171020,
      header: 0xFF100A18,
      row: 0xFF30163C,
      accent: 0xFFA855F7,
      text: 0xFFFFFFFF,
    ),
    AppearanceTheme(
      name: 'Red Gaming',
      base: 0xFF160C0C,
      header: 0xFF100606,
      row: 0xFF310D0D,
      accent: 0xFFE11D48,
      text: 0xFFFFFFFF,
    ),
  ];

  // --------------------------------------------------
  // LOAD ALL SAVED SETTINGS
  // --------------------------------------------------

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    tableBaseColor =
        prefs.getInt('tableBaseColor') ?? 0xFFFFFFFF;

    headerColor =
        prefs.getInt('headerColor') ?? 0xFF080808;

    rowColor =
        prefs.getInt('rowColor') ?? 0xFF080808;

    accentColor =
        prefs.getInt('accentColor') ?? 0xFFD90018;

    textColor =
        prefs.getInt('tableTextColor') ?? 0xFFFFFFFF;

    logoPath = prefs.getString('logoPath');

    // Load saved themes.
    themes.clear();

    final savedThemes = prefs.getString(_themesKey);

    if (savedThemes != null) {
      try {
        final decoded = jsonDecode(savedThemes);

        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              themes.add(
                AppearanceTheme.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              );
            }
          }
        }
      } catch (_) {
        themes.clear();
      }
    }

    // First installation: add the four original themes.
    if (themes.isEmpty) {
      themes.addAll(defaultThemes);
    }

    selectedThemeName =
        prefs.getString(_themeNameKey) ?? 'TEZ SCRIMS';

    // Preserve an existing custom theme from the old version.
    final existingTheme = _findTheme(selectedThemeName);

    if (existingTheme == null) {
      themes.add(
        AppearanceTheme(
          name: selectedThemeName,
          base: tableBaseColor,
          header: headerColor,
          row: rowColor,
          accent: accentColor,
          text: textColor,
        ),
      );
    } else {
      _applyTheme(existingTheme);
    }

    await _saveThemes();
    await _saveActiveTheme();

    // Load multiple backgrounds.
    tableBackgroundPaths.clear();

    final savedBackgrounds =
        prefs.getString(_backgroundListKey);

    if (savedBackgrounds != null) {
      try {
        final decoded = jsonDecode(savedBackgrounds);

        if (decoded is List) {
          for (final item in decoded) {
            if (item is String && await File(item).exists()) {
              if (!tableBackgroundPaths.contains(item)) {
                tableBackgroundPaths.add(item);
              }
            }
          }
        }
      } catch (_) {}
    }

    // Migrate the old single-background setting.
    final oldPath = prefs.getString(_selectedBackgroundKey);

    if (oldPath != null &&
        await File(oldPath).exists() &&
        !tableBackgroundPaths.contains(oldPath)) {
      tableBackgroundPaths.add(oldPath);
    }

    if (oldPath != null &&
        tableBackgroundPaths.contains(oldPath)) {
      tableBackgroundPath = oldPath;
    } else if (tableBackgroundPaths.isNotEmpty) {
      tableBackgroundPath = tableBackgroundPaths.first;
    } else {
      tableBackgroundPath = null;
    }

    await _saveBackgroundList();

    if (tableBackgroundPath != null) {
      await prefs.setString(
        _selectedBackgroundKey,
        tableBackgroundPath!,
      );
    } else {
      await prefs.remove(_selectedBackgroundKey);
    }

    notifyListeners();
  }

  // --------------------------------------------------
  // THEME HELPERS
  // --------------------------------------------------

  AppearanceTheme? _findTheme(String name) {
    for (final theme in themes) {
      if (theme.name == name) return theme;
    }
    return null;
  }

  void _applyTheme(AppearanceTheme theme) {
    tableBaseColor = theme.base;
    headerColor = theme.header;
    rowColor = theme.row;
    accentColor = theme.accent;
    textColor = theme.text;
    selectedThemeName = theme.name;
  }

  Future<void> _saveThemes() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _themesKey,
      jsonEncode(themes.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveActiveTheme() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('tableBaseColor', tableBaseColor);
    await prefs.setInt('headerColor', headerColor);
    await prefs.setInt('rowColor', rowColor);
    await prefs.setInt('accentColor', accentColor);
    await prefs.setInt('tableTextColor', textColor);

    await prefs.setString(
      _themeNameKey,
      selectedThemeName,
    );
  }

  // --------------------------------------------------
  // SELECT A SAVED THEME
  // --------------------------------------------------

  Future<void> selectSavedTheme(String name) async {
    final theme = _findTheme(name);

    if (theme == null) return;

    _applyTheme(theme);

    await _saveActiveTheme();

    notifyListeners();
  }

  // --------------------------------------------------
  // CREATE A NEW THEME
  // --------------------------------------------------

  Future<void> createTheme({
    required String name,
    required int base,
    required int header,
    required int row,
    required int accent,
    required int text,
  }) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('Theme name is required.');
    }

    if (_findTheme(cleanName) != null) {
      throw ArgumentError('A theme with this name already exists.');
    }

    final theme = AppearanceTheme(
      name: cleanName,
      base: base,
      header: header,
      row: row,
      accent: accent,
      text: text,
    );

    themes.add(theme);

    _applyTheme(theme);

    await _saveThemes();
    await _saveActiveTheme();

    notifyListeners();
  }

  // --------------------------------------------------
  // EDIT AN EXISTING THEME
  // --------------------------------------------------

  Future<void> updateTheme({
    required String oldName,
    required String name,
    required int base,
    required int header,
    required int row,
    required int accent,
    required int text,
  }) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('Theme name is required.');
    }

    final duplicate = _findTheme(cleanName);

    if (duplicate != null && cleanName != oldName) {
      throw ArgumentError('A theme with this name already exists.');
    }

    final index = themes.indexWhere(
      (theme) => theme.name == oldName,
    );

    if (index == -1) return;

    final updated = AppearanceTheme(
      name: cleanName,
      base: base,
      header: header,
      row: row,
      accent: accent,
      text: text,
    );

    themes[index] = updated;

    if (selectedThemeName == oldName) {
      _applyTheme(updated);
      await _saveActiveTheme();
    }

    await _saveThemes();

    notifyListeners();
  }

  // --------------------------------------------------
  // DELETE A THEME
  // --------------------------------------------------

  Future<void> deleteTheme(String name) async {
    themes.removeWhere((theme) => theme.name == name);

    if (themes.isEmpty) {
      themes.add(defaultThemes.first);
    }

    if (selectedThemeName == name) {
      _applyTheme(themes.first);
      await _saveActiveTheme();
    }

    await _saveThemes();

    notifyListeners();
  }

  // --------------------------------------------------
  // OLD THEME METHOD - BACKWARD COMPATIBILITY
  // --------------------------------------------------

  Future<void> selectTheme({
    required int base,
    required int header,
    required int row,
    required int accent,
    required int text,
    String? themeName,
  }) async {
    final name = themeName?.trim().isNotEmpty == true
        ? themeName!.trim()
        : selectedThemeName;

    final index = themes.indexWhere(
      (theme) => theme.name == name,
    );

    final updated = AppearanceTheme(
      name: name,
      base: base,
      header: header,
      row: row,
      accent: accent,
      text: text,
    );

    if (index == -1) {
      themes.add(updated);
    } else {
      themes[index] = updated;
    }

    _applyTheme(updated);

    await _saveThemes();
    await _saveActiveTheme();

    notifyListeners();
  }

  // --------------------------------------------------
  // BACKGROUND IMAGE MANAGEMENT
  // --------------------------------------------------

  Future<void> pickTableBackground() async {
    await addTableBackground();
  }

  Future<void> addTableBackground() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (picked == null) return;

    final directory = await getApplicationDocumentsDirectory();

    final extension = picked.path.contains('.')
        ? picked.path.split('.').last.toLowerCase()
        : 'jpg';

    final fileName =
        'anudeep_background_${DateTime.now().microsecondsSinceEpoch}.$extension';

    final savedFile = await File(picked.path).copy(
      '${directory.path}/$fileName',
    );

    tableBackgroundPaths.add(savedFile.path);

    tableBackgroundPath = savedFile.path;

    final prefs = await SharedPreferences.getInstance();

    await _saveBackgroundList();

    await prefs.setString(
      _selectedBackgroundKey,
      savedFile.path,
    );

    notifyListeners();
  }

  Future<void> selectTableBackground(String path) async {
    if (!tableBackgroundPaths.contains(path)) return;

    if (!await File(path).exists()) {
      await removeTableBackground(path);
      return;
    }

    tableBackgroundPath = path;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _selectedBackgroundKey,
      path,
    );

    notifyListeners();
  }

  Future<void> removeTableBackground(String path) async {
    tableBackgroundPaths.remove(path);

    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}

    if (tableBackgroundPath == path) {
      tableBackgroundPath = tableBackgroundPaths.isNotEmpty
          ? tableBackgroundPaths.first
          : null;
    }

    final prefs = await SharedPreferences.getInstance();

    await _saveBackgroundList();

    if (tableBackgroundPath != null) {
      await prefs.setString(
        _selectedBackgroundKey,
        tableBackgroundPath!,
      );
    } else {
      await prefs.remove(_selectedBackgroundKey);
    }

    notifyListeners();
  }

  Future<void> _saveBackgroundList() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _backgroundListKey,
      jsonEncode(tableBackgroundPaths),
    );
  }

  Future<void> resetTableBackground() async {
    tableBackgroundPath = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_selectedBackgroundKey);

    notifyListeners();
  }

  Future<void> removeAllTableBackgrounds() async {
    for (final path in List<String>.from(tableBackgroundPaths)) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    tableBackgroundPaths.clear();
    tableBackgroundPath = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_backgroundListKey);
    await prefs.remove(_selectedBackgroundKey);

    notifyListeners();
  }

  // --------------------------------------------------
  // TOURNAMENT LOGO
  // --------------------------------------------------

  Future<void> pickLogo() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (picked == null) return;

    final directory = await getApplicationDocumentsDirectory();

    final extension = picked.path.contains('.')
        ? picked.path.split('.').last.toLowerCase()
        : 'png';

    final fileName =
        'anudeep_logo_${DateTime.now().microsecondsSinceEpoch}.$extension';

    final savedFile = await File(picked.path).copy(
      '${directory.path}/$fileName',
    );

    final oldPath = logoPath;

    logoPath = savedFile.path;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('logoPath', savedFile.path);

    if (oldPath != null && oldPath != savedFile.path) {
      try {
        final oldFile = File(oldPath);
        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      } catch (_) {}
    }

    notifyListeners();
  }

  Future<void> resetLogo() async {
    final oldPath = logoPath;

    logoPath = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('logoPath');

    if (oldPath != null) {
      try {
        final file = File(oldPath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    notifyListeners();
  }
}
