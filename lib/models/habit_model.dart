import 'habit_daily_record.dart';
import '../utils/date_helpers.dart';

/// Data kebiasaan dan pembacaan progres berdasarkan tanggal lokal.
class HabitModel {
  const HabitModel({
    required this.id,
    required this.name,
    required this.category,
    required this.iconKey,
    required this.dailyTarget,
    required this.unit,
    required this.createdAt,
    this.dailyRecords = const {},
  });

  final String id;
  final String name;
  final String category;
  final String iconKey;
  final int dailyTarget;
  final String unit;
  final DateTime createdAt;

  // Kunci yyyy-MM-dd memisahkan progres setiap hari.
  final Map<String, HabitDailyRecord> dailyRecords;

  /// Habit mulai berlaku pada tanggal pembuatannya dalam kalender lokal.
  bool isActiveOn(DateTime date) {
    return !normalizeDate(createdAt).isAfter(normalizeDate(date));
  }

  /// Membaca progres pada tanggal tertentu; tanpa catatan berarti nol.
  int progressOn(DateTime date) {
    return dailyRecords[dateKey(date)]?.progress ?? 0;
  }

  /// Memakai target historis bila tersedia, atau target harian saat ini.
  int targetOn(DateTime date) {
    return dailyRecords[dateKey(date)]?.target ?? dailyTarget;
  }

  /// Status selesai diturunkan dari progres, bukan boolean yang terpisah.
  bool isCompletedOn(DateTime date) {
    final target = targetOn(date);
    return target > 0 && progressOn(date) >= target;
  }

  /// Menulis salinan catatan satu hari dengan progres dibatasi nol sampai target.
  HabitModel withProgress(DateTime date, int progress) {
    final day = normalizeDate(date);
    if (!isActiveOn(day)) {
      throw ArgumentError('Tanggal progres tidak boleh sebelum habit dibuat.');
    }
    final target = targetOn(day);
    final records = Map<String, HabitDailyRecord>.of(dailyRecords);
    records[dateKey(day)] = HabitDailyRecord(
      date: day,
      progress: progress.clamp(0, target),
      target: target,
    );
    return HabitModel(
      id: id,
      name: name,
      category: category,
      iconKey: iconKey,
      dailyTarget: dailyTarget,
      unit: unit,
      createdAt: createdAt,
      dailyRecords: records,
    );
  }

  /// Mengedit detail tanpa mengubah ID, tanggal mulai, atau riwayat sebelumnya.
  HabitModel updateDetails({
    required String name,
    required String category,
    required String iconKey,
    required int dailyTarget,
    required String unit,
    required DateTime date,
  }) {
    assert(dailyTarget > 0);
    final today = normalizeDate(date);
    // Salin map agar objek sebelumnya tidak ikut berubah sebelum disimpan.
    final records = Map<String, HabitDailyRecord>.of(dailyRecords);
    records[dateKey(today)] = HabitDailyRecord(
      date: today,
      progress: progressOn(today).clamp(0, dailyTarget),
      target: dailyTarget,
    );
    return HabitModel(
      id: id,
      name: name,
      category: category,
      iconKey: iconKey,
      dailyTarget: dailyTarget,
      unit: unit,
      createdAt: createdAt,
      dailyRecords: records,
    );
  }
}
