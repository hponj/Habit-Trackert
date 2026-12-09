import 'package:flutter/material.dart';

/// Menampilkan current streak yang dihitung dari seluruh riwayat lokal.
class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.streak,
    required this.todayComplete,
  });

  final int streak;
  final bool todayComplete;

  /// Membedakan streak yang sudah termasuk hari ini dan yang sampai kemarin.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = streak == 0
        ? 'Selesaikan seluruh target hari ini untuk memulai streak.'
        : todayComplete
        ? 'Seluruh target hari ini tercapai. Pertahankan besok!'
        : 'Streak sampai kemarin. Selesaikan seluruh target hari ini untuk menambahnya.';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                Icons.local_fire_department_rounded,
                size: 32,
                color: Color(0xFFB45309),
              ),
            ),
            const SizedBox(height: 12),
            Text('Current streak', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '$streak hari',
              key: const ValueKey('current-streak-value'),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(message),
          ],
        ),
      ),
    );
  }
}
