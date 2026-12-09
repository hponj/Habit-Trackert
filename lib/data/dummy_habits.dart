import '../models/habit_daily_record.dart';
import '../models/habit_model.dart';
import '../utils/date_helpers.dart';

/// Membuat data baru sekali per sesi; tanggal dapat ditentukan saat pengujian.
List<HabitModel> createDummyHabits(DateTime date) {
  final today = normalizeDate(date);
  final firstDay = shiftCalendarDate(today, -6);

  // Tiga target penuh dan dua target parsial menghasilkan progres 60%.
  const examples = [
    (
      id: 'exercise',
      name: 'Morning Exercise',
      category: 'Health',
      target: 20,
      unit: 'menit',
      progress: 20,
    ),
    (
      id: 'book',
      name: 'Read Books',
      category: 'Education',
      target: 10,
      unit: 'halaman',
      progress: 10,
    ),
    (
      id: 'code',
      name: 'Learn Programming',
      category: 'Productivity',
      target: 30,
      unit: 'menit',
      progress: 30,
    ),
    (
      id: 'water',
      name: 'Drink Water',
      category: 'Health',
      target: 8,
      unit: 'gelas',
      progress: 4,
    ),
    (
      id: 'prayer',
      name: 'Pray on Time',
      category: 'Spiritual',
      target: 5,
      unit: 'kali',
      progress: 2,
    ),
  ];

  return examples.map((example) {
    final records = <String, HabitDailyRecord>{};
    for (var offset = 6; offset >= 0; offset--) {
      final day = shiftCalendarDate(today, -offset);
      // Empat hari sebelum hari ini penuh; dua hari sebelumnya 40% dan 60%.
      // Read Books selesai tujuh hari, sehingga menjadi best habit awal.
      final completed =
          offset <= 4 ||
          example.id == 'book' ||
          example.id == 'water' ||
          (offset == 5 && example.id == 'exercise');
      final progress = offset == 0
          ? example.progress
          : completed
          ? example.target
          : 0;
      records[dateKey(day)] = HabitDailyRecord(
        date: day,
        progress: progress,
        target: example.target,
      );
    }
    return HabitModel(
      id: example.id,
      name: example.name,
      category: example.category,
      iconKey: example.id,
      dailyTarget: example.target,
      unit: example.unit,
      createdAt: firstDay,
      dailyRecords: records,
    );
  }).toList();
}
