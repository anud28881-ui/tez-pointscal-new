
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppAppearance extends ChangeNotifier {
  int tableBaseColor = 0xFFFFFFFF;
  int headerColor = 0xFF080808;
  int rowColor = 0xFF080808;
  int accentColor = 0xFFD90018;
  int textColor = 0xFFFFFFFF;

  String? tableBackgroundPath;
  String? logoPath;

  final ImagePicker _picker = ImagePicker();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    tableBaseColor =
        prefs.getInt('tableBaseColor') ?? 0xFFFFFFFF;
    headerColor =
        prefs.getInt('headerColor') ?? 0xFF080808;
    rowColor = prefs.getInt('rowColor') ?? 0xFF080808;
    accentColor =
        prefs.getInt('accentColor') ?? 0xFFD90018;
    textColor = prefs.getInt('tableTextColor') ?? 0xFFFFFFFF;

    tableBackgroundPath =
        prefs.getString('tableBackgroundPath');
    logoPath = prefs.getString('logoPath');

    notifyListeners();
  }

  Future<void> selectTheme({
    required int base,
    required int header,
    required int row,
    required int accent,
    required int text,
  }) async {
    tableBaseColor = base;
    headerColor = header;
    rowColor = row;
    accentColor = accent;
    textColor = text;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('tableBaseColor', base);
    await prefs.setInt('headerColor', header);
    await prefs.setInt('rowColor', row);
    await prefs.setInt('accentColor', accent);
    await prefs.setInt('tableTextColor', text);

    notifyListeners();
  }

  Future<void> pickTableBackground() async {
    await _pickImage(isLogo: false);
  }

  Future<void> pickLogo() async {
    await _pickImage(isLogo: true);
  }

  Future<void> _pickImage({required bool isLogo}) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (picked == null) return;

    final directory = await getApplicationDocumentsDirectory();

    final fileName = isLogo
        ? 'tez_tournament_logo.jpg'
        : 'tez_leaderboard_background.jpg';

    final savedFile = await File(picked.path).copy(
      '${directory.path}/$fileName',
    );

    final prefs = await SharedPreferences.getInstance();

    if (isLogo) {
      logoPath = savedFile.path;
      await prefs.setString('logoPath', savedFile.path);
    } else {
      tableBackgroundPath = savedFile.path;
      await prefs.setString(
        'tableBackgroundPath',
        savedFile.path,
      );
    }

    notifyListeners();
  }

  Future<void> resetTableBackground() async {
    tableBackgroundPath = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('tableBackgroundPath');

    notifyListeners();
  }

  Future<void> resetLogo() async {
    logoPath = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logoPath');

    notifyListeners();
  }
}
