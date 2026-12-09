/// Hasil perhitungan bersama untuk Dashboard, grafik, dan statistik.
class DailyHabitSummary {
  const DailyHabitSummary({
    required this.date,
    required this.totalCount,
    required this.completedCount,
  }) : assert(completedCount >= 0),
       assert(totalCount >= completedCount);

  final DateTime date;
  final int totalCount;
  final int completedCount;

  /// Daftar kosong menghasilkan nol, sehingga tidak ada pembagian dengan nol.
  double get fraction => totalCount == 0 ? 0 : completedCount / totalCount;

  /// Persentase dibulatkan hanya untuk tampilan; rasio tetap mempertahankan presisi.
  int get percentage => (fraction * 100).round();

  /// Menghitung sisa habit yang belum mencapai target.
  int get remainingCount => totalCount - completedCount;

  /// Hari tanpa habit bukan hari berhasil dan tidak menambah streak.
  bool get isComplete => totalCount > 0 && completedCount == totalCount;
}
