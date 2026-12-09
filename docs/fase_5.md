# Fase 5 — Habit Tracking

Menggunakan Flutter, Dart, Material 3, StatefulWidget, setState,
dan data lokal dalam memori.

## Fitur selesai

- Tambah/kurangi progres satu unit dari Dashboard maupun My Habits.
- Tandai selesai untuk mengisi progres hingga target.
- Batalkan selesai untuk mengembalikan progres hari ini ke nol.
- Tombol minus nonaktif pada nol; plus nonaktif ketika target tercapai.
- Ringkasan dan persentase berubah otomatis dari data yang sama.
- Kartu selesai berubah hijau, disertai ikon cek, status, dan animasi progres.
- Pesan penyelesaian menyediakan aksi Batalkan, termasuk saat kartu selesai
  disembunyikan oleh pengaturan profil.
- Animasi menghormati pengaturan pengurangan animasi perangkat.
- Pergantian tanggal otomatis saat tengah malam dan saat aplikasi aktif kembali.
- Riwayat per tanggal tetap tersimpan sepanjang sesi aplikasi.

## Alur state

1. HabitCard mengirim ID, tanggal yang ditampilkan, dan jenis aksi ke AppShell.
2. AppShell memeriksa tanggal lokal terbaru dan mencari habit berdasarkan ID.
3. Progres dihitung dari objek paling baru, sehingga klik cepat tidak menimpa
   hasil klik sebelumnya.
4. HabitModel.withProgress membuat salinan catatan pada tanggal tersebut.
   Nilai dibatasi antara nol dan target; tanggal sebelum pembuatan ditolak.
5. AppShell mengganti objek dalam setState; Dashboard dan My Habits diperbarui.
6. Ringkasan dihitung kembali oleh calculateDailySummary dari semua habit
   yang sudah berlaku pada tanggal itu, sebelum filter tampilan diterapkan.

## Rumus

```text
Habit selesai = progres pada tanggal tersebut >= target tanggal tersebut
Jumlah selesai = banyaknya habit yang memenuhi target
Rasio harian = jumlah selesai / jumlah habit yang berlaku
Persentase = rasio harian × 100%
```

Contoh: 3 selesai dari 5 habit = 60%.
Ketika Drink Water mencapai 8/8, jumlah selesai menjadi 4/5 = 80%.
Progres 7/8 belum menambah jumlah habit selesai.
Daftar kosong menghasilkan 0%, tanpa pembagian dengan nol.
Pembulatan persentase hanya dilakukan untuk angka tampilan.

Batalkan selesai dan aksi Batalkan pada snackbar mengembalikan progres ke nol.
Tombol minus hanya mengurangi satu unit; dari 8/8 menjadi 7/8,
status selesai ikut dibatalkan tanpa menghapus tujuh unit yang tersisa.

## Penanganan tanggal

- Kunci catatan menggunakan tanggal lokal `yyyy-MM-dd`.
- AppShell menyimpan satu tanggal aktif untuk seluruh halaman.
- Timer sekali jalan dijadwalkan ke tengah malam kalender berikutnya;
  tidak memakai asumsi bahwa setiap hari selalu persis 24 jam.
- Timer dihentikan saat aplikasi tidak aktif dan ketika widget dilepas.
- Ketika resume, tanggal diperiksa lalu timer dijadwalkan kembali.
- Tanggal juga diperiksa sebelum aksi tracking, perpindahan tab, dan penyimpanan form.
- Klik dari kartu hari lama ditolak setelah tanggal berubah agar tidak menulis
  progres ke hari yang salah.
- Hari tanpa catatan menampilkan nol; dummy data tidak dibuat ulang saat hari berganti.
- Jam dapat disuntikkan pada AppShell untuk pengujian tanpa mengubah jam perangkat.

## Menjalankan

```powershell
flutter run -d chrome
```

