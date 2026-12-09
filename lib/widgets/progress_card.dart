import 'package:flutter/material.dart';

import '../models/daily_habit_summary.dart';

/// Ringkasan menerima hasil kalkulasi bersama agar seluruh halaman konsisten.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.summary});

  final DailyHabitSummary summary;

  /// Menampilkan jumlah dan persentase terbaru dengan animasi progres singkat.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onPrimary;
    final fraction = summary.fraction;
    final percentage = summary.percentage;
    final remaining = summary.remainingCount;
    final message = summary.totalCount == 0
        ? 'Mulai dengan satu kebiasaan baik.'
        : remaining == 0
        ? 'Semua target hari ini tercapai. Kerja bagus!'
        : '$remaining kebiasaan lagi untuk menuntaskan harimu.';

    return Card(
      color: theme.colorScheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                Text(
                  'Progres hari ini',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$percentage%',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${summary.completedCount} dari ${summary.totalCount} kebiasaan selesai',
              style: theme.textTheme.bodyLarge?.copyWith(color: foreground),
            ),
            const SizedBox(height: 20),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: fraction, end: fraction),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: foreground,
                backgroundColor: foreground.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(8),
                semanticsLabel: 'Persentase kebiasaan selesai hari ini',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
