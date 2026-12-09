/// Kontrak catatan harian; logika tracking ditambahkan pada Fase 5.
class HabitDailyRecord {
  const HabitDailyRecord({
    required this.date,
    required this.progress,
    required this.target,
  });

  final DateTime date;
  final int progress;

  // Target disimpan per tanggal agar perubahan target tidak mengubah masa lalu.
  final int target;
}
