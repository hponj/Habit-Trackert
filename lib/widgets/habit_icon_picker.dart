import 'package:flutter/material.dart';

import '../data/habit_options.dart';

/// Pemilih ikon terkontrol; pilihan disimpan oleh state form.
class HabitIconPicker extends StatelessWidget {
  const HabitIconPicker({
    super.key,
    required this.selectedKey,
    required this.onChanged,
  });

  final String selectedKey;
  final ValueChanged<String> onChanged;

  /// Wrap membuat pilihan turun baris tanpa melampaui layar kecil.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 16,
      children: [
        for (final entry in habitIcons.entries)
          SizedBox(
            width: 80,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Pilih ikon ${habitIconLabels[entry.key]}',
                  isSelected: selectedKey == entry.key,
                  onPressed: () => onChanged(entry.key),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(56, 56),
                    side: BorderSide(
                      color: selectedKey == entry.key
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  icon: Icon(entry.value),
                ),
                const SizedBox(height: 6),
                Text(
                  habitIconLabels[entry.key]!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
