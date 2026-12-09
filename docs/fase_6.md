# Fase 6 — Statistik dan Streak

Implementasi memakai Flutter, Dart, Material 3, data lokal, dan state sederhana.
Grafik dibuat dari widget Flutter tanpa package chart, backend, atau API.

## Fitur selesai

- Total kebiasaan yang berlaku hari ini.
- Jumlah kebiasaan selesai hari ini.
- Persentase keberhasilan harian.
- Grafik tujuh hari terakhir, termasuk hari ini.
- Detail tanggal, jumlah selesai, dan persentase saat batang dipilih.
- Current streak dari seluruh riwayat yang tersedia.
- Habit dengan performa terbaik selama tujuh hari terakhir.
- Dialog penjelasan rumus melalui tombol Cara perhitungan.
- Perubahan statistik langsung mengikuti tracking, tambah, edit, dan hapus.

## Data demo awal

| Ringkasan | Hasil |
|---|---|
| Total kebiasaan | 5 |
| Selesai hari ini | 3 |
| Keberhasilan hari ini | 60% |
| Current streak | 4 hari |
| Habit terbaik | Read Books |
| Performa Read Books | 7 dari 7 hari, yaitu 100% |

Grafik dari tanggal terlama ke terbaru: **40%, 60%, 100%, 100%, 100%, 100%, 60%**.
Terdapat 28 penyelesaian dari 35 target harian.
Semua angka dihitung dari catatan habit, bukan konstanta di widget statistik.

Tanggal dibuat relatif terhadap tanggal aplikasi dijalankan. Fase ini memperluas
dummy data dari catatan hari ini menjadi tujuh hari. Tanggal mulai lima habit
demo disesuaikan ke enam hari lalu agar riwayatnya berlaku secara konsisten.
Habit yang ditambahkan pengguna tetap mulai pada hari pembuatannya.

## Rumus perhitungan

### Progres harian

```text
Selesai = progres tanggal tersebut >= target tanggal tersebut
Jumlah habit = habit dengan tanggal mulai <= tanggal yang dihitung
Progres = jumlah habit selesai / jumlah habit yang berlaku × 100%
```

Contoh 3/5 = 60%. Daftar kosong menghasilkan 0%.
Progres parsial belum dihitung sebagai penyelesaian habit.
Persentase dibulatkan hanya ketika ditampilkan.

### Grafik tujuh hari

Periode selalu enam hari sebelum tanggal aktif sampai tanggal aktif.
Setiap batang memakai rumus harian yang sama dengan Dashboard.
Hari sebelum ada habit ditampilkan dengan tanda — dan detail
“Belum ada kebiasaan pada tanggal ini.”
Hari dengan habit tetapi tanpa penyelesaian memiliki nilai 0%.

### Current streak

Satu hari berhasil jika ada minimal satu habit yang berlaku dan seluruhnya selesai.

1. Jika hari ini berhasil, mulai menghitung dari hari ini.
2. Jika hari ini belum berhasil, mulai menghitung dari kemarin.
3. Mundur satu tanggal kalender selama setiap hari berhasil.
4. Berhenti pada hari gagal atau hari tanpa habit.

Hitungan tidak dibatasi tujuh hari. Empat hari terakhir penuh dan hari ini belum
selesai menghasilkan streak 4 hari. Jika seluruh target hari ini diselesaikan,
streak menjadi 5 hari. Membatalkan satu target hari ini mengembalikannya ke 4.

### Habit terbaik

```text
Keberhasilan habit =
hari selesai / hari habit berlaku dalam periode tujuh hari × 100%
```

Tanggal sebelum habit dibuat tidak masuk penyebut.
Urutan pemilihan: rasio terbesar, jumlah hari selesai terbanyak, nama berdasarkan
abjad, lalu ID sebagai pembanding stabil jika namanya identik.
Perbandingan rasio menggunakan perkalian silang agar pembulatan tampilan tidak
mengubah peringkat. Habit tanpa penyelesaian belum menjadi kandidat.

## Sinkronisasi dan alasan perubahan

- AppShell tetap menjadi pemilik data. StatisticsScreen menerima daftar dan
  tanggal yang sama dengan Dashboard dan My Habits.
- Fungsi statistik berada di habit_statistics.dart agar satu rumus digunakan
  oleh semua halaman.
- StatisticsScreen menghitung ulang saat induk memanggil setState.
- WeeklyChart menyimpan pilihan tanggal saja, bukan salinan angka statistik.
- Hari yang dipilih tetap dipertahankan selama berada dalam periode.
  Pilihan hari ini mengikuti pergantian hari; tanggal yang keluar periode
  diganti dengan tanggal terbaru.
- Mengedit target mempertahankan target pada riwayat sebelumnya.
- Menghapus habit menghapus kontribusi seluruh riwayat habit tersebut.
- Pengaturan menyembunyikan habit selesai hanya memengaruhi daftar Dashboard.
  Statistik tetap menghitung semua habit.

## Desain dan aksesibilitas

- Kartu ringkasan menyesuaikan jumlah kolom terhadap lebar layar.
- Grafik menggunakan InkWell untuk klik dan keyboard, serta Semantics untuk
  pembaca layar.
- Pada layar sempit atau teks besar, grafik dapat digulir horizontal.
  Ketujuh tanggal tetap tersedia dengan ukuran target sentuh yang memadai.
- Nilai nol memiliki tinggi batang nol.
- Warna, label persentase, dan panel detail menjelaskan nilai setiap batang.
- Animasi menghormati pengaturan pengurangan gerak perangkat.
- Halaman tetap bisa digulir secara vertikal.

## Menjalankan aplikasi

```powershell
flutter pub get
flutter run -d chrome
```

