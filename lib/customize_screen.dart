
import 'dart:io';

import 'package:flutter/material.dart';
import 'app_appearance.dart';

class CustomizeScreen extends StatelessWidget {
  final AppAppearance appearance;

  const CustomizeScreen({
    super.key,
    required this.appearance,
  });

  static const themes = [
    {
      'name': 'TEZ SCRIMS',
      'base': 0xFFFFFFFF,
      'header': 0xFF080808,
      'row': 0xFF080808,
      'accent': 0xFFD90018,
      'text': 0xFFFFFFFF,
    },
    {
      'name': 'Neon Cyan',
      'base': 0xFF091421,
      'header': 0xFF061018,
      'row': 0xFF102B3B,
      'accent': 0xFF22D3EE,
      'text': 0xFFFFFFFF,
    },
    {
      'name': 'Purple Gaming',
      'base': 0xFF171020,
      'header': 0xFF100A18,
      'row': 0xFF30163C,
      'accent': 0xFFA855F7,
      'text': 0xFFFFFFFF,
    },
    {
      'name': 'Red Gaming',
      'base': 0xFF160C0C,
      'header': 0xFF100606,
      'row': 0xFF310D0D,
      'accent': 0xFFE11D48,
      'text': 0xFFFFFFFF,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appearance,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Customize Leaderboard'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'LEADERBOARD THEMES',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              ...themes.map((theme) {
                final selected =
                    appearance.accentColor == theme['accent'] &&
                    appearance.rowColor == theme['row'];

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Color(theme['accent'] as int),
                    ),
                    title: Text(theme['name'] as String),
                    subtitle: const Text(
                      'Changes leaderboard colors only',
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      appearance.selectTheme(
                        base: theme['base'] as int,
                        header: theme['header'] as int,
                        row: theme['row'] as int,
                        accent: theme['accent'] as int,
                        text: theme['text'] as int,
                      );
                    },
                  ),
                );
              }),

              const SizedBox(height: 24),

              const Text(
                'TABLE BACKGROUND IMAGE',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This image appears behind the leaderboard only. '
                'It does not change the app background.',
              ),
              const SizedBox(height: 12),

              if (appearance.tableBackgroundPath != null &&
                  File(appearance.tableBackgroundPath!).existsSync())
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(appearance.tableBackgroundPath!),
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  height: 120,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color(appearance.tableBaseColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Default table background',
                    style: TextStyle(color: Colors.black),
                  ),
                ),

              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: appearance.pickTableBackground,
                icon: const Icon(Icons.image),
                label: const Text('Upload Table Background'),
              ),

              OutlinedButton(
                onPressed: appearance.resetTableBackground,
                child: const Text('Reset Table Background'),
              ),

              const Divider(height: 36),

              const Text(
                'TOURNAMENT LOGO',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              if (appearance.logoPath != null &&
                  File(appearance.logoPath!).existsSync())
                Image.file(
                  File(appearance.logoPath!),
                  height: 110,
                  fit: BoxFit.contain,
                )
              else
                const Text('No tournament logo selected.'),

              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: appearance.pickLogo,
                icon: const Icon(Icons.upload),
                label: const Text('Upload Tournament Logo'),
              ),

              OutlinedButton(
                onPressed: appearance.resetLogo,
                child: const Text('Remove Tournament Logo'),
              ),
            ],
          ),
        );
      },
    );
  }
}
