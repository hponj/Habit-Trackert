import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_model.dart';
import '../models/habit_tracking_action.dart';
import 'category_chip.dart';

/// Kartu ringkas yang membaca target dan progres dari catatan habit.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.date,
    this.onEdit,
    this.onDelete,
    this.onTrackingAction,
  });

  final HabitModel habit;
  final DateTime date;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<HabitTrackingAction>? onTrackingAction;

  /// Menampilkan progres dan mengirim aksi; AppShell menjadi pemilik perubahan.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = habit.progressOn(date);
    final target = habit.targetOn(date);
    final completed = habit.isCompletedOn(date);
    final color = colorForCategory(habit.category);
    final statusColor = completed
        ? const Color(0xFF166534)
        : theme.colorScheme.onSurfaceVariant;
    final fraction = target > 0
        ? (progress / target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Card(
      color: completed ? const Color(0xFFF0FDF4) : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: completed
              ? const Color(0xFFBBF7D0)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(iconForHabit(habit.iconKey), color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Ikon ini adalah indikator, bukan checkbox interaktif.
                Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.timelapse_rounded,
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CategoryChip(category: habit.category),
                Text(
                  '$progress / $target ${habit.unit}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: fraction, end: fraction),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 5,
                color: color,
                backgroundColor: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                semanticsLabel:
                    'Progres ${habit.name}: $progress dari $target ${habit.unit}',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              completed
                  ? 'Target tercapai'
                  : progress == 0
                  ? 'Belum dimulai'
                  : 'Sedang berjalan',
              style: theme.textTheme.labelMedium?.copyWith(color: statusColor),
            ),
            if (onTrackingAction != null && habit.isActiveOn(date)) ...[
              const SizedBox(height: 16),
              // Tombol turun baris saat teks membesar; tidak ada tinggi tetap.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton.outlined(
                    key: ValueKey('decrement-${habit.id}'),
                    tooltip: 'Kurangi progres ${habit.name}',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: progress > 0
                        ? () => onTrackingAction!(HabitTrackingAction.decrement)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  IconButton.outlined(
                    key: ValueKey('increment-${habit.id}'),
                    tooltip: 'Tambah progres ${habit.name}',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: progress < target
                        ? () => onTrackingAction!(HabitTrackingAction.increment)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                  FilledButton.tonalIcon(
                    key: ValueKey('complete-${habit.id}'),
                    onPressed: () => onTrackingAction!(
                      completed
                          ? HabitTrackingAction.reset
                          : HabitTrackingAction.complete,
                    ),
                    icon: Icon(
                      completed ? Icons.undo_rounded : Icons.check_rounded,
                    ),
                    label: Text(
                      completed ? 'Batalkan selesai' : 'Tandai selesai',
                    ),
                  ),
                ],
              ),
            ],
            if (onEdit != null || onDelete != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (onEdit != null)
                    TextButton.icon(
                      key: ValueKey('edit-${habit.id}'),
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  if (onDelete != null)
                    TextButton.icon(
                      key: ValueKey('delete-${habit.id}'),
                      onPressed: onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Hapus'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