Gunakan hot restart jika masih menjalankan data demo fase sebelumnya.
Untuk build web:

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 5081 --bind 127.0.0.1 --directory build/web
```

Buka http://127.0.0.1:5081/ setelah server berjalan, lalu pilih tab Statistik.

## Pengujian manual

1. Buka Statistik dan periksa nilai awal 5 habit, 3 selesai, 60%, serta streak 4.
2. Pilih batang tertua: detail menunjukkan 2/5 selesai atau 40%.
3. Pada Beranda, selesaikan Drink Water. Statistik menjadi 4/5 atau 80%.
4. Selesaikan Pray on Time. Statistik menjadi 100% dan streak 5 hari.
5. Batalkan satu penyelesaian. Persentase dan streak langsung diperbarui.
6. Tambahkan habit baru; penyebut hari ini bertambah, hari sebelumnya tetap.
7. Edit target atau hapus habit, lalu periksa grafik dan best habit.
8. Uji Cara perhitungan dan tutup dialognya.
9. Pada layar kecil, geser grafik dan pilih tanggal yang berbeda.

## Pengujian otomatis

```powershell
flutter analyze
flutter test
flutter test test/habit_statistics_test.dart test/statistics_screen_test.dart
```

Pengujian mencakup data kosong, hari gagal, streak melebihi tujuh hari,
pergantian tahun, target historis, habit baru, penghapusan, tie-break best habit,
tracking lintas halaman, perubahan periode grafik, dan teks diperbesar.

## Checklist Fase 6

- [x] Total kebiasaan.
- [x] Jumlah selesai hari ini.
- [x] Persentase keberhasilan.
- [x] Grafik tujuh hari.
- [x] Pemilihan detail tanggal.
- [x] Current streak.
- [x] Best habit.
- [x] Riwayat dummy lokal.
- [x] Sinkronisasi dengan tracking dan manajemen habit.
- [x] Penjelasan rumus, kode lengkap, dan pengujian.

Seluruh fase 1–6 telah diimplementasikan. Data tetap berada di memori selama sesi
dan kembali ke dummy awal ketika aplikasi dimulai ulang.

## File dibuat atau diubah

| File | Fungsi |
|---|---|
| `lib/utils/date_helpers.dart` | Pergeseran tanggal kalender lintas bulan/tahun. |
| `lib/models/daily_habit_summary.dart` | Status hari berhasil untuk aturan streak. |
| `lib/models/habit_performance.dart` | Hasil performa habit pada periode tujuh hari. |
| `lib/utils/habit_statistics.dart` | Rumus harian, grafik mingguan, streak, dan best habit. |
| `lib/data/dummy_habits.dart` | Dummy data beserta tujuh hari riwayat relatif. |
| `lib/widgets/statistic_card.dart` | Kartu jumlah dan persentase responsif. |
| `lib/widgets/streak_card.dart` | Current streak dan penjelasan status hari ini. |
| `lib/widgets/best_habit_card.dart` | Habit terbaik atau tampilan tanpa pencapaian. |
| `lib/widgets/weekly_chart.dart` | Grafik interaktif tujuh tanggal tanpa package chart. |
| `lib/screens/statistics_screen.dart` | Halaman Statistik dengan penjelasan rumus. |
| `lib/screens/app_shell.dart` | Mengirim sumber habit dan tanggal aktif ke Statistik. |
| `test/habit_tracking_test.dart` | Menyesuaikan fixture tanggal dengan riwayat dummy baru. |
| `test/habit_statistics_test.dart` | Pengujian rumus, streak, riwayat, dan pemeringkatan. |
| `test/statistics_screen_test.dart` | Pengujian sinkronisasi, grafik, dan responsivitas. |
| `tool/export_phase_6.py` | Generator dokumentasi kode lengkap fase ini. |

Dokumen dihasilkan dengan `python tool/export_phase_6.py`.
Bagian berikut memuat isi lengkap file aktual saat ekspor.

## `lib/utils/date_helpers.dart`

Pergeseran tanggal kalender lintas bulan/tahun.

````dart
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
````

## `lib/models/daily_habit_summary.dart`

Status hari berhasil untuk aturan streak.

````dart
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
````

## `lib/models/habit_performance.dart`

Hasil performa habit pada periode tujuh hari.

````dart
import 'habit_model.dart';

/// Pencapaian satu habit selama periode tujuh hari yang sedang ditampilkan.
class HabitPerformance {
  const HabitPerformance({
    required this.habit,
    required this.completedDays,
    required this.eligibleDays,
  }) : assert(eligibleDays > 0),
       assert(completedDays >= 0 && completedDays <= eligibleDays);

  final HabitModel habit;
  final int completedDays;
  final int eligibleDays;

  /// Persentase dibulatkan untuk UI; pemeringkatan memakai rasio yang tepat.
  int get percentage => (completedDays / eligibleDays * 100).round();
}
````

## `lib/utils/habit_statistics.dart`

Rumus harian, grafik mingguan, streak, dan best habit.

````dart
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
````

## `lib/data/dummy_habits.dart`

Dummy data beserta tujuh hari riwayat relatif.

````dart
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
````

## `lib/widgets/statistic_card.dart`

Kartu jumlah dan persentase responsif.

````dart
import 'package:flutter/material.dart';

/// Kartu angka ringkas dengan tinggi mengikuti panjang label dan ukuran teks.
class StatisticCard extends StatelessWidget {
  const StatisticCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  /// Memakai Expanded agar label membungkus pada layar sempit.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.scaffoldBackgroundColor,
              child: Icon(icon, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
````

## `lib/widgets/streak_card.dart`

Current streak dan penjelasan status hari ini.

````dart
import 'package:flutter/material.dart';

/// Menampilkan current streak yang dihitung dari seluruh riwayat lokal.
class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.streak,
    required this.todayComplete,
  });

  final int streak;
  final bool todayComplete;

  /// Membedakan streak yang sudah termasuk hari ini dan yang sampai kemarin.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = streak == 0
        ? 'Selesaikan seluruh target hari ini untuk memulai streak.'
        : todayComplete
        ? 'Seluruh target hari ini tercapai. Pertahankan besok!'
        : 'Streak sampai kemarin. Selesaikan seluruh target hari ini untuk menambahnya.';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                Icons.local_fire_department_rounded,
                size: 32,
                color: Color(0xFFB45309),
              ),
            ),
            const SizedBox(height: 12),
            Text('Current streak', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '$streak hari',
              key: const ValueKey('current-streak-value'),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(message),
          ],
        ),
      ),
    );
  }
}
````

## `lib/widgets/best_habit_card.dart`

Habit terbaik atau tampilan tanpa pencapaian.

````dart
import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_performance.dart';
import 'category_chip.dart';
import 'empty_state.dart';

/// Menampilkan pemenang periode tujuh hari atau keadaan tanpa penyelesaian.
class BestHabitCard extends StatelessWidget {
  const BestHabitCard({super.key, required this.performance});

  final HabitPerformance? performance;

  /// Angka keberhasilan berasal dari hari selesai dibagi hari habit berlaku.
  @override
  Widget build(BuildContext context) {
    final result = performance;
    if (result == null) {
      return const EmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'Belum ada kebiasaan terbaik',
        message: 'Selesaikan satu kebiasaan untuk mulai melihat performamu.',
      );
    }
    final theme = Theme.of(context);
    final habit = result.habit;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Kebiasaan terbaik', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  iconForHabit(habit.iconKey),
                  color: colorForCategory(habit.category),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    key: const ValueKey('best-habit-name'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: CategoryChip(category: habit.category),
            ),
            const SizedBox(height: 16),
            Text(
              '${result.percentage}% keberhasilan',
              key: const ValueKey('best-habit-percentage'),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${result.completedDays} dari ${result.eligibleDays} hari tercapai '
              'dalam periode 7 hari terakhir.',
            ),
          ],
        ),
      ),
    );
  }
}
````

## `lib/widgets/weekly_chart.dart`

Grafik interaktif tujuh tanggal tanpa package chart.

````dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/daily_habit_summary.dart';
import '../utils/date_helpers.dart';

/// Grafik tujuh tanggal dengan pilihan batang, keyboard, dan detail harian.
class WeeklyChart extends StatefulWidget {
  const WeeklyChart({super.key, required this.days}) : assert(days.length == 7);

  final List<DailyHabitSummary> days;

  /// Pilihan tanggal adalah state UI lokal, bukan salinan data statistik.
  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  final _scrollController = ScrollController();
  DateTime? _selectedDate;

  /// Membuka grafik pada ujung terbaru ketika layar perlu gulir horizontal.
  @override
  void initState() {
    super.initState();
    _revealToday();
  }

  /// Mengikuti hari baru jika memilih hari ini atau tanggal lama keluar periode.
  @override
  void didUpdateWidget(covariant WeeklyChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.days.last.date == widget.days.last.date) return;
    final selectionExists = widget.days.any((day) => day.date == _selectedDate);
    if (_selectedDate == null ||
        _selectedDate == oldWidget.days.last.date ||
        !selectionExists) {
      _selectedDate = null;
      _revealToday();
    }
  }

  /// Melepaskan controller ketika grafik tidak digunakan.
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Menunggu layout agar posisi scroll maksimum sudah tersedia.
  void _revealToday() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  /// Memilih tanggal; detail selalu dibaca dari data terbaru milik widget.
  void _selectDate(DateTime date) {
    setState(() => _selectedDate = date);
  }

  /// Menyusun grafik tanpa package eksternal, dengan target sentuh minimal 56.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = widget.days.firstWhere(
      (day) => day.date == _selectedDate,
      orElse: () => widget.days.last,
    );
    final completed = widget.days.fold(
      0,
      (sum, day) => sum + day.completedCount,
    );
    final total = widget.days.fold(0, (sum, day) => sum + day.totalCount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Progres 7 hari', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '${formatIndonesianDate(widget.days.first.date)} — '
              '${formatIndonesianDate(widget.days.last.date)}',
            ),
            const SizedBox(height: 8),
            Text('$completed penyelesaian dari $total target harian.'),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                // Teks besar memperlebar batang, bukan diperkecil atau dipotong.
                final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
                final barWidth = math.max(
                  56.0 * math.max(1.0, scale),
                  (constraints.maxWidth - 48) / 7,
                );
                final chartWidth = barWidth * 7 + 48;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SizedBox(
                          width: chartWidth,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final day in widget.days)
                                SizedBox(
                                  width: barWidth,
                                  child: _buildBar(
                                    day,
                                    selected.date == day.date,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (chartWidth > constraints.maxWidth + 1) ...[
                      const SizedBox(height: 8),
                      const Text('Geser grafik untuk melihat semua tanggal.'),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            const Text('Pilih batang untuk melihat detail harian.'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatIndonesianDate(selected.date),
                    key: const ValueKey('weekly-selected-date'),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selected.totalCount == 0
                        ? 'Belum ada kebiasaan pada tanggal ini.'
                        : '${selected.completedCount} dari ${selected.totalCount} '
                              'kebiasaan selesai · ${selected.percentage}%',
                    key: const ValueKey('weekly-selected-summary'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Setiap batang dapat diketuk atau diaktifkan dengan keyboard melalui InkWell.
  Widget _buildBar(DailyHabitSummary day, bool selected) {
    final theme = Theme.of(context);
    const weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final description = day.totalCount == 0
        ? 'Belum ada kebiasaan'
        : '${day.completedCount} dari ${day.totalCount} selesai, ${day.percentage}%';
    return Semantics(
      button: true,
      selected: selected,
      label: '${formatIndonesianDate(day.date)}. $description',
      onTap: () => _selectDate(day.date),
      excludeSemantics: true,
      child: Material(
        color: selected ? theme.scaffoldBackgroundColor : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: ValueKey('weekly-${dateKey(day.date)}'),
          onTap: () => _selectDate(day.date),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Column(
              children: [
                Text(
                  day.totalCount == 0 ? '—' : '${day.percentage}%',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 148,
                  width: 32,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 250),
                        height: 148 * day.fraction,
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.secondary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  weekdays[day.date.weekday - 1],
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${day.date.day}/${day.date.month}',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
````

## `lib/screens/statistics_screen.dart`

Halaman Statistik dengan penjelasan rumus.

````dart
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
````

## `lib/screens/app_shell.dart`

Mengirim sumber habit dan tanggal aktif ke Statistik.

````dart
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/dummy_habits.dart';
import '../data/dummy_profile.dart';
import '../models/habit_model.dart';
import '../models/habit_form_data.dart';
import '../models/habit_tracking_action.dart';
import '../models/user_profile_model.dart';
import '../utils/date_helpers.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/profile_editor_dialog.dart';
import 'add_habit_screen.dart';
import 'habits_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'statistics_screen.dart';

/// Pemilik navigasi dan daftar kebiasaan bersama selama aplikasi berjalan.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.clock = DateTime.now});

  // Clock dapat disuntikkan saat pengujian tanpa mengubah jam perangkat.
  final DateTime Function() clock;

  /// Membuat state agar perpindahan tab dapat menggunakan setState.
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  late final List<HabitModel> _habits;
  UserProfileModel _profile = dummyProfile;
  bool _showCompletedHabits = true;
  int _nextHabitId = 1;
  late DateTime _today;
  Timer? _dayTimer;

  static const _titles = ['Beranda', 'Kebiasaan', 'Statistik', 'Profil'];

  /// Membuat dummy data sekali, sehingga perpindahan tab tidak mereset data.
  @override
  void initState() {
    super.initState();
    _today = normalizeDate(widget.clock());
    _habits = createDummyHabits(_today);
    WidgetsBinding.instance.addObserver(this);
    _scheduleDayCheck();
  }

  /// Menghentikan timer dan observer agar tidak bekerja setelah widget dilepas.
  @override
  void dispose() {
    _dayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Aplikasi yang ditinggal melewati tengah malam diperbarui ketika aktif lagi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _handleDayCheck();
    } else {
      _dayTimer?.cancel();
    }
  }

  /// Memeriksa tanggal tanpa menghapus atau membuat ulang riwayat habit.
  void _refreshDate() {
    final today = normalizeDate(widget.clock());
    if (today == _today) return;
    setState(() => _today = today);
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
  }

  /// Menjadwalkan satu pemeriksaan pada tengah malam kalender lokal berikutnya.
  void _scheduleDayCheck() {
    _dayTimer?.cancel();
    _dayTimer = Timer(timeUntilNextLocalDay(widget.clock()), _handleDayCheck);
  }

  /// Memperbarui tampilan dan menjadwalkan ulang pemeriksaan hari berikutnya.
  void _handleDayCheck() {
    if (!mounted) return;
    _refreshDate();
    _scheduleDayCheck();
  }

  /// Mengubah tab tanpa membuang halaman lain dari IndexedStack.
  void _selectTab(int index) {
    _refreshDate();
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  /// Membuka satu form tambah/edit dan menerapkan hasilnya ke sumber bersama.
  Future<bool> _openHabitEditor([HabitModel? original]) async {
    _refreshDate();
    // Pesan dari aksi sebelumnya tidak boleh menutupi tombol pada form baru.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final result = await Navigator.of(context).push<HabitFormData>(
      MaterialPageRoute<HabitFormData>(
        builder: (context) => AddHabitScreen(initialHabit: original),
      ),
    );
    if (!mounted || result == null) return false;

    _refreshDate();
    final today = _today;
    setState(() {
      if (original == null) {
        _habits.add(
          HabitModel(
            id: 'local-${_nextHabitId++}',
            name: result.name,
            category: result.category,
            iconKey: result.iconKey,
            dailyTarget: result.dailyTarget,
            unit: result.unit,
            createdAt: today,
          ),
        );
      } else {
        final index = _habits.indexWhere((habit) => habit.id == original.id);
        if (index >= 0) {
          _habits[index] = _habits[index].updateDetails(
            name: result.name,
            category: result.category,
            iconKey: result.iconKey,
            dailyTarget: result.dailyTarget,
            unit: result.unit,
            date: today,
          );
        }
      }
    });
    _showFeedback(
      original == null
          ? 'Kebiasaan berhasil ditambahkan.'
          : 'Perubahan berhasil disimpan.',
    );
    return true;
  }

  /// Menghapus habit beserta riwayatnya hanya setelah konfirmasi pengguna.
  Future<void> _deleteHabit(HabitModel habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus kebiasaan?'),
        content: Text(
          '“${habit.name}” dan seluruh riwayatnya akan dihapus dari sesi ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _habits.removeWhere((item) => item.id == habit.id));
    _showFeedback('Kebiasaan berhasil dihapus.');
  }

  /// Memperbarui profil sekaligus sapaan Dashboard ketika dialog disimpan.
  Future<void> _editProfile() async {
    final result = await showDialog<UserProfileModel>(
      context: context,
      builder: (context) => ProfileEditorDialog(profile: _profile),
    );
    if (!mounted || result == null) return;
    setState(() => _profile = result);
    _showFeedback('Profil berhasil diperbarui.');
  }

  /// Mengubah visibilitas habit selesai tanpa menyentuh data progres.
  void _setShowCompleted(bool value) {
    setState(() => _showCompletedHabits = value);
  }

  /// Memproses aksi terhadap data terbaru, sehingga klik cepat tidak kehilangan progres.
  void _trackHabit(
    String habitId,
    DateTime displayedDate,
    HabitTrackingAction action,
  ) {
    _refreshDate();
    if (normalizeDate(displayedDate) != _today) {
      _showFeedback('Hari telah berganti. Catat progres untuk hari ini.');
      return;
    }
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index < 0) return;
    final habit = _habits[index];
    if (!habit.isActiveOn(_today)) return;
    final current = habit.progressOn(_today);
    final target = habit.targetOn(_today);
    final next = switch (action) {
      HabitTrackingAction.increment => current + 1,
      HabitTrackingAction.decrement => current - 1,
      HabitTrackingAction.complete => target,
      HabitTrackingAction.reset => 0,
    };
    final bounded = next.clamp(0, target);
    if (current == bounded) return;
    final wasCompleted = habit.isCompletedOn(_today);
    final updated = habit.withProgress(_today, bounded);
    setState(() => _habits[index] = updated);

    if (!wasCompleted && updated.isCompletedOn(_today)) {
      // Simpan tanggal aksi agar snackbar lama tidak mereset hari yang berbeda.
      final completedDate = _today;
      _showFeedback(
        '${habit.name} selesai hari ini!',
        action: SnackBarAction(
          label: 'Batalkan',
          onPressed: () =>
              _trackHabit(habitId, completedDate, HabitTrackingAction.reset),
        ),
      );
    } else if (wasCompleted) {
      _showFeedback('Status selesai ${habit.name} dibatalkan.');
    }
  }

  /// Menampilkan satu pesan terbaru agar snackbar tidak menumpuk.
  void _showFeedback(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  /// Menyusun empat halaman dengan satu bottom navigation bersama.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            HomeScreen(
              profile: _profile,
              habits: _habits,
              date: _today,
              onAddHabit: () => _openHabitEditor(),
              onViewHabits: () => _selectTab(1),
              showCompletedHabits: _showCompletedHabits,
              onTrackHabit: _trackHabit,
            ),
            HabitsScreen(
              habits: _habits,
              date: _today,
              onAddHabit: () => _openHabitEditor(),
              onEditHabit: _openHabitEditor,
              onDeleteHabit: _deleteHabit,
              onTrackHabit: _trackHabit,
            ),
            StatisticsScreen(habits: _habits, date: _today),
            ProfileScreen(
              profile: _profile,
              onEditProfile: _editProfile,
              showCompletedHabits: _showCompletedHabits,
              onShowCompletedChanged: _setShowCompleted,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
      ),
    );
  }
}
````

## `test/habit_tracking_test.dart`

Menyesuaikan fixture tanggal dengan riwayat dummy baru.

````dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/data/dummy_habits.dart';
import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/screens/app_shell.dart';
import 'package:habit_tracker/screens/home_screen.dart';
import 'package:habit_tracker/theme/app_theme.dart';
import 'package:habit_tracker/utils/date_helpers.dart';
import 'package:habit_tracker/utils/habit_statistics.dart';

/// Membuka aplikasi dengan jam yang dapat dikendalikan tanpa menunggu waktu nyata.
Future<void> openApp(WidgetTester tester, {DateTime Function()? clock}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: AppShell(clock: clock ?? () => DateTime(2026, 12, 8, 10)),
    ),
  );
  await tester.pumpAndSettle();
}

/// Menggulir kontrol ke layar sebelum mengetuk dan menunggu animasi pendek selesai.
Future<void> tapControl(WidgetTester tester, Finder control) async {
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pumpAndSettle();
}

/// Mengambil data yang benar-benar diberikan AppShell kepada Dashboard.
HabitModel readHabit(WidgetTester tester, String id) {
  final home = tester.widget<HomeScreen>(find.byType(HomeScreen));
  return home.habits.firstWhere((habit) => habit.id == id);
}

/// Memeriksa tracking lintas halaman, batas target, dan pergantian tanggal.
void main() {
  testWidgets('Progres parsial, selesai, dan pembatalan sinkron antarhalaman', (
    tester,
  ) async {
    await openApp(tester);
    expect(find.text('60%'), findsOneWidget);
    for (var index = 0; index < 3; index++) {
      await tapControl(tester, find.byKey(const ValueKey('increment-water')));
      expect(find.text('60%'), findsOneWidget);
    }
    expect(find.text('7 / 8 gelas'), findsOneWidget);
    await tapControl(tester, find.byKey(const ValueKey('increment-water')));
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('4 dari 5 kebiasaan selesai'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('increment-water')))
          .onPressed,
      isNull,
    );

    await tapControl(tester, find.byTooltip('Buka Kebiasaan'));
    expect(find.text('8 / 8 gelas'), findsOneWidget);
    await tapControl(tester, find.byKey(const ValueKey('decrement-water')));
    expect(find.text('7 / 8 gelas'), findsOneWidget);
    await tapControl(tester, find.byTooltip('Buka Beranda'));
    expect(find.text('60%'), findsOneWidget);
    await tapControl(tester, find.byKey(const ValueKey('complete-water')));
    expect(find.text('80%'), findsOneWidget);
    await tapControl(tester, find.byKey(const ValueKey('complete-water')));
    expect(find.text('0 / 8 gelas'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('decrement-water')))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Klik cepat membaca progres terbaru dan selesai tidak terhitung ganda',
    (tester) async {
      await openApp(tester);
      final increment = find.byKey(const ValueKey('increment-water'));
      await tester.ensureVisible(increment);
      await tester.pumpAndSettle();
      // Belum ada rebuild di antara dua klik; state sumber harus tetap mutakhir.
      await tester.tap(increment);
      await tester.tap(increment);
      await tester.pumpAndSettle();
      expect(find.text('6 / 8 gelas'), findsOneWidget);
      final complete = find.byKey(const ValueKey('complete-water'));
      await tester.tap(complete);
      await tester.tap(complete);
      await tester.pumpAndSettle();
      expect(find.text('8 / 8 gelas'), findsOneWidget);
      expect(find.text('4 dari 5 kebiasaan selesai'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Habit selesai yang disembunyikan dapat dibatalkan lewat feedback',
    (tester) async {
      await openApp(tester);
      await tapControl(tester, find.byTooltip('Buka Profil'));
      await tapControl(tester, find.byKey(const ValueKey('show-completed')));
      await tapControl(tester, find.byTooltip('Buka Beranda'));
      await tapControl(tester, find.byKey(const ValueKey('complete-water')));
      expect(find.text('Drink Water'), findsNothing);
      expect(find.text('80%'), findsOneWidget);
      await tapControl(tester, find.byType(SnackBarAction));
      expect(find.text('Drink Water'), findsOneWidget);
      expect(find.text('0 / 8 gelas'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Tengah malam mengganti tanggal dan mempertahankan riwayat', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 8, 23, 59, 59);
    await openApp(tester, clock: () => now);
    expect(find.text('60%'), findsOneWidget);
    now = DateTime(2026, 12, 9, 0, 0, 1);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 9 Desember 2026'), findsOneWidget);
    expect(find.text('0 dari 5 kebiasaan selesai'), findsOneWidget);
    expect(readHabit(tester, 'water').progressOn(DateTime(2026, 12, 8)), 4);
    await tapControl(tester, find.byKey(const ValueKey('complete-water')));
    expect(find.text('20%'), findsOneWidget);
    final habit = readHabit(tester, 'water');
    expect(habit.progressOn(DateTime(2026, 12, 8)), 4);
    expect(habit.progressOn(DateTime(2026, 12, 9)), 8);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resume setelah beberapa hari memperbarui tanggal tanpa reseed', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 8, 10);
    await openApp(tester, clock: () => now);
    // Ikuti urutan lifecycle platform agar listener Flutter menerima transisinya.
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    now = DateTime(2026, 12, 11, 9);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Jumat, 11 Desember 2026'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(readHabit(tester, 'book').progressOn(DateTime(2026, 12, 8)), 10);
    expect(readHabit(tester, 'book').progressOn(now), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Klik dari tampilan hari lama tidak mengisi progres hari baru', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 8, 10);
    await openApp(tester, clock: () => now);
    final complete = find.byKey(const ValueKey('complete-water'));
    await tester.ensureVisible(complete);
    await tester.pumpAndSettle();
    // Jam berubah sebelum timer/resume memperbarui kartu yang sedang terlihat.
    now = DateTime(2026, 12, 9, 10);
    await tester.tap(complete);
    await tester.pumpAndSettle();
    expect(find.text('0%'), findsOneWidget);
    expect(readHabit(tester, 'water').progressOn(now), 0);
    expect(readHabit(tester, 'water').progressOn(DateTime(2026, 12, 8)), 4);
    expect(
      find.text('Hari telah berganti. Catat progres untuk hari ini.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test(
    'Ringkasan kosong, parsial, penuh, dan tanggal mulai menggunakan rumus sama',
    () {
      final today = DateTime(2026, 12, 8);
      final tomorrow = DateTime(2026, 12, 9);
      final habits = createDummyHabits(today);
      expect(calculateDailySummary([], today).percentage, 0);
      expect(calculateDailySummary(habits, today).percentage, 60);
      final allDone = habits.map(
        (habit) => habit.withProgress(today, habit.dailyTarget),
      );
      expect(calculateDailySummary(allDone, today).percentage, 100);
      expect(calculateDailySummary(habits, tomorrow).percentage, 0);
      expect(
        calculateDailySummary(habits, DateTime(2026, 12, 1)).totalCount,
        0,
      );
      // Data awal kini memuat riwayat; habit masa depan dibuat secara eksplisit.
      final future = HabitModel(
        id: 'future',
        name: 'Habit besok',
        category: 'Health',
        iconKey: 'exercise',
        dailyTarget: 1,
        unit: 'kali',
        createdAt: tomorrow,
      );
      final mixed = calculateDailySummary([...habits, future], today);
      expect(mixed.totalCount, 5);
      expect(mixed.completedCount, 3);
    },
  );

  test(
    'Penulisan progres dibatasi target dan tidak mengubah snapshot lama',
    () {
      final today = DateTime(2026, 12, 8);
      final tomorrow = DateTime(2026, 12, 9);
      final original = createDummyHabits(
        today,
      ).firstWhere((habit) => habit.id == 'water');
      final full = original.withProgress(today, 999);
      final reset = full.withProgress(today, -2);
      final nextDay = full.withProgress(tomorrow, 1);
      expect(full.progressOn(today), 8);
      expect(reset.progressOn(today), 0);
      expect(original.progressOn(today), 4);
      expect(nextDay.progressOn(today), 8);
      expect(nextDay.progressOn(tomorrow), 1);
      expect(
        () => original.withProgress(DateTime(2026, 12, 1), 1),
        throwsArgumentError,
      );
      final edited = full
          .updateDetails(
            name: full.name,
            category: full.category,
            iconKey: full.iconKey,
            dailyTarget: 10,
            unit: full.unit,
            date: tomorrow,
          )
          .withProgress(tomorrow, 10);
      expect(edited.targetOn(today), 8);
      expect(edited.targetOn(tomorrow), 10);
      expect(edited.progressOn(today), 8);
      expect(edited.progressOn(tomorrow), 10);
    },
  );

  test('Penjadwalan tengah malam mengikuti batas bulan dan tahun kalender', () {
    expect(
      timeUntilNextLocalDay(DateTime(2026, 12, 31, 23, 59, 59)),
      const Duration(seconds: 1),
    );
    expect(
      timeUntilNextLocalDay(DateTime(2026, 2, 28, 23, 59)),
      const Duration(minutes: 1),
    );
    expect(dateKey(DateTime(2027, 1, 1, 12)), '2027-01-01');
  });
}
````

## `test/habit_statistics_test.dart`

Pengujian rumus, streak, riwayat, dan pemeringkatan.

````dart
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
````

## `test/statistics_screen_test.dart`

Pengujian sinkronisasi, grafik, dan responsivitas.

````dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/data/dummy_habits.dart';
import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/screens/app_shell.dart';
import 'package:habit_tracker/screens/statistics_screen.dart';
import 'package:habit_tracker/theme/app_theme.dart';
import 'package:habit_tracker/utils/date_helpers.dart';
import 'package:habit_tracker/widgets/weekly_chart.dart';

/// Mengetuk kontrol melalui viewport, termasuk gulir horizontal pada grafik.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Membuka aplikasi dengan tanggal stabil untuk hasil riwayat yang deterministik.
Future<void> openStatisticsApp(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: AppShell(clock: () => DateTime(2026, 12, 8, 10)),
    ),
  );
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byTooltip('Buka Statistik'));
}

/// Memeriksa angka pada kartu tertentu agar tidak tertukar dengan label grafik.
void expectMetric(String key, String value) {
  expect(
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(value)),
    findsOneWidget,
  );
}

/// Memeriksa sinkronisasi statistik, interaksi grafik, dan kondisi responsif.
void main() {
  testWidgets(
    'Tracking mengubah angka, grafik, dan streak tanpa kehilangan pilihan tanggal',
    (tester) async {
      await openStatisticsApp(tester);
      expectMetric('stats-total', '5');
      expectMetric('stats-completed', '3');
      expectMetric('stats-percentage', '60%');
      expect(find.text('4 hari'), findsOneWidget);
      expect(find.text('Read Books'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('weekly-2026-12-02')));
      expect(find.text('2 dari 5 kebiasaan selesai · 40%'), findsOneWidget);

      await tapVisible(tester, find.byTooltip('Buka Beranda'));
      await tapVisible(tester, find.byKey(const ValueKey('complete-water')));
      await tapVisible(tester, find.byTooltip('Buka Statistik'));
      expectMetric('stats-completed', '4');
      expectMetric('stats-percentage', '80%');
      // Detail pilihan lama tetap ada, sedangkan batang hari ini ikut berubah.
      expect(find.text('2 dari 5 kebiasaan selesai · 40%'), findsOneWidget);
      expect(
        tester
            .widget<WeeklyChart>(find.byType(WeeklyChart))
            .days
            .last
            .percentage,
        80,
      );
      await tapVisible(tester, find.byKey(const ValueKey('weekly-2026-12-08')));
      expect(find.text('4 dari 5 kebiasaan selesai · 80%'), findsOneWidget);

      await tapVisible(tester, find.byTooltip('Buka Beranda'));
      await tapVisible(tester, find.byKey(const ValueKey('complete-prayer')));
      await tapVisible(tester, find.byTooltip('Buka Statistik'));
      expectMetric('stats-percentage', '100%');
      expect(find.text('5 hari'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Buka Kebiasaan'));
      await tapVisible(tester, find.byKey(const ValueKey('decrement-water')));
      await tapVisible(tester, find.byTooltip('Buka Statistik'));
      expectMetric('stats-percentage', '80%');
      expect(find.text('4 hari'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Tambah dan hapus memperbarui statistik serta penyebut historis',
    (tester) async {
      await openStatisticsApp(tester);
      await tapVisible(tester, find.byTooltip('Buka Beranda'));
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Tambah kebiasaan'),
      );
      await tester.enterText(
        find.byKey(const ValueKey('habit-name')),
        'Kebiasaan baru',
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
      await tapVisible(tester, find.byTooltip('Buka Statistik'));
      expectMetric('stats-total', '6');
      expectMetric('stats-percentage', '50%');
      final weekAfterAdd = tester
          .widget<WeeklyChart>(find.byType(WeeklyChart))
          .days;
      expect(weekAfterAdd[5].totalCount, 5);
      expect(weekAfterAdd[5].percentage, 100);
      expect(weekAfterAdd.last.totalCount, 6);

      await tapVisible(tester, find.byTooltip('Buka Kebiasaan'));
      await tapVisible(tester, find.byKey(const ValueKey('delete-book')));
      await tapVisible(tester, find.byKey(const ValueKey('confirm-delete')));
      await tapVisible(tester, find.byTooltip('Buka Statistik'));
      expectMetric('stats-total', '5');
      expectMetric('stats-completed', '2');
      expectMetric('stats-percentage', '40%');
      expect(find.text('Drink Water'), findsOneWidget);
      final weekAfterDelete = tester
          .widget<WeeklyChart>(find.byType(WeeklyChart))
          .days;
      expect(weekAfterDelete[5].totalCount, 4);
      expect(weekAfterDelete[5].percentage, 100);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Edit target dan pengaturan profil tetap konsisten dengan statistik',
    (tester) async {
      await openStatisticsApp(tester);
      await tapVisible(tester, find.byTooltip('Buka Kebiasaan'));
      await tapVisible(tester, find.byKey(const ValueKey('edit-book')));
      await tester.ensureVisible(find.byKey(const ValueKey('habit-target')));
      await tester.enterText(find.byKey(const ValueKey('habit-target')), '15');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
      await tapVisible(tester, find.byTooltip('Buka Statistik'));
      expectMetric('stats-percentage', '40%');
      expect(find.text('Drink Water'), findsOneWidget);
      expect(
        tester.widget<WeeklyChart>(find.byType(WeeklyChart)).days[5].percentage,
        100,
      );
      await tapVisible(tester, find.byTooltip('Buka Profil'));
      await tapVisible(tester, find.byKey(const ValueKey('show-completed')));
      await tapVisible(tester, find.byTooltip('Buka Statistik'));
      expectMetric('stats-total', '5');
      expectMetric('stats-percentage', '40%');
      expect(find.text('4 hari'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Grafik responsif, pilihan tanggal, penjelasan, dan kondisi kosong',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final today = DateTime(2026, 12, 8);
      final habits = createDummyHabits(today);

      /// Memperbarui props tanpa membuang state pilihan grafik.
      Future<void> showStatistics(
        DateTime date,
        List<HabitModel> source,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: StatisticsScreen(habits: source, date: date),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await showStatistics(today, habits);
      expect(
        tester.widget<WeeklyChart>(find.byType(WeeklyChart)).days.length,
        7,
      );
      await tapVisible(tester, find.byKey(const ValueKey('weekly-2026-12-02')));
      expect(find.text('2 dari 5 kebiasaan selesai · 40%'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('weekly-selected-summary')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Tanggal yang keluar periode diganti dengan hari terbaru.
      await showStatistics(DateTime(2026, 12, 9), habits);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('weekly-selected-date')))
            .data,
        'Rabu, 9 Desember 2026',
      );
      await tapVisible(tester, find.byKey(const ValueKey('weekly-2026-12-07')));
      await showStatistics(DateTime(2026, 12, 10), habits);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('weekly-selected-date')))
            .data,
        'Senin, 7 Desember 2026',
      );
      await tapVisible(
        tester,
        find.widgetWithText(TextButton, 'Cara perhitungan'),
      );
      expect(find.byType(AlertDialog), findsOneWidget);
      await tapVisible(tester, find.widgetWithText(TextButton, 'Tutup'));

      await showStatistics(shiftCalendarDate(today, 10), []);
      expectMetric('stats-total', '0');
      expectMetric('stats-completed', '0');
      expectMetric('stats-percentage', '0%');
      expect(find.text('0 hari'), findsOneWidget);
      expect(find.text('Belum ada kebiasaan terbaik'), findsOneWidget);
      expect(
        find.text('Belum ada kebiasaan pada tanggal ini.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
````

## `tool/export_phase_6.py`

Generator dokumentasi kode lengkap fase ini.

````python
"""Mengekspor dokumentasi dan kode lengkap Fase 6 dari file project aktual."""

from pathlib import Path


SOURCES = [
    ("lib/utils/date_helpers.dart", "Pergeseran tanggal kalender lintas bulan/tahun."),
    ("lib/models/daily_habit_summary.dart", "Status hari berhasil untuk aturan streak."),
    ("lib/models/habit_performance.dart", "Hasil performa habit pada periode tujuh hari."),
    ("lib/utils/habit_statistics.dart", "Rumus harian, grafik mingguan, streak, dan best habit."),
    ("lib/data/dummy_habits.dart", "Dummy data beserta tujuh hari riwayat relatif."),
    ("lib/widgets/statistic_card.dart", "Kartu jumlah dan persentase responsif."),
    ("lib/widgets/streak_card.dart", "Current streak dan penjelasan status hari ini."),
    ("lib/widgets/best_habit_card.dart", "Habit terbaik atau tampilan tanpa pencapaian."),
    ("lib/widgets/weekly_chart.dart", "Grafik interaktif tujuh tanggal tanpa package chart."),
    ("lib/screens/statistics_screen.dart", "Halaman Statistik dengan penjelasan rumus."),
    ("lib/screens/app_shell.dart", "Mengirim sumber habit dan tanggal aktif ke Statistik."),
    ("test/habit_tracking_test.dart", "Menyesuaikan fixture tanggal dengan riwayat dummy baru."),
    ("test/habit_statistics_test.dart", "Pengujian rumus, streak, riwayat, dan pemeringkatan."),
    ("test/statistics_screen_test.dart", "Pengujian sinkronisasi, grafik, dan responsivitas."),
    ("tool/export_phase_6.py", "Generator dokumentasi kode lengkap fase ini."),
]

GUIDE = """# Fase 6 — Statistik dan Streak

Implementasi memakai Flutter, Dart, Material 3, data lokal, dan state sederhana.
Grafik dibuat dari widget Flutter tanpa package chart, backend, atau API.

## Fitur selesai

- Total kebiasaan yang berlaku hari ini.
- Jumlah kebiasaan selesai hari ini.
- Persentase keberhasilan harian.
- Grafik tujuh hari terakhir, termasuk hari ini.
- Detail tanggal, jumlah selesai, dan persentase saat batang dipilih.
- Current streak dari seluruh riwayat yang tersedia.
- Habit dengan performa terbaik selama tujuh hari terakhir.
- Dialog penjelasan rumus melalui tombol Cara perhitungan.
- Perubahan statistik langsung mengikuti tracking, tambah, edit, dan hapus.

## Data demo awal

| Ringkasan | Hasil |
|---|---|
| Total kebiasaan | 5 |
| Selesai hari ini | 3 |
| Keberhasilan hari ini | 60% |
| Current streak | 4 hari |
| Habit terbaik | Read Books |
| Performa Read Books | 7 dari 7 hari, yaitu 100% |

Grafik dari tanggal terlama ke terbaru: **40%, 60%, 100%, 100%, 100%, 100%, 60%**.
Terdapat 28 penyelesaian dari 35 target harian.
Semua angka dihitung dari catatan habit, bukan konstanta di widget statistik.

Tanggal dibuat relatif terhadap tanggal aplikasi dijalankan. Fase ini memperluas
dummy data dari catatan hari ini menjadi tujuh hari. Tanggal mulai lima habit
demo disesuaikan ke enam hari lalu agar riwayatnya berlaku secara konsisten.
Habit yang ditambahkan pengguna tetap mulai pada hari pembuatannya.

## Rumus perhitungan

### Progres harian

```text
Selesai = progres tanggal tersebut >= target tanggal tersebut
Jumlah habit = habit dengan tanggal mulai <= tanggal yang dihitung
Progres = jumlah habit selesai / jumlah habit yang berlaku × 100%
```

Contoh 3/5 = 60%. Daftar kosong menghasilkan 0%.
Progres parsial belum dihitung sebagai penyelesaian habit.
Persentase dibulatkan hanya ketika ditampilkan.

### Grafik tujuh hari

Periode selalu enam hari sebelum tanggal aktif sampai tanggal aktif.
Setiap batang memakai rumus harian yang sama dengan Dashboard.
Hari sebelum ada habit ditampilkan dengan tanda — dan detail
“Belum ada kebiasaan pada tanggal ini.”
Hari dengan habit tetapi tanpa penyelesaian memiliki nilai 0%.

### Current streak

Satu hari berhasil jika ada minimal satu habit yang berlaku dan seluruhnya selesai.

1. Jika hari ini berhasil, mulai menghitung dari hari ini.
2. Jika hari ini belum berhasil, mulai menghitung dari kemarin.
3. Mundur satu tanggal kalender selama setiap hari berhasil.
4. Berhenti pada hari gagal atau hari tanpa habit.

Hitungan tidak dibatasi tujuh hari. Empat hari terakhir penuh dan hari ini belum
selesai menghasilkan streak 4 hari. Jika seluruh target hari ini diselesaikan,
streak menjadi 5 hari. Membatalkan satu target hari ini mengembalikannya ke 4.

### Habit terbaik

```text
Keberhasilan habit =
hari selesai / hari habit berlaku dalam periode tujuh hari × 100%
```

Tanggal sebelum habit dibuat tidak masuk penyebut.
Urutan pemilihan: rasio terbesar, jumlah hari selesai terbanyak, nama berdasarkan
abjad, lalu ID sebagai pembanding stabil jika namanya identik.
Perbandingan rasio menggunakan perkalian silang agar pembulatan tampilan tidak
mengubah peringkat. Habit tanpa penyelesaian belum menjadi kandidat.

## Sinkronisasi dan alasan perubahan

- AppShell tetap menjadi pemilik data. StatisticsScreen menerima daftar dan
  tanggal yang sama dengan Dashboard dan My Habits.
- Fungsi statistik berada di habit_statistics.dart agar satu rumus digunakan
  oleh semua halaman.
- StatisticsScreen menghitung ulang saat induk memanggil setState.
- WeeklyChart menyimpan pilihan tanggal saja, bukan salinan angka statistik.
- Hari yang dipilih tetap dipertahankan selama berada dalam periode.
  Pilihan hari ini mengikuti pergantian hari; tanggal yang keluar periode
  diganti dengan tanggal terbaru.
- Mengedit target mempertahankan target pada riwayat sebelumnya.
- Menghapus habit menghapus kontribusi seluruh riwayat habit tersebut.
- Pengaturan menyembunyikan habit selesai hanya memengaruhi daftar Dashboard.
  Statistik tetap menghitung semua habit.

## Desain dan aksesibilitas

- Kartu ringkasan menyesuaikan jumlah kolom terhadap lebar layar.
- Grafik menggunakan InkWell untuk klik dan keyboard, serta Semantics untuk
  pembaca layar.
- Pada layar sempit atau teks besar, grafik dapat digulir horizontal.
  Ketujuh tanggal tetap tersedia dengan ukuran target sentuh yang memadai.
- Nilai nol memiliki tinggi batang nol.
- Warna, label persentase, dan panel detail menjelaskan nilai setiap batang.
- Animasi menghormati pengaturan pengurangan gerak perangkat.
- Halaman tetap bisa digulir secara vertikal.

## Menjalankan aplikasi

```powershell
flutter pub get
flutter run -d chrome
```

Gunakan hot restart jika masih menjalankan data demo fase sebelumnya.
Untuk build web:

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 5081 --bind 127.0.0.1 --directory build/web
```

