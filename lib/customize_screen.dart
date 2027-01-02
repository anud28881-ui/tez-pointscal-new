
import 'dart:io';

import 'package:flutter/material.dart';

import 'app_appearance.dart';

class CustomizeScreen extends StatelessWidget {
  final AppAppearance appearance;

  const CustomizeScreen({
    super.key,
    required this.appearance,
  });

  // --------------------------------------------------
  // COLOR PALETTE
  // --------------------------------------------------

  static const List<int> colorPalette = [
    0xFFFFFFFF,
    0xFF000000,
    0xFF080808,
    0xFF111827,
    0xFF091421,
    0xFF102B3B,
    0xFF22D3EE,
    0xFF00BCD4,
    0xFF2196F3,
    0xFF3B82F6,
    0xFF1D4ED8,
    0xFF673AB7,
    0xFFA855F7,
    0xFF9C27B0,
    0xFFE91E63,
    0xFFE11D48,
    0xFFD90018,
    0xFFF44336,
    0xFFFF5722,
    0xFFFF9800,
    0xFFFFC107,
    0xFFFFEB3B,
    0xFF4CAF50,
    0xFF16A34A,
    0xFF795548,
    0xFF607D8B,
    0xFF37474F,
    0xFF30163C,
    0xFF160C0C,
    0xFF310D0D,
  ];

  // --------------------------------------------------
  // COLOR PICKER
  // --------------------------------------------------

