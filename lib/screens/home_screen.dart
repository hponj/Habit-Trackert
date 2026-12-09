import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../models/habit_tracking_action.dart';
import '../models/user_profile_model.dart';
import '../utils/date_helpers.dart';
import '../utils/habit_statistics.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/page_content.dart';
import '../widgets/progress_card.dart';

/// Dashboard membaca profil dan kebiasaan dari satu sumber di AppShell.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.habits,
    required this.date,
    required this.onAddHabit,
    required this.onViewHabits,
    this.showCompletedHabits = true,
    this.onTrackHabit,
  });

  final UserProfileModel profile;
  final List<HabitModel> habits;
  final DateTime date;
  final VoidCallback onAddHabit;
  final VoidCallback onViewHabits;
  final bool showCompletedHabits;
  final HabitTrackingCallback? onTrackHabit;

  /// Menyusun sapaan, ringkasan, dan daftar berdasarkan tanggal yang ditampilkan.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = normalizeDate(date);
    final todayHabits = habitsOnDate(habits, today);
    final summary = calculateDailySummary(habits, today);
    // Pengaturan hanya memfilter daftar, bukan total atau persentase progres.
    final visibleHabits = todayHabits.where((habit) {
      return showCompletedHabits || !habit.isCompletedOn(today);
    }).toList();

    return PageContent(
      children: [
        Text(
          formatIndonesianDate(today),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Halo, ${profile.name}!',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Luangkan waktu untuk kebiasaan baik hari ini.'),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onAddHabit,
          icon: const Icon(Icons.add),
          label: const Text('Tambah kebiasaan'),
        ),
        const SizedBox(height: 24),
        ProgressCard(summary: summary),
        const SizedBox(height: 28),
        // Wrap menurunkan tombol ke baris baru pada layar sempit atau teks besar.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                'Kebiasaan hari ini (${todayHabits.length})',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: onViewHabits,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!showCompletedHabits) ...[
          Text(
            '${visibleHabits.length} ditampilkan · kebiasaan selesai disembunyikan',
          ),
          const SizedBox(height: 12),
        ],
        if (todayHabits.isEmpty)
          const EmptyState(
            icon: Icons.spa_outlined,
            title: 'Belum ada kebiasaan hari ini',
            message:
                'Gunakan tombol Tambah kebiasaan untuk memulai rutinitasmu.',
          )
        else if (visibleHabits.isEmpty)
          const EmptyState(
            icon: Icons.task_alt_rounded,
            title: 'Semua kebiasaan hari ini selesai',
            message:
                'Aktifkan tampilan kebiasaan selesai di Profil untuk melihat daftarnya.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              // Lebar fleksibel tanpa tinggi tetap mencegah teks terpotong.
              final columns = constraints.maxWidth >= 720 ? 2 : 1;
              final cardWidth =
                  (constraints.maxWidth - (columns - 1) * 16) / columns;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final habit in visibleHabits)
                    SizedBox(
                      key: ValueKey(habit.id),
                      width: cardWidth,
                      child: HabitCard(
                        habit: habit,
                        date: today,
                        onTrackingAction: onTrackHabit == null
                            ? null
                            : (action) =>
                                  onTrackHabit!(habit.id, today, action),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}
