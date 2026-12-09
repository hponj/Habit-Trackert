import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/data/dummy_habits.dart';
import 'package:habit_tracker/models/habit_daily_record.dart';
import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/utils/date_helpers.dart';
import 'package:habit_tracker/utils/habit_statistics.dart';

/// Membuat riwayat kecil dengan hari selesai eksplisit untuk menguji aturan bisnis.
HabitModel historyHabit({
  required String id,
  required String name,
  required DateTime createdAt,
  required List<DateTime> completedDays,
}) {
  return HabitModel(
    id: id,
    name: name,
    category: 'Lifestyle',
    iconKey: 'lifestyle',
    dailyTarget: 1,
    unit: 'kali',
    createdAt: createdAt,
    dailyRecords: {
      for (final day in completedDays)
        dateKey(day): HabitDailyRecord(date: day, progress: 1, target: 1),
    },
  );
}

/// Memverifikasi angka contoh, aturan tanggal, streak, dan pemeringkatan.
void main() {
  final today = DateTime(2026, 12, 8);

  test(
    'Dummy menghasilkan tujuh hari konsisten, streak 4, dan Read Books terbaik',
    () {
      final habits = createDummyHabits(today);
      final week = calculateWeeklyProgress(habits, today);
      expect(week.length, 7);
      expect(week.first.date, DateTime(2026, 12, 2));
      expect(week.last.date, today);
      expect(week.map((day) => day.percentage).toList(), [
        40,
        60,
        100,
        100,
        100,
        100,
        60,
      ]);
      expect(week.map((day) => day.totalCount).toList(), [5, 5, 5, 5, 5, 5, 5]);
      expect(calculateCurrentStreak(habits, today), 4);
      final best = calculateBestHabit(habits, today)!;
      expect(best.habit.name, 'Read Books');
      expect(best.completedDays, 7);
      expect(best.eligibleDays, 7);
      expect(best.percentage, 100);
    },
  );

  test(
    'Grafik melintasi pergantian tahun tanpa tanggal hilang atau duplikat',
    () {
      final date = DateTime(2027, 1, 2, 23, 30);
      final week = calculateWeeklyProgress(createDummyHabits(date), date);
      expect(week.map((day) => dateKey(day.date)).toList(), [
        '2026-12-27',
        '2026-12-28',
        '2026-12-29',
        '2026-12-30',
        '2026-12-31',
        '2027-01-01',
        '2027-01-02',
      ]);
    },
  );

  test('Habit baru hanya menambah penyebut sejak tanggal pembuatannya', () {
    final habits = createDummyHabits(today);
    final fresh = historyHabit(
      id: 'new',
      name: 'Habit baru',
      createdAt: today,
      completedDays: [],
    );
    final week = calculateWeeklyProgress([...habits, fresh], today);
    expect(week.last.totalCount, 6);
    expect(week.last.percentage, 50);
    expect(week[5].totalCount, 5);
    expect(week[5].percentage, 100);
    expect(calculateCurrentStreak([...habits, fresh], today), 4);
  });

  test(
    'Streak bertambah, kembali saat dibatalkan, dan terputus pada hari gagal',
    () {
      final habits = createDummyHabits(today);
      final full = habits
          .map((habit) => habit.withProgress(today, habit.dailyTarget))
          .toList();
      expect(calculateCurrentStreak(full, today), 5);
      final undone = [...full];
      undone[0] = undone[0].withProgress(today, 0);
      expect(calculateCurrentStreak(undone, today), 4);

      final broken = [...full];
      broken[0] = broken[0].withProgress(DateTime(2026, 12, 7), 0);
      expect(calculateCurrentStreak(broken, today), 1);
      broken[0] = broken[0].withProgress(today, 0);
      expect(calculateCurrentStreak(broken, today), 0);
    },
  );

  test(
    'Streak memakai riwayat lebih dari tujuh hari dan berhenti sebelum dibuat',
    () {
      final days = List.generate(
        12,
        (index) => shiftCalendarDate(today, index - 11),
      );
      final habit = historyHabit(
        id: 'long',
        name: 'Konsisten',
        createdAt: days.first,
        completedDays: days,
      );
      expect(calculateWeeklyProgress([habit], today).length, 7);
      expect(calculateCurrentStreak([habit], today), 12);
      expect(calculateCurrentStreak([habit.withProgress(today, 0)], today), 11);
      expect(calculateCurrentStreak([habit], shiftCalendarDate(today, 2)), 0);
    },
  );

  test('Edit target hari ini tidak mengubah statistik historis', () {
    final habits = createDummyHabits(today);
    habits[1] = habits[1].updateDetails(
      name: 'Read Books',
      category: 'Education',
      iconKey: 'book',
      dailyTarget: 15,
      unit: 'halaman',
      date: today,
    );
    final week = calculateWeeklyProgress(habits, today);
    expect(week.last.percentage, 40);
    expect(week[5].percentage, 100);
    expect(habits[1].targetOn(DateTime(2026, 12, 7)), 10);
    expect(calculateCurrentStreak(habits, today), 4);
    expect(calculateBestHabit(habits, today)!.habit.id, 'water');
  });

  test('Hapus habit mengeluarkan seluruh riwayatnya dari statistik', () {
    final habits = createDummyHabits(today)
      ..removeWhere((habit) => habit.id == 'book');
    final week = calculateWeeklyProgress(habits, today);
    expect(week.last.totalCount, 4);
    expect(week.last.completedCount, 2);
    expect(week.last.percentage, 50);
    expect(week.first.percentage, 25);
    expect(calculateBestHabit(habits, today)!.habit.id, 'water');
    expect(calculateCurrentStreak(habits, today), 4);
  });

  test('Best habit membandingkan rasio, jumlah hari selesai, lalu abjad', () {
    final start = shiftCalendarDate(today, -6);
    final fullWeek = historyHabit(
      id: 'week',
      name: 'Zeta',
      createdAt: start,
      completedDays: List.generate(
        7,
        (index) => shiftCalendarDate(start, index),
      ),
    );
    final newHabit = historyHabit(
      id: 'new',
      name: 'Alpha',
      createdAt: today,
      completedDays: [today],
    );
    expect(calculateBestHabit([newHabit, fullWeek], today)!.habit.id, 'week');

    final twoOfThree = historyHabit(
      id: 'ratio',
      name: 'Zeta',
      createdAt: shiftCalendarDate(today, -2),
      completedDays: [today, shiftCalendarDate(today, -1)],
    );
    final fourOfSeven = historyHabit(
      id: 'count',
      name: 'Alpha',
      createdAt: start,
      completedDays: List.generate(
        4,
        (index) => shiftCalendarDate(today, -index),
      ),
    );
    expect(
      calculateBestHabit([fourOfSeven, twoOfThree], today)!.habit.id,
      'ratio',
    );

    final alpha = historyHabit(
      id: 'alpha',
      name: 'Alpha',
      createdAt: today,
      completedDays: [today],
    );
    final beta = historyHabit(
      id: 'beta',
      name: 'Beta',
      createdAt: today,
      completedDays: [today],
    );
    expect(calculateBestHabit([beta, alpha], today)!.habit.id, 'alpha');
    expect(calculateBestHabit([alpha, beta], today)!.habit.id, 'alpha');
  });

  test(
    'Hari tanpa habit atau penyelesaian menghasilkan nol dan tanpa best habit',
    () {
      final future = historyHabit(
        id: 'future',
        name: 'Besok',
        createdAt: shiftCalendarDate(today, 1),
        completedDays: [shiftCalendarDate(today, 1)],
      );
      final emptyHabit = historyHabit(
        id: 'empty',
        name: 'Belum selesai',
        createdAt: shiftCalendarDate(today, -6),
        completedDays: [],
      );
      for (final habits in [
        <HabitModel>[],
        [future],
        [emptyHabit],
      ]) {
        expect(calculateCurrentStreak(habits, today), 0);
        expect(calculateBestHabit(habits, today), isNull);
        expect(
          calculateWeeklyProgress(
            habits,
            today,
          ).every((day) => day.percentage == 0),
          isTrue,
        );
      }
      expect(calculateDailySummary([], today).isComplete, isFalse);
    },
  );
}
