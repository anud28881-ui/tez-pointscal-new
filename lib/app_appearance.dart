
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppAppearance extends ChangeNotifier {
  int backgroundColor = 0xFFF2F2F2;
  int accentColor = 0xFFD90018;
  int rowColor = 0xFF080808;

  String? backgroundPath;
  String? logoPath;

  final ImagePicker _picker = ImagePicker();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    backgroundColor =
        prefs.getInt('backgroundColor') ?? 0xFFF2F2F2;
    accentColor =
        prefs.getInt('accentColor') ?? 0xFFD90018;
    rowColor = prefs.getInt('rowColor') ?? 0xFF080808;

    backgroundPath = prefs.getString('backgroundPath');
    logoPath = prefs.getString('logoPath');

    notifyListeners();
  }

  Future<void> selectTheme({
    required int background,
    required int accent,
    required int row,
  }) async {
    backgroundColor = background;
    accentColor = accent;
    rowColor = row;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('backgroundColor', background);
    await prefs.setInt('accentColor', accent);
    await prefs.setInt('rowColor', row);

    notifyListeners();
  }

  Future<void> pickBackground() async {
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
        ? 'tez_custom_logo.jpg'
        : 'tez_custom_background.jpg';

    final savedFile = await File(picked.path).copy(
      '${directory.path}/$fileName',
    );

    final prefs = await SharedPreferences.getInstance();

    if (isLogo) {
      logoPath = savedFile.path;
      await prefs.setString('logoPath', savedFile.path);
    } else {
      backgroundPath = savedFile.path;
      await prefs.setString('backgroundPath', savedFile.path);
    }

    notifyListeners();
  }

  Future<void> resetBackground() async {
    backgroundPath = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('backgroundPath');

    notifyListeners();
  }

  Future<void> resetLogo() async {
    logoPath = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logoPath');

    notifyListeners();
  }
}
