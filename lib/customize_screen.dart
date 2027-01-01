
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
      'name': 'Classic TEZ',
      'background': 0xFFF2F2F2,
      'accent': 0xFFD90018,
      'row': 0xFF080808,
    },
    {
      'name': 'Neon Cyan',
      'background': 0xFF091421,
      'accent': 0xFF22D3EE,
      'row': 0xFF102B3B,
    },
    {
      'name': 'Purple Gaming',
      'background': 0xFF171020,
      'accent': 0xFFA855F7,
      'row': 0xFF30163C,
    },
    {
      'name': 'Red Gaming',
      'background': 0xFF160C0C,
      'accent': 0xFFE11D48,
      'row': 0xFF310D0D,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appearance,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Customize App'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'CHOOSE YOUR THEME',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),

              ...themes.map((theme) {
                final selected =
                    appearance.backgroundColor ==
                        theme['background'];

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Color(theme['accent'] as int),
                    ),
                    title: Text(theme['name'] as String),
                    subtitle: const Text(
                      'Leaderboard color combination',
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      appearance.selectTheme(
                        background:
                            theme['background'] as int,
                        accent: theme['accent'] as int,
                        row: theme['row'] as int,
                      );
                    },
                  ),
                );
              }),

              const SizedBox(height: 24),

              const Text(
                'CUSTOM BACKGROUND',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (appearance.backgroundPath != null &&
                  File(appearance.backgroundPath!).existsSync())
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(appearance.backgroundPath!),
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  height: 120,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color(appearance.backgroundColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Default theme background',
                    style: TextStyle(color: Colors.black),
                  ),
                ),

              const SizedBox(height: 10),

              FilledButton.icon(
                onPressed: appearance.pickBackground,
                icon: const Icon(Icons.image),
                label: const Text('Upload Background'),
              ),

              OutlinedButton(
                onPressed: appearance.resetBackground,
                child: const Text('Reset Background'),
              ),

              const SizedBox(height: 24),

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
                  height: 100,
                  fit: BoxFit.contain,
                )
              else
                const Text('No custom logo selected.'),

              const SizedBox(height: 10),

              FilledButton.icon(
                onPressed: appearance.pickLogo,
                icon: const Icon(Icons.upload),
                label: const Text('Upload Tournament Logo'),
              ),

              OutlinedButton(
                onPressed: appearance.resetLogo,
                child: const Text('Remove Logo'),
              ),
            ],
          ),
        );
      },
    );
  }
}