  Future<int?> _chooseColor(
    BuildContext context,
    int currentColor,
  ) {
    return showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Choose color'),
          content: SizedBox(
            width: 320,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: colorPalette.map((value) {
                final selected = value == currentColor;

                return InkWell(
                  onTap: () {
                    Navigator.pop(dialogContext, value);
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Color(value),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade500,
                        width: selected ? 4 : 1,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check,
                            color: _isLight(value)
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  bool _isLight(int color) {
    final r = (color >> 16) & 0xFF;
    final g = (color >> 8) & 0xFF;
    final b = color & 0xFF;

    return (0.299 * r + 0.587 * g + 0.114 * b) > 150;
  }

  // --------------------------------------------------
  // THEME EDITOR
  // --------------------------------------------------

  Future<void> _showThemeEditor(
    BuildContext context, {
    AppearanceTheme? existingTheme,
  }) async {
    final nameController = TextEditingController(
      text: existingTheme?.name ?? '',
    );

    int base = existingTheme?.base ?? 0xFF171020;
    int header = existingTheme?.header ?? 0xFF100A18;
    int row = existingTheme?.row ?? 0xFF30163C;
    int accent = existingTheme?.accent ?? 0xFFA855F7;
    int text = existingTheme?.text ?? 0xFFFFFFFF;

    final editing = existingTheme != null;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Widget colorOption(
              String label,
              int color,
              void Function(int) update,
            ) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(label),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.edit_outlined, size: 19),
                  ],
                ),
                onTap: () async {
                  final selected = await _chooseColor(
                    dialogContext,
                    color,
                  );

                  if (selected != null) {
                    setDialogState(() {
                      update(selected);
                    });
                  }
                },
              );
            }

            return AlertDialog(
              title: Text(
                editing ? 'Edit Theme' : 'Create Theme',
              ),
              content: SizedBox(
                width: 360,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        maxLength: 30,
                        decoration: const InputDecoration(
                          labelText: 'Theme name',
                          hintText: 'Example: ANUDEEP GOLD',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Live preview.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Color(base),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              color: Color(header),
                              child: Text(
                                'ANUDEEP LEADERBOARD',
                                style: TextStyle(
                                  color: Color(text),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              color: Color(row),
                              child: Row(
                                children: [
                                  Text(
                                    '1',
                                    style: TextStyle(
                                      color: Color(text),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Text(
                                      'TEAM EXAMPLE',
                                      style: TextStyle(
                                        color: Color(text),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '25 PTS',
                                    style: TextStyle(
                                      color: Color(accent),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'THEME COLORS',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      colorOption(
                        'Table background',
                        base,
                        (value) => base = value,
                      ),
                      colorOption(
                        'Table header',
                        header,
                        (value) => header = value,
                      ),
                      colorOption(
                        'Table rows',
                        row,
                        (value) => row = value,
                      ),
                      colorOption(
                        'Accent color',
                        accent,
                        (value) => accent = value,
                      ),
                      colorOption(
                        'Text color',
                        text,
                        (value) => text = value,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    final name = nameController.text.trim();

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter a theme name.'),
                        ),
                      );
                      return;
                    }

                    try {
                      if (editing) {
                        await appearance.updateTheme(
                          oldName: existingTheme.name,
                          name: name,
                          base: base,
                          header: header,
                          row: row,
                          accent: accent,
                          text: text,
                        );
                      } else {
                        await appearance.createTheme(
                          name: name,
                          base: base,
                          header: header,
                          row: row,
                          accent: accent,
                          text: text,
                        );
                      }

                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              editing
                                  ? 'Theme updated successfully.'
                                  : 'New theme created and selected.',
                            ),
                          ),
                        );
                      }
                    } catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              error.toString().replaceFirst(
                                'Invalid argument(s): ',
                                '',
                              ),
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: Icon(
                    editing ? Icons.save : Icons.add,
                  ),
                  label: Text(
                    editing ? 'Save Changes' : 'Create Theme',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
  }

  // --------------------------------------------------
  // DELETE THEME
  // --------------------------------------------------

  Future<void> _confirmDeleteTheme(
    BuildContext context,
    AppearanceTheme theme,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete theme?'),
          content: Text(
            'Are you sure you want to delete "${theme.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await appearance.deleteTheme(theme.name);
    }
  }

  // --------------------------------------------------
  // DELETE BACKGROUND
  // --------------------------------------------------

  Future<void> _confirmDeleteBackground(
    BuildContext context,
    String path,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete background?'),
          content: const Text(
            'This background image will be permanently removed.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await appearance.removeTableBackground(path);
    }
  }

  Future<void> _confirmDeleteAllBackgrounds(
    BuildContext context,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove all backgrounds?'),
          content: const Text(
            'All uploaded table backgrounds will be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Remove all'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await appearance.removeAllTableBackgrounds();
    }
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appearance,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Customize ANUDEEP'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ==========================================
              // THEME LIBRARY
              // ==========================================

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'THEME LIBRARY',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      _showThemeEditor(context);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create'),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              const Text(
                'Save multiple themes and select the one you want '
                'to use for your standings posters.',
              ),

              const SizedBox(height: 12),

              Text(
                'SAVED THEMES (${appearance.themes.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              ...appearance.themes.map((theme) {
                final selected =
                    appearance.selectedThemeName == theme.name;

                return Card(
                  elevation: selected ? 3 : 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Color(theme.base),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.grey,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Color(theme.header),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          top: Radius.circular(9),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      color: Color(theme.row),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Color(theme.accent),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          bottom: Radius.circular(9),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    theme.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      _colorDot(theme.base),
                                      _colorDot(theme.header),
                                      _colorDot(theme.row),
                                      _colorDot(theme.accent),
                                      _colorDot(theme.text),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            if (selected)
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                          ],
                        ),

                        const Divider(),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  appearance.selectSavedTheme(theme.name);
                                },
                                icon: Icon(
                                  selected
                                      ? Icons.check_circle
                                      : Icons.palette_outlined,
                                ),
                                label: Text(
                                  selected ? 'Active' : 'Select',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Edit theme',
                              onPressed: () {
                                _showThemeEditor(
                                  context,
                                  existingTheme: theme,
                                );
                              },
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete theme',
                              onPressed: () {
                                _confirmDeleteTheme(context, theme);
                              },
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const Divider(height: 36),

              // ==========================================
              // BACKGROUND LIBRARY
              // ==========================================

              const Text(
                'TABLE BACKGROUNDS',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Upload multiple images, keep them saved and select '
                'one active background for your standings poster.',
              ),

              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: appearance.addTableBackground,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Add Background Image'),
                ),
              ),

              const SizedBox(height: 16),

              if (appearance.tableBackgroundPaths.isEmpty)
                Container(
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color(appearance.tableBaseColor),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_outlined, size: 38),
                      SizedBox(height: 8),
                      Text('No backgrounds uploaded yet'),
                    ],
                  ),
                )
              else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SAVED BACKGROUNDS '
                      '(${appearance.tableBackgroundPaths.length})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _confirmDeleteAllBackgrounds(context);
                      },
                      child: const Text('Remove all'),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: appearance.tableBackgroundPaths.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final path =
                        appearance.tableBackgroundPaths[index];

                    final selected =
                        appearance.tableBackgroundPath == path;

                    final file = File(path);

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      elevation: selected ? 5 : 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          width: selected ? 3 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (file.existsSync())
                                  Image.file(
                                    file,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stack) {
                                      return const Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 35,
                                        ),
                                      );
                                    },
                                  )
                                else
                                  const Center(
                                    child: Icon(Icons.broken_image),
                                  ),

                                if (selected)
                                  Positioned(
                                    top: 7,
                                    left: 7,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'SELECTED',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: IconButton(
                                    tooltip: 'Delete background',
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black87,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () {
                                      _confirmDeleteBackground(
                                        context,
                                        path,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(
                            width: double.infinity,
                            child: TextButton.icon(
                              onPressed: () {
                                appearance.selectTableBackground(path);
                              },
                              icon: Icon(
                                selected
                                    ? Icons.check_circle
                                    : Icons.check_circle_outline,
                              ),
                              label: Text(
                                selected ? 'Selected' : 'Select background',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],

              const Divider(height: 36),

              // ==========================================
              // INDEPENDENT TOURNAMENT LOGO
              // ==========================================

              const Text(
                'TOURNAMENT LOGO',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (appearance.logoPath != null &&
                  File(appearance.logoPath!).existsSync())
                Center(
                  child: Image.file(
                    File(appearance.logoPath!),
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                )
              else
                const Center(
                  child: Text('No tournament logo selected.'),
                ),

              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: appearance.pickLogo,
                icon: const Icon(Icons.upload),
                label: const Text('Upload Tournament Logo'),
              ),

              OutlinedButton.icon(
                onPressed: appearance.resetLogo,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove Tournament Logo'),
              ),

              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // THEME COLOR DOT
  // --------------------------------------------------

  Widget _colorDot(int value) {
    return Container(
      width: 17,
      height: 17,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        color: Color(value),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey),
      ),
    );
  }
}
