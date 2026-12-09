import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_performance.dart';
import 'category_chip.dart';
import 'empty_state.dart';

/// Menampilkan pemenang periode tujuh hari atau keadaan tanpa penyelesaian.
class BestHabitCard extends StatelessWidget {
  const BestHabitCard({super.key, required this.performance});

  final HabitPerformance? performance;

  /// Angka keberhasilan berasal dari hari selesai dibagi hari habit berlaku.
  @override
  Widget build(BuildContext context) {
    final result = performance;
    if (result == null) {
      return const EmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'Belum ada kebiasaan terbaik',
        message: 'Selesaikan satu kebiasaan untuk mulai melihat performamu.',
      );
    }
    final theme = Theme.of(context);
    final habit = result.habit;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Kebiasaan terbaik', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  iconForHabit(habit.iconKey),
                  color: colorForCategory(habit.category),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    key: const ValueKey('best-habit-name'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: CategoryChip(category: habit.category),
            ),
            const SizedBox(height: 16),
            Text(
              '${result.percentage}% keberhasilan',
              key: const ValueKey('best-habit-percentage'),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${result.completedDays} dari ${result.eligibleDays} hari tercapai '
              'dalam periode 7 hari terakhir.',
            ),
          ],
        ),
      ),
    );
  }
}
