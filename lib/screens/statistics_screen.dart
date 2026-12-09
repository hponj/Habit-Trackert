import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../utils/date_helpers.dart';
import '../utils/habit_statistics.dart';
import '../widgets/best_habit_card.dart';
import '../widgets/page_content.dart';
import '../widgets/statistic_card.dart';
import '../widgets/streak_card.dart';
import '../widgets/weekly_chart.dart';

/// Statistik membaca daftar yang sama dengan Dashboard dan My Habits.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, required this.habits, required this.date});

  final List<HabitModel> habits;
  final DateTime date;

  /// Menjelaskan aturan perhitungan langsung di aplikasi.
  void _showCalculationInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Cara perhitungan'),
        content: const Text(
          'Progres harian = jumlah habit selesai ÷ jumlah habit yang berlaku × 100%. '
          'Habit selesai saat progres mencapai target. Daftar kosong bernilai 0%.\n\n'
          'Grafik memuat tujuh tanggal terakhir, termasuk hari ini. Habit baru '
          'dihitung sejak tanggal pembuatannya.\n\n'
          'Streak menghitung hari beruntun ketika seluruh target tercapai. '
          'Jika hari ini belum selesai, hitungan dimulai dari kemarin. '
          'Hari gagal atau tanpa habit memutus streak.\n\n'
          'Habit terbaik memakai rasio hari selesai terhadap hari yang berlaku '
          'dalam tujuh hari terakhir. Jika sama, dipilih yang lebih banyak '
          'hari selesai, lalu nama berdasarkan abjad.\n\n'
          'Menghapus habit turut menghapus riwayatnya dari perhitungan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  /// Menghitung ulang dari sumber lokal setiap kali state induk diperbarui.
  @override
  Widget build(BuildContext context) {
    final today = calculateDailySummary(habits, date);
    final week = calculateWeeklyProgress(habits, date);
    final streak = calculateCurrentStreak(habits, date);
    final best = calculateBestHabit(habits, date);
    final theme = Theme.of(context);
    return PageContent(
      children: [
        Text(
          'Lihat perjalananmu',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(formatIndonesianDate(date)),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720
                ? 3
                : constraints.maxWidth >= 500
                ? 2
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: width,
                  child: StatisticCard(
                    key: const ValueKey('stats-total'),
                    label: 'Total kebiasaan',
                    value: '${today.totalCount}',
                    icon: Icons.checklist_rounded,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatisticCard(
                    key: const ValueKey('stats-completed'),
                    label: 'Selesai hari ini',
                    value: '${today.completedCount}',
                    icon: Icons.task_alt_rounded,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatisticCard(
                    key: const ValueKey('stats-percentage'),
                    label: 'Keberhasilan hari ini',
                    value: '${today.percentage}%',
                    icon: Icons.pie_chart_outline_rounded,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        WeeklyChart(days: week),
        const SizedBox(height: 24),
        StreakCard(streak: streak, todayComplete: today.isComplete),
        const SizedBox(height: 16),
        BestHabitCard(performance: best),
        const SizedBox(height: 20),
        TextButton.icon(
          onPressed: () => _showCalculationInfo(context),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.info_outline_rounded),
          label: const Text('Cara perhitungan'),
        ),
      ],
    );
  }
}