Jika aplikasi fase sebelumnya masih berjalan, gunakan hot restart.
Untuk build dan preview web:

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 5081 --bind 127.0.0.1 --directory build/web
```

Buka http://127.0.0.1:5081/ setelah server preview berjalan.

## Pengujian manual

1. Buka Beranda: dummy awal menunjukkan 3/5 selesai, yaitu 60%.
2. Tambah progres Drink Water dari 4/8 ke 7/8: ringkasan tetap 60%.
3. Tambah satu lagi: 8/8, kartu hijau, ringkasan 80%, dan feedback muncul.
4. Buka My Habits: progres Drink Water juga 8/8.
5. Tekan minus: menjadi 7/8 dan ringkasan Dashboard kembali 60%.
6. Tekan Tandai selesai, kemudian Batalkan selesai: progres menjadi 0/8.
7. Matikan tampilan habit selesai di Profil; selesaikan satu habit di Dashboard.
8. Habit tersebut hilang dari daftar; tekan Batalkan pada snackbar agar muncul
   kembali dengan progres nol. Ringkasan tetap menghitung seluruh habit.
9. Lengkapi seluruh habit untuk melihat progres 100%.

Untuk pergantian hari, jalankan pengujian otomatis yang menyimulasikan
tengah malam, resume setelah beberapa hari, dan klik dari tampilan tanggal lama:

```powershell
flutter analyze
flutter test
flutter test test/habit_tracking_test.dart
```

## Alasan perubahan file

Perhitungan dipindahkan ke utilitas bersama agar Dashboard dan statistik pada
fase berikutnya menggunakan rumus yang sama. Model menulis catatan baru melalui
salinan map agar riwayat dan objek sebelumnya tetap utuh. Callback menyertakan
tanggal dan ID agar aman terhadap pergantian hari serta klik cepat.

Fase ini tetap memakai memori lokal. Menutup atau memulai ulang aplikasi
mengembalikan data ke dummy awal. Halaman Statistics dilengkapi pada Fase 6.

## Checklist

- [x] Menandai habit selesai.
- [x] Membatalkan selesai.
- [x] Mengubah progres parsial dengan tombol minus/plus.
- [x] Memperbarui jumlah selesai dan persentase secara otomatis.
- [x] Sinkronisasi Dashboard dan My Habits melalui setState.
- [x] Feedback visual dan aksi pembatalan.
- [x] Catatan terpisah per tanggal lokal.
- [x] Pergantian hari dan resume menjaga riwayat.
- [x] Komentar bahasa Indonesia pada fungsi dan logika penting.

## File dibuat atau diubah

| File | Fungsi |
|---|---|
| `lib/models/habit_tracking_action.dart` | Aksi tracking eksplisit beserta callback bertanggal. |
| `lib/models/daily_habit_summary.dart` | Jumlah, rasio, persentase, dan sisa kebiasaan harian. |
| `lib/models/habit_model.dart` | Penulisan progres satu hari tanpa memutasi riwayat lama. |
| `lib/utils/date_helpers.dart` | Tanggal lokal dan jadwal tengah malam kalender. |
| `lib/utils/habit_statistics.dart` | Sumber perhitungan progres dan jumlah selesai bersama. |
| `lib/widgets/habit_card.dart` | Kontrol tambah, kurangi, selesai, dan batalkan. |
| `lib/widgets/progress_card.dart` | Ringkasan terbaru dengan animasi indikator progres. |
| `lib/screens/home_screen.dart` | Tracking dan ringkasan Dashboard dari data bersama. |
| `lib/screens/habits_screen.dart` | Tracking dari daftar manajemen dengan filter tetap aktif. |
| `lib/screens/app_shell.dart` | Mutasi setState, timer harian, lifecycle, dan feedback. |
| `test/habit_tracking_test.dart` | Pengujian tracking, klik cepat, tanggal, dan riwayat. |
| `tool/export_phase_5.py` | Generator dokumen kode lengkap fase ini. |

Dokumen dibuat dengan `python tool/export_phase_5.py`.
Seluruh isi file berikut disalin dari sumber aktual saat ekspor.

## `lib/models/habit_tracking_action.dart`

Aksi tracking eksplisit beserta callback bertanggal.

````dart
/// Perintah eksplisit membuat klik selesai berulang tetap aman dan idempoten.
enum HabitTrackingAction { increment, decrement, complete, reset }

/// Tanggal tampilan ikut dikirim agar klik lama tidak diterapkan ke hari baru.
typedef HabitTrackingCallback =
    void Function(
      String habitId,
      DateTime displayedDate,
      HabitTrackingAction action,
    );
````

## `lib/models/daily_habit_summary.dart`

Jumlah, rasio, persentase, dan sisa kebiasaan harian.

````dart
/// Hasil perhitungan bersama untuk Dashboard dan statistik fase berikutnya.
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
}
````

## `lib/models/habit_model.dart`

Penulisan progres satu hari tanpa memutasi riwayat lama.

````dart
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
````

## `lib/utils/date_helpers.dart`

Tanggal lokal dan jadwal tengah malam kalender.

````dart
/// Mengambil tanggal lokal tanpa jam agar perbandingan hari konsisten.
DateTime normalizeDate(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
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

## `lib/utils/habit_statistics.dart`

Sumber perhitungan progres dan jumlah selesai bersama.

````dart
import '../models/daily_habit_summary.dart';
import '../models/habit_model.dart';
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
````

## `lib/widgets/habit_card.dart`

Kontrol tambah, kurangi, selesai, dan batalkan.

````dart
import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_model.dart';
import '../models/habit_tracking_action.dart';
import 'category_chip.dart';

/// Kartu ringkas yang membaca target dan progres dari catatan habit.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.date,
    this.onEdit,
    this.onDelete,
    this.onTrackingAction,
  });

  final HabitModel habit;
  final DateTime date;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<HabitTrackingAction>? onTrackingAction;

  /// Menampilkan progres dan mengirim aksi; AppShell menjadi pemilik perubahan.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = habit.progressOn(date);
    final target = habit.targetOn(date);
    final completed = habit.isCompletedOn(date);
    final color = colorForCategory(habit.category);
    final statusColor = completed
        ? const Color(0xFF166534)
        : theme.colorScheme.onSurfaceVariant;
    final fraction = target > 0
        ? (progress / target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Card(
      color: completed ? const Color(0xFFF0FDF4) : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: completed
              ? const Color(0xFFBBF7D0)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(iconForHabit(habit.iconKey), color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Ikon ini adalah indikator, bukan checkbox interaktif.
                Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.timelapse_rounded,
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CategoryChip(category: habit.category),
                Text(
                  '$progress / $target ${habit.unit}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: fraction, end: fraction),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 5,
                color: color,
                backgroundColor: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                semanticsLabel:
                    'Progres ${habit.name}: $progress dari $target ${habit.unit}',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              completed
                  ? 'Target tercapai'
                  : progress == 0
                  ? 'Belum dimulai'
                  : 'Sedang berjalan',
              style: theme.textTheme.labelMedium?.copyWith(color: statusColor),
            ),
            if (onTrackingAction != null && habit.isActiveOn(date)) ...[
              const SizedBox(height: 16),
              // Tombol turun baris saat teks membesar; tidak ada tinggi tetap.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton.outlined(
                    key: ValueKey('decrement-${habit.id}'),
                    tooltip: 'Kurangi progres ${habit.name}',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: progress > 0
                        ? () => onTrackingAction!(HabitTrackingAction.decrement)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  IconButton.outlined(
                    key: ValueKey('increment-${habit.id}'),
                    tooltip: 'Tambah progres ${habit.name}',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: progress < target
                        ? () => onTrackingAction!(HabitTrackingAction.increment)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                  FilledButton.tonalIcon(
                    key: ValueKey('complete-${habit.id}'),
                    onPressed: () => onTrackingAction!(
                      completed
                          ? HabitTrackingAction.reset
                          : HabitTrackingAction.complete,
                    ),
                    icon: Icon(
                      completed ? Icons.undo_rounded : Icons.check_rounded,
                    ),
                    label: Text(
                      completed ? 'Batalkan selesai' : 'Tandai selesai',
                    ),
                  ),
                ],
              ),
            ],
            if (onEdit != null || onDelete != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (onEdit != null)
                    TextButton.icon(
                      key: ValueKey('edit-${habit.id}'),
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  if (onDelete != null)
                    TextButton.icon(
                      key: ValueKey('delete-${habit.id}'),
                      onPressed: onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Hapus'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
````

## `lib/widgets/progress_card.dart`

Ringkasan terbaru dengan animasi indikator progres.

````dart
import 'package:flutter/material.dart';

import '../models/daily_habit_summary.dart';

/// Ringkasan menerima hasil kalkulasi bersama agar seluruh halaman konsisten.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.summary});

  final DailyHabitSummary summary;

  /// Menampilkan jumlah dan persentase terbaru dengan animasi progres singkat.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onPrimary;
    final fraction = summary.fraction;
    final percentage = summary.percentage;
    final remaining = summary.remainingCount;
    final message = summary.totalCount == 0
        ? 'Mulai dengan satu kebiasaan baik.'
        : remaining == 0
        ? 'Semua target hari ini tercapai. Kerja bagus!'
        : '$remaining kebiasaan lagi untuk menuntaskan harimu.';

    return Card(
      color: theme.colorScheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                Text(
                  'Progres hari ini',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$percentage%',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${summary.completedCount} dari ${summary.totalCount} kebiasaan selesai',
              style: theme.textTheme.bodyLarge?.copyWith(color: foreground),
            ),
            const SizedBox(height: 20),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: fraction, end: fraction),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: foreground,
                backgroundColor: foreground.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(8),
                semanticsLabel: 'Persentase kebiasaan selesai hari ini',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
````

## `lib/screens/home_screen.dart`

Tracking dan ringkasan Dashboard dari data bersama.

````dart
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
````

## `lib/screens/habits_screen.dart`

Tracking dari daftar manajemen dengan filter tetap aktif.

````dart
import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_model.dart';
import '../models/habit_tracking_action.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/page_content.dart';

/// Pencarian dan filter bersifat lokal; daftar habit tetap milik AppShell.
class HabitsScreen extends StatefulWidget {
  const HabitsScreen({
    super.key,
    required this.habits,
    required this.date,
    required this.onAddHabit,
    required this.onEditHabit,
    required this.onDeleteHabit,
    this.onTrackHabit,
  });

  final List<HabitModel> habits;
  final DateTime date;
  final Future<bool> Function() onAddHabit;
  final ValueChanged<HabitModel> onEditHabit;
  final ValueChanged<HabitModel> onDeleteHabit;
  final HabitTrackingCallback? onTrackHabit;

  /// Membuat state untuk mempertahankan pencarian ketika berpindah tab.
  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final _searchController = TextEditingController();
  String? _category;

  /// Melepaskan controller pencarian.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Mengembalikan seluruh daftar tanpa filter atau kata pencarian.
  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _category = null;
    });
  }

  /// Membuka form; setelah berhasil, tampilkan semua agar habit baru terlihat.
  Future<void> _addHabit() async {
    final saved = await widget.onAddHabit();
    if (mounted && saved) _resetFilters();
  }

  /// Menggabungkan filter kategori dan pencarian nama tanpa membedakan kapital.
  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.habits.where((habit) {
      return (_category == null || habit.category == _category) &&
          habit.name.toLowerCase().contains(query);
    }).toList();
    final theme = Theme.of(context);
    return PageContent(
      children: [
        Text('Semua kebiasaanmu', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '${widget.habits.length} kebiasaan · ${filtered.length} ditampilkan',
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _addHabit,
          icon: const Icon(Icons.add),
          label: const Text('Tambah kebiasaan'),
        ),
        const SizedBox(height: 24),
        TextField(
          key: const ValueKey('habit-search'),
          controller: _searchController,
          decoration: InputDecoration(
            labelText: 'Cari kebiasaan',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () => setState(_searchController.clear),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Semua'),
              selected: _category == null,
              onSelected: (_) => setState(() => _category = null),
            ),
            for (final category in categoryColors.keys)
              ChoiceChip(
                label: Text(category),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (widget.habits.isEmpty)
          const EmptyState(
            icon: Icons.playlist_add_rounded,
            title: 'Belum ada kebiasaan',
            message: 'Tekan Tambah kebiasaan untuk membuat rutinitas pertama.',
          )
        else if (filtered.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Tidak ada hasil',
            message: 'Coba nama atau kategori lain.',
            action: OutlinedButton(
              onPressed: _resetFilters,
              child: const Text('Reset pencarian dan filter'),
            ),
          )
        else
          for (final habit in filtered) ...[
            HabitCard(
              key: ValueKey('managed-${habit.id}'),
              habit: habit,
              date: widget.date,
              onEdit: () => widget.onEditHabit(habit),
              onDelete: () => widget.onDeleteHabit(habit),
              onTrackingAction: widget.onTrackHabit == null
                  ? null
                  : (action) =>
                        widget.onTrackHabit!(habit.id, widget.date, action),
            ),
            const SizedBox(height: 16),
          ],
      ],
    );
  }
}
````

## `lib/screens/app_shell.dart`

Mutasi setState, timer harian, lifecycle, dan feedback.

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
            const StatisticsScreen(),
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

Pengujian tracking, klik cepat, tanggal, dan riwayat.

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
        calculateDailySummary(habits, DateTime(2026, 12, 7)).totalCount,
        0,
      );
      final future = createDummyHabits(tomorrow).first;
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
        () => original.withProgress(DateTime(2026, 12, 7), 1),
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

## `tool/export_phase_5.py`

Generator dokumen kode lengkap fase ini.

````python
"""Mengekspor panduan dan kode lengkap Fase 5 dari sumber project saat ini."""

from pathlib import Path


SOURCES = [
    ("lib/models/habit_tracking_action.dart", "Aksi tracking eksplisit beserta callback bertanggal."),
    ("lib/models/daily_habit_summary.dart", "Jumlah, rasio, persentase, dan sisa kebiasaan harian."),
    ("lib/models/habit_model.dart", "Penulisan progres satu hari tanpa memutasi riwayat lama."),
    ("lib/utils/date_helpers.dart", "Tanggal lokal dan jadwal tengah malam kalender."),
    ("lib/utils/habit_statistics.dart", "Sumber perhitungan progres dan jumlah selesai bersama."),
    ("lib/widgets/habit_card.dart", "Kontrol tambah, kurangi, selesai, dan batalkan."),
    ("lib/widgets/progress_card.dart", "Ringkasan terbaru dengan animasi indikator progres."),
    ("lib/screens/home_screen.dart", "Tracking dan ringkasan Dashboard dari data bersama."),
    ("lib/screens/habits_screen.dart", "Tracking dari daftar manajemen dengan filter tetap aktif."),
    ("lib/screens/app_shell.dart", "Mutasi setState, timer harian, lifecycle, dan feedback."),
    ("test/habit_tracking_test.dart", "Pengujian tracking, klik cepat, tanggal, dan riwayat."),
    ("tool/export_phase_5.py", "Generator dokumen kode lengkap fase ini."),
]

GUIDE = """# Fase 5 — Habit Tracking

Menggunakan Flutter, Dart, Material 3, StatefulWidget, setState,
dan data lokal dalam memori.

## Fitur selesai

- Tambah/kurangi progres satu unit dari Dashboard maupun My Habits.
- Tandai selesai untuk mengisi progres hingga target.
- Batalkan selesai untuk mengembalikan progres hari ini ke nol.
- Tombol minus nonaktif pada nol; plus nonaktif ketika target tercapai.
- Ringkasan dan persentase berubah otomatis dari data yang sama.
- Kartu selesai berubah hijau, disertai ikon cek, status, dan animasi progres.
- Pesan penyelesaian menyediakan aksi Batalkan, termasuk saat kartu selesai
  disembunyikan oleh pengaturan profil.
- Animasi menghormati pengaturan pengurangan animasi perangkat.
- Pergantian tanggal otomatis saat tengah malam dan saat aplikasi aktif kembali.
- Riwayat per tanggal tetap tersimpan sepanjang sesi aplikasi.

## Alur state

1. HabitCard mengirim ID, tanggal yang ditampilkan, dan jenis aksi ke AppShell.
2. AppShell memeriksa tanggal lokal terbaru dan mencari habit berdasarkan ID.
3. Progres dihitung dari objek paling baru, sehingga klik cepat tidak menimpa
   hasil klik sebelumnya.
4. HabitModel.withProgress membuat salinan catatan pada tanggal tersebut.
   Nilai dibatasi antara nol dan target; tanggal sebelum pembuatan ditolak.
5. AppShell mengganti objek dalam setState; Dashboard dan My Habits diperbarui.
6. Ringkasan dihitung kembali oleh calculateDailySummary dari semua habit
   yang sudah berlaku pada tanggal itu, sebelum filter tampilan diterapkan.

## Rumus

```text
Habit selesai = progres pada tanggal tersebut >= target tanggal tersebut
Jumlah selesai = banyaknya habit yang memenuhi target
Rasio harian = jumlah selesai / jumlah habit yang berlaku
Persentase = rasio harian × 100%
```

Contoh: 3 selesai dari 5 habit = 60%.
Ketika Drink Water mencapai 8/8, jumlah selesai menjadi 4/5 = 80%.
Progres 7/8 belum menambah jumlah habit selesai.
Daftar kosong menghasilkan 0%, tanpa pembagian dengan nol.
Pembulatan persentase hanya dilakukan untuk angka tampilan.

Batalkan selesai dan aksi Batalkan pada snackbar mengembalikan progres ke nol.
Tombol minus hanya mengurangi satu unit; dari 8/8 menjadi 7/8,
status selesai ikut dibatalkan tanpa menghapus tujuh unit yang tersisa.

## Penanganan tanggal

- Kunci catatan menggunakan tanggal lokal `yyyy-MM-dd`.
- AppShell menyimpan satu tanggal aktif untuk seluruh halaman.
- Timer sekali jalan dijadwalkan ke tengah malam kalender berikutnya;
  tidak memakai asumsi bahwa setiap hari selalu persis 24 jam.
- Timer dihentikan saat aplikasi tidak aktif dan ketika widget dilepas.
- Ketika resume, tanggal diperiksa lalu timer dijadwalkan kembali.
- Tanggal juga diperiksa sebelum aksi tracking, perpindahan tab, dan penyimpanan form.
- Klik dari kartu hari lama ditolak setelah tanggal berubah agar tidak menulis
  progres ke hari yang salah.
- Hari tanpa catatan menampilkan nol; dummy data tidak dibuat ulang saat hari berganti.
- Jam dapat disuntikkan pada AppShell untuk pengujian tanpa mengubah jam perangkat.

## Menjalankan

```powershell
flutter run -d chrome
```

Jika aplikasi fase sebelumnya masih berjalan, gunakan hot restart.
Untuk build dan preview web:

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 5081 --bind 127.0.0.1 --directory build/web
```

