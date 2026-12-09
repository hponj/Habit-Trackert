import 'package:flutter/material.dart';

import '../data/habit_options.dart';

/// Label kategori informatif; bukan tombol filter pada fase ini.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category});

  final String category;

  /// Membedakan kategori melalui teks dan aksen warna.
  @override
  Widget build(BuildContext context) {
    final color = colorForCategory(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
