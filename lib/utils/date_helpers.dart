/// Mengambil tanggal lokal tanpa jam agar perbandingan hari konsisten.
DateTime normalizeDate(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Menggeser tanggal kalender, termasuk lintas bulan/tahun dan perubahan zona waktu.
DateTime shiftCalendarDate(DateTime date, int days) {
  final day = normalizeDate(date);
  return DateTime(day.year, day.month, day.day + days);
}

/// Menjadwalkan tengah malam kalender lokal, bukan menambah 24 jam secara tetap.
Duration timeUntilNextLocalDay(DateTime date) {
  final local = date.toLocal();
  final nextDay = DateTime(local.year, local.month, local.day + 1);
  return nextDay.difference(local);
}

/// Membuat kunci catatan harian, misalnya 2026-12-08.
String dateKey(DateTime date) {
  final day = normalizeDate(date);
  final year = day.year.toString().padLeft(4, '0');
  final month = day.month.toString().padLeft(2, '0');
  final dayOfMonth = day.day.toString().padLeft(2, '0');
  return '$year-$month-$dayOfMonth';
}

/// Memformat tanggal Indonesia tanpa package atau akses internet.
String formatIndonesianDate(DateTime date) {
  const weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  final day = normalizeDate(date);
  return '${weekdays[day.weekday - 1]}, '
      '${day.day} ${months[day.month - 1]} ${day.year}';
}