Buka http://127.0.0.1:5081/ setelah server preview berjalan.

## Pengujian manual

1. Buka Beranda: dummy awal menunjukkan 3/5 selesai, yaitu 60%.
2. Tambah progres Drink Water dari 4/8 ke 7/8: ringkasan tetap 60%.
3. Tambah satu lagi: 8/8, kartu hijau, ringkasan 80%, dan feedback muncul.
4. Buka My Habits: progres Drink Water juga 8/8.
5. Tekan minus: menjadi 7/8 dan ringkasan Dashboard kembali 60%.
6. Tekan Tandai selesai, kemudian Batalkan selesai: progres menjadi 0/8.
7. Matikan tampilan habit selesai di Profil; selesaikan satu habit di Dashboard.
8. Habit tersebut hilang dari daftar; tekan Batalkan pada snackbar agar muncul
   kembali dengan progres nol. Ringkasan tetap menghitung seluruh habit.
9. Lengkapi seluruh habit untuk melihat progres 100%.

Untuk pergantian hari, jalankan pengujian otomatis yang menyimulasikan
tengah malam, resume setelah beberapa hari, dan klik dari tampilan tanggal lama:

```powershell
flutter analyze
flutter test
flutter test test/habit_tracking_test.dart
```

## Alasan perubahan file