Buka http://127.0.0.1:5081/ setelah server berjalan, lalu pilih tab Statistik.

## Pengujian manual

1. Buka Statistik dan periksa nilai awal 5 habit, 3 selesai, 60%, serta streak 4.
2. Pilih batang tertua: detail menunjukkan 2/5 selesai atau 40%.
3. Pada Beranda, selesaikan Drink Water. Statistik menjadi 4/5 atau 80%.
4. Selesaikan Pray on Time. Statistik menjadi 100% dan streak 5 hari.
5. Batalkan satu penyelesaian. Persentase dan streak langsung diperbarui.
6. Tambahkan habit baru; penyebut hari ini bertambah, hari sebelumnya tetap.
7. Edit target atau hapus habit, lalu periksa grafik dan best habit.
8. Uji Cara perhitungan dan tutup dialognya.
9. Pada layar kecil, geser grafik dan pilih tanggal yang berbeda.

## Pengujian otomatis

```powershell
flutter analyze
flutter test
flutter test test/habit_statistics_test.dart test/statistics_screen_test.dart
```

Pengujian mencakup data kosong, hari gagal, streak melebihi tujuh hari,
pergantian tahun, target historis, habit baru, penghapusan, tie-break best habit,
tracking lintas halaman, perubahan periode grafik, dan teks diperbesar.

