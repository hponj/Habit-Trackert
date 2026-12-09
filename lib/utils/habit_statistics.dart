import '../models/daily_habit_summary.dart';
import '../models/habit_model.dart';
import '../models/habit_performance.dart';
import 'date_helpers.dart';

/// Memilih habit yang sudah berlaku pada tanggal yang diminta.
List<HabitModel> habitsOnDate(Iterable<HabitModel> habits, DateTime date) {
  return habits.where((habit) => habit.isActiveOn(date)).toList();
}

/// Menghitung ringkasan dari data asli, sebelum filter tampilan pengguna.
DailyHabitSummary calculateDailySummary(
  Iterable<HabitModel> habits,
  DateTime date,
) {
  final day = normalizeDate(date);
  final activeHabits = habitsOnDate(habits, day);
  return DailyHabitSummary(
    date: day,
    totalCount: activeHabits.length,
    completedCount: activeHabits
        .where((habit) => habit.isCompletedOn(day))
        .length,
  );
}

/// Menghasilkan tepat tujuh hari, berurutan dari enam hari lalu sampai hari ini.
List<DailyHabitSummary> calculateWeeklyProgress(
  Iterable<HabitModel> habits,
  DateTime date,
) {
  final source = habits.toList();
  return List.generate(
    7,
    (index) =>
        calculateDailySummary(source, shiftCalendarDate(date, index - 6)),
  );
}

/// Menghitung hari berhasil beruntun; hari ini yang belum selesai diberi waktu.
int calculateCurrentStreak(Iterable<HabitModel> habits, DateTime date) {
  final source = habits.toList();
  var cursor = normalizeDate(date);
  if (!calculateDailySummary(source, cursor).isComplete) {
    cursor = shiftCalendarDate(cursor, -1);
  }
  var streak = 0;
  // Tidak dibatasi tujuh hari: berhenti pada hari gagal atau tanpa habit.
  while (calculateDailySummary(source, cursor).isComplete) {
    streak++;
    cursor = shiftCalendarDate(cursor, -1);
  }
  return streak;
}

/// Memilih performa terbaik hanya dari tanggal yang sudah berlaku untuk habit.
HabitPerformance? calculateBestHabit(
  Iterable<HabitModel> habits,
  DateTime date,
) {
  final days = List.generate(7, (index) => shiftCalendarDate(date, index - 6));
  final candidates = <HabitPerformance>[];
  for (final habit in habits) {
    final eligible = days.where(habit.isActiveOn).toList();
    final completed = eligible.where(habit.isCompletedOn).length;
    if (eligible.isEmpty || completed == 0) continue;
    candidates.add(
      HabitPerformance(
        habit: habit,
        completedDays: completed,
        eligibleDays: eligible.length,
      ),
    );
  }
  if (candidates.isEmpty) return null;
  candidates.sort(_comparePerformance);
  return candidates.first;
}

/// Urutan: rasio terbesar, hari selesai terbanyak, nama alfabetis, lalu ID stabil.
int _comparePerformance(HabitPerformance left, HabitPerformance right) {
  // Perkalian silang menghindari pembulatan persentase saat membandingkan rasio.
  final ratioComparison = (right.completedDays * left.eligibleDays).compareTo(
    left.completedDays * right.eligibleDays,
  );
  if (ratioComparison != 0) return ratioComparison;
  final countComparison = right.completedDays.compareTo(left.completedDays);
  if (countComparison != 0) return countComparison;
  final nameComparison = left.habit.name.toLowerCase().compareTo(
    right.habit.name.toLowerCase(),
  );
  return nameComparison != 0
      ? nameComparison
      : left.habit.id.compareTo(right.habit.id);
}