Perhitungan dipindahkan ke utilitas bersama agar Dashboard dan statistik pada
fase berikutnya menggunakan rumus yang sama. Model menulis catatan baru melalui
salinan map agar riwayat dan objek sebelumnya tetap utuh. Callback menyertakan
tanggal dan ID agar aman terhadap pergantian hari serta klik cepat.

Fase ini tetap memakai memori lokal. Menutup atau memulai ulang aplikasi
mengembalikan data ke dummy awal. Halaman Statistics dilengkapi pada Fase 6.

## Checklist

- [x] Menandai habit selesai.
- [x] Membatalkan selesai.
- [x] Mengubah progres parsial dengan tombol minus/plus.
- [x] Memperbarui jumlah selesai dan persentase secara otomatis.
- [x] Sinkronisasi Dashboard dan My Habits melalui setState.
- [x] Feedback visual dan aksi pembatalan.
- [x] Catatan terpisah per tanggal lokal.
- [x] Pergantian hari dan resume menjaga riwayat.
- [x] Komentar bahasa Indonesia pada fungsi dan logika penting.

## File dibuat atau diubah

"""


def main():
    """Menulis isi lengkap setiap file sumber serta panduan pengguna fase ini."""
    root = Path(__file__).resolve().parents[1]
    fence = "`" * 4
    parts = [GUIDE, "| File | Fungsi |\n|---|---|\n"]
    for name, description in SOURCES:
        parts.append(f"| `{name}` | {description} |\n")
    parts.append(
        "\nDokumen dibuat dengan `python tool/export_phase_5.py`.\n"
        "Seluruh isi file berikut disalin dari sumber aktual saat ekspor.\n"
    )
    for name, description in SOURCES:
        source = root / name
        language = "dart" if source.suffix == ".dart" else "python"
        content = source.read_text(encoding="utf-8").rstrip()
        parts.append(
            f"\n## `{name}`\n\n{description}\n\n"
            f"{fence}{language}\n{content}\n{fence}\n"
        )
    destination = root / "docs/fase_5.md"
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text("".join(parts), encoding="utf-8")
    print(f"{destination}: {len(SOURCES)} file sumber lengkap.")


if __name__ == "__main__":
    main()
````