## Checklist Fase 6

- [x] Total kebiasaan.
- [x] Jumlah selesai hari ini.
- [x] Persentase keberhasilan.
- [x] Grafik tujuh hari.
- [x] Pemilihan detail tanggal.
- [x] Current streak.
- [x] Best habit.
- [x] Riwayat dummy lokal.
- [x] Sinkronisasi dengan tracking dan manajemen habit.
- [x] Penjelasan rumus, kode lengkap, dan pengujian.

Seluruh fase 1–6 telah diimplementasikan. Data tetap berada di memori selama sesi
dan kembali ke dummy awal ketika aplikasi dimulai ulang.

## File dibuat atau diubah

"""


def main():
    """Menulis panduan dan isi lengkap file sumber fase ini ke docs/fase_6.md."""
    root = Path(__file__).resolve().parents[1]
    fence = "`" * 4
    parts = [GUIDE, "| File | Fungsi |\n|---|---|\n"]
    for name, description in SOURCES:
        parts.append(f"| `{name}` | {description} |\n")
    parts.append(
        "\nDokumen dihasilkan dengan `python tool/export_phase_6.py`.\n"
        "Bagian berikut memuat isi lengkap file aktual saat ekspor.\n"
    )
    for name, description in SOURCES:
        path = root / name
        language = "dart" if path.suffix == ".dart" else "python"
        content = path.read_text(encoding="utf-8").rstrip()
        parts.append(
            f"\n## `{name}`\n\n{description}\n\n"
            f"{fence}{language}\n{content}\n{fence}\n"
        )
    destination = root / "docs/fase_6.md"
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text("".join(parts), encoding="utf-8")
    print(f"{destination}: {len(SOURCES)} file sumber lengkap.")


if __name__ == "__main__":
    main()
````
