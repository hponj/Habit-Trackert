# Fase 4 — Manajemen Habit

Implementasi menggunakan Flutter 3.44.6, Dart 3.12.2, Material 3,
StatefulWidget, setState, dan data lokal dalam memori.

## Fitur yang selesai

- Menambah kebiasaan dari Dashboard maupun My Habits.
- Mengedit nama, kategori, ikon, target, dan satuan.
- Menghapus kebiasaan setelah dialog konfirmasi.
- Mencari nama tanpa membedakan huruf besar/kecil dan memfilter kategori.
- Memperbarui Dashboard dan My Habits dari satu sumber data.
- Mengedit nama, email, dan avatar profil lokal.
- Mengatur visibilitas kebiasaan selesai pada Dashboard.
- Menampilkan feedback penyimpanan dan penghapusan melalui SnackBar.

## Cara kerja dan alasan perubahan

1. `AppShell` memiliki daftar habit, profil, dan pengaturan. Semua mutasi
   terjadi di dalam `setState`, sehingga halaman membaca nilai yang sama.
2. Add Habit sekarang adalah `StatefulWidget`. Controller, kategori,
   dan ikon merupakan draft lokal. Tombol Batal atau kembali tidak menyimpan.
3. Form mengembalikan `HabitFormData` melalui `Navigator.pop`.
   AppShell memberi ID unik selama sesi untuk habit baru, atau memperbarui
   habit lama berdasarkan ID. Nama yang sama diperbolehkan.
4. `HabitModel.updateDetails` mempertahankan ID dan tanggal mulai.
   Map riwayat disalin; target hari sebelumnya tetap utuh.
   Progres hari ini dibatasi ke target baru bila target diturunkan.
5. Hapus membuang habit beserta riwayatnya setelah konfirmasi.
6. Pencarian dan filter hanya mengubah tampilan My Habits. Setelah tambah
   berhasil dari My Habits, filter direset agar habit baru langsung terlihat.
7. Pengaturan profil menyembunyikan kartu yang selesai di Dashboard saja.
   Ringkasan tetap memakai semua habit; My Habits tetap menampilkan semuanya.
8. Avatar merupakan ilustrasi PNG lokal buatan project, bukan foto orang nyata.
   Seluruh aset dibundel, tanpa permintaan gambar ke internet.

## Validasi

- Nama dan satuan tidak boleh kosong atau hanya berupa spasi.
- Nama maksimal 60 karakter; satuan maksimal 20 karakter.
- Target berupa bilangan bulat 1 sampai 999999.
- Kategori dan ikon mempunyai pilihan awal yang valid dan dapat diganti.
- Email profil diperiksa format dasarnya tanpa autentikasi.
- Input teks di-trim sebelum disimpan.
- Form menggulir ke field bermasalah saat penyimpanan ditolak.

## Menjalankan aplikasi

Jalankan dari folder project:

```powershell
flutter pub get
flutter run -d chrome
```

Pada sesi Flutter yang masih menjalankan fase sebelumnya, lakukan hot restart
agar perubahan state awal dan aset dimuat.

Build web dengan resource renderer lokal:

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 5081 --bind 127.0.0.1 --directory build/web
```

Buka http://127.0.0.1:5081/ setelah server dijalankan.
Server ini hanya menyajikan file aplikasi untuk preview di browser.

## Pengujian manual

1. Dari Beranda, tekan Tambah kebiasaan.
2. Coba simpan nama kosong atau target 0; periksa pesan validasi.
3. Isi nama, pilih kategori dan ikon, isi target dan satuan, lalu simpan.
4. Pastikan habit muncul pada Beranda dan My Habits.
5. Cari nama tersebut, ubah filter kategori, lalu reset pencarian.
6. Tekan Edit, ubah nama dan target, lalu simpan; periksa kedua halaman.
7. Buka Edit lagi, ubah input, lalu Batal; data tersimpan harus tetap sama.
8. Tekan Hapus, pilih Batal, lalu ulangi dan konfirmasikan Hapus.
9. Pada Profil, ubah nama, email, dan avatar. Periksa sapaan di Beranda.
10. Matikan tampilan habit selesai; kartu selesai hilang, progres tetap sama.

## Pemeriksaan otomatis

```powershell
flutter analyze
flutter test
```

Pengujian mencakup navigasi, CRUD, pembatalan, validasi input, pencarian/filter,
profil/avatar, sinkronisasi pengaturan, tanggal, kondisi kosong, riwayat target,
serta layout 320–1440 piksel dan skala teks 160%.
Form dan dialog juga diuji pada viewport kecil dengan simulasi keyboard terbuka.

## Batas fase

Perubahan disimpan selama aplikasi berjalan dan kembali ke dummy data ketika
aplikasi dimulai ulang. Kontrol pencatatan progres interaktif dibuat pada Fase 5.
Statistics masih menjadi kerangka untuk implementasi Fase 6.

## Checklist

- [x] Tambah habit dari kedua halaman.
- [x] Edit detail dan target.
- [x] Hapus dengan konfirmasi.
- [x] Pilihan kategori dan ikon.
- [x] Validasi input.
- [x] Sinkronisasi melalui setState.
- [x] Pencarian, filter, dan kondisi tanpa hasil.
- [x] Edit profil dan avatar lokal.
- [x] Pengaturan visibilitas Dashboard.
- [x] Komentar bahasa Indonesia pada fungsi dan logika penting.

## Daftar file dibuat atau diubah

| File | Fungsi |
|---|---|
| `pubspec.yaml` | Registrasi aset avatar lokal. |
| `lib/models/habit_form_data.dart` | Hasil form sebelum memperoleh ID dan riwayat. |
| `lib/models/habit_model.dart` | Edit detail dengan ID dan riwayat yang terjaga. |
| `lib/utils/form_validators.dart` | Validasi teks wajib, target, dan email. |
| `lib/data/habit_options.dart` | Ikon, label ikon, dan kategori form. |
| `lib/data/profile_options.dart` | Daftar aset avatar lokal. |
| `lib/data/dummy_profile.dart` | Profil awal dengan avatar bawaan. |
| `lib/widgets/habit_icon_picker.dart` | Pemilih ikon responsif. |
| `lib/widgets/habit_card.dart` | Aksi edit dan hapus pada kartu manajemen. |
| `lib/widgets/profile_avatar.dart` | Tampilan avatar yang dapat digunakan ulang. |
| `lib/widgets/profile_editor_dialog.dart` | Dialog edit profil dengan validasi. |
| `lib/screens/add_habit_screen.dart` | Form StatefulWidget untuk tambah dan edit. |
| `lib/screens/habits_screen.dart` | Daftar, pencarian, filter, dan aksi manajemen. |
| `lib/screens/profile_screen.dart` | Profil, avatar, dan pengaturan visibilitas. |
| `lib/screens/home_screen.dart` | Filter tampilan tanpa mengubah perhitungan progres. |
| `lib/screens/app_shell.dart` | Satu sumber data serta callback CRUD dan profil. |
| `test/widget_test.dart` | Regresi navigasi, responsivitas, tanggal, dan daftar kosong. |
| `test/habit_management_test.dart` | Alur CRUD, validasi, profil, keyboard, dan riwayat. |
| `assets/images/avatars/README.md` | Asal aset dan cara membuat ulang avatar. |
| `tool/generate_avatars.py` | Generator PNG lokal tanpa dependensi tambahan. |
| `tool/export_phase_4.py` | Generator dokumentasi kode lengkap fase ini. |

Aset PNG baru:

- [assets/images/avatars/avatar_purple.png](../assets/images/avatars/avatar_purple.png)
- [assets/images/avatars/avatar_green.png](../assets/images/avatars/avatar_green.png)
- [assets/images/avatars/avatar_blue.png](../assets/images/avatars/avatar_blue.png)

Dokumen ini dihasilkan oleh `python tool/export_phase_4.py`.
Bagian berikut memuat isi lengkap setiap file sumber yang terdaftar.

## `pubspec.yaml`

Registrasi aset avatar lokal.

````yaml
name: habit_tracker
description: "Habit Tracker: aplikasi kebiasaan harian dengan Flutter dan Material 3."
publish_to: 'none'
version: 1.0.0+1

# Sesuai Dart yang disertakan pada Flutter 3.44.6 di project ini.
environment:
  sdk: ^3.12.2

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
  # Seluruh avatar dibundel sehingga profil tidak memerlukan akses jaringan.
  assets:
    - assets/images/avatars/
````

## `lib/models/habit_form_data.dart`

Hasil form sebelum memperoleh ID dan riwayat.

````dart
/// Hasil form yang belum memiliki ID atau riwayat; AppShell mengelolanya.
class HabitFormData {
  const HabitFormData({
    required this.name,
    required this.category,
    required this.iconKey,
    required this.dailyTarget,
    required this.unit,
  });

  final String name;
  final String category;
  final String iconKey;
  final int dailyTarget;
  final String unit;
}
````

## `lib/models/habit_model.dart`

Edit detail dengan ID dan riwayat yang terjaga.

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

## `lib/utils/form_validators.dart`

Validasi teks wajib, target, dan email.

````dart
/// Menolak teks kosong, termasuk teks yang hanya berisi spasi.
String? validateRequired(String? value, String label) {
  return value == null || value.trim().isEmpty ? '$label wajib diisi.' : null;
}

/// Menerima target bilangan bulat positif sesuai kapasitas field enam digit.
String? validateDailyTarget(String? value) {
  final target = int.tryParse(value?.trim() ?? '');
  if (target == null || target < 1 || target > 999999) {
    return 'Masukkan bilangan bulat 1–999999.';
  }
  return null;
}

/// Memeriksa format dasar email lokal, tanpa autentikasi atau akses jaringan.
String? validateEmail(String? value) {
  final requiredError = validateRequired(value, 'Email');
  if (requiredError != null) return requiredError;
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value!.trim())) {
    return 'Format email tidak valid.';
  }
  return null;
}
````

## `lib/data/habit_options.dart`

Ikon, label ikon, dan kategori form.

````dart
import 'package:flutter/material.dart';

/// Ikon konstan mendukung optimasi font Flutter pada build release.
const habitIcons = <String, IconData>{
  'exercise': Icons.fitness_center_rounded,
  'book': Icons.menu_book_rounded,
  'code': Icons.code_rounded,
  'water': Icons.water_drop_outlined,
  'prayer': Icons.mosque_outlined,
  'lifestyle': Icons.self_improvement_rounded,
};

/// Label pemilih ikon untuk tooltip, pembaca layar, dan tampilan form.
const habitIconLabels = <String, String>{
  'exercise': 'Olahraga',
  'book': 'Buku',
  'code': 'Kode',
  'water': 'Air',
  'prayer': 'Ibadah',
  'lifestyle': 'Rutinitas',
};

/// Aksen kategori menggunakan warna gelap agar label tetap mudah dibaca.
const categoryColors = <String, Color>{
  'Health': Color(0xFF166534),
  'Education': Color(0xFF1D4ED8),
  'Productivity': Color(0xFF7C3AED),
  'Spiritual': Color(0xFF0F766E),
  'Lifestyle': Color(0xFF9D174D),
};

/// Memberikan ikon cadangan bila key belum terdaftar.
IconData iconForHabit(String key) {
  return habitIcons[key] ?? Icons.task_alt_rounded;
}

/// Memberikan warna cadangan untuk kategori yang belum terdaftar.
Color colorForCategory(String category) {
  return categoryColors[category] ?? const Color(0xFF475569);
}
````

## `lib/data/profile_options.dart`

Daftar aset avatar lokal.

````dart
/// Avatar ilustrasi yang dibundel lokal, tanpa permintaan gambar ke internet.
const defaultProfileAvatar = 'assets/images/avatars/avatar_purple.png';

const profileAvatarAssets = [
  defaultProfileAvatar,
  'assets/images/avatars/avatar_green.png',
  'assets/images/avatars/avatar_blue.png',
];
````

## `lib/data/dummy_profile.dart`

Profil awal dengan avatar bawaan.

````dart
import '../models/user_profile_model.dart';
import 'profile_options.dart';

/// Profil awal untuk kerangka halaman; hanya tersimpan selama sesi.
const dummyProfile = UserProfileModel(
  name: 'Faheem',
  email: 'faheem@habit.example',
  avatarAsset: defaultProfileAvatar,
);
````

## `lib/widgets/habit_icon_picker.dart`

Pemilih ikon responsif.

````dart
import 'package:flutter/material.dart';

import '../data/habit_options.dart';

/// Pemilih ikon terkontrol; pilihan disimpan oleh state form.
class HabitIconPicker extends StatelessWidget {
  const HabitIconPicker({
    super.key,
    required this.selectedKey,
    required this.onChanged,
  });

  final String selectedKey;
  final ValueChanged<String> onChanged;

  /// Wrap membuat pilihan turun baris tanpa melampaui layar kecil.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 16,
      children: [
        for (final entry in habitIcons.entries)
          SizedBox(
            width: 80,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Pilih ikon ${habitIconLabels[entry.key]}',
                  isSelected: selectedKey == entry.key,
                  onPressed: () => onChanged(entry.key),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(56, 56),
                    side: BorderSide(
                      color: selectedKey == entry.key
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  icon: Icon(entry.value),
                ),
                const SizedBox(height: 6),
                Text(
                  habitIconLabels[entry.key]!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
````

## `lib/widgets/habit_card.dart`

Aksi edit dan hapus pada kartu manajemen.

````dart
import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_model.dart';
import 'category_chip.dart';

/// Kartu ringkas yang membaca target dan progres dari catatan habit.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.date,
    this.onEdit,
    this.onDelete,
  });

  final HabitModel habit;
  final DateTime date;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Menampilkan status sebagai informasi; kontrol tracking hadir pada Fase 5.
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
            LinearProgressIndicator(
              value: fraction,
              minHeight: 5,
              color: color,
              backgroundColor: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              // Nilai persentase aksesibilitas dihitung oleh Flutter.
              semanticsLabel:
                  'Progres ${habit.name}: $progress dari $target ${habit.unit}',
            ),
            const SizedBox(height: 8),
            Text(
              completed ? 'Target tercapai' : 'Sedang berjalan',
              style: theme.textTheme.labelMedium?.copyWith(color: statusColor),
            ),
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

## `lib/widgets/profile_avatar.dart`

Tampilan avatar yang dapat digunakan ulang.

````dart
import 'package:flutter/material.dart';

/// Avatar lokal yang digunakan kembali di profil dan pemilih avatar.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.asset, this.radius = 36});

  final String? asset;
  final double radius;

  /// Menampilkan aset dengan potongan lingkaran atau ikon untuk profil kosong.
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: asset == null
          ? Icon(Icons.person_outline_rounded, size: radius)
          : ClipOval(
              child: Image.asset(
                asset!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                semanticLabel: 'Avatar profil',
              ),
            ),
    );
  }
}
````

## `lib/widgets/profile_editor_dialog.dart`

Dialog edit profil dengan validasi.

````dart
import 'package:flutter/material.dart';

import '../data/profile_options.dart';
import '../models/user_profile_model.dart';
import '../utils/form_validators.dart';
import 'profile_avatar.dart';

/// Form profil dengan salinan input lokal sehingga Batal tidak mengubah data.
class ProfileEditorDialog extends StatefulWidget {
  const ProfileEditorDialog({super.key, required this.profile});

  final UserProfileModel profile;

  /// Menyiapkan state input nama, email, dan avatar.
  @override
  State<ProfileEditorDialog> createState() => _ProfileEditorDialogState();
}

class _ProfileEditorDialogState extends State<ProfileEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late String _avatarAsset;
  bool _saving = false;

  /// Mengisi draft profil dari nilai yang sedang aktif.
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _emailController = TextEditingController(text: widget.profile.email);
    _avatarAsset = widget.profile.avatarAsset ?? profileAvatarAssets.first;
  }

  /// Melepaskan controller ketika dialog ditutup.
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  /// Mengembalikan profil tervalidasi satu kali kepada AppShell.
  void _save() {
    if (_saving) return;
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      Scrollable.ensureVisible(
        errors.first.context,
        duration: const Duration(milliseconds: 200),
      );
      return;
    }
    setState(() => _saving = true);
    Navigator.of(context).pop(
      UserProfileModel(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        avatarAsset: _avatarAsset,
      ),
    );
  }

  /// Dialog dapat digulir agar input tetap terjangkau saat keyboard muncul.
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Edit profil'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const ValueKey('profile-name'),
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama'),
                maxLength: 60,
                textInputAction: TextInputAction.next,
                validator: (value) => validateRequired(value, 'Nama'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('profile-email'),
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                maxLength: 254,
                textInputAction: TextInputAction.done,
                validator: validateEmail,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 20),
              const Text('Pilih avatar'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (
                    var index = 0;
                    index < profileAvatarAssets.length;
                    index++
                  )
                    IconButton.filledTonal(
                      tooltip: 'Pilih avatar ${index + 1}',
                      isSelected: _avatarAsset == profileAvatarAssets[index],
                      style: IconButton.styleFrom(
                        minimumSize: const Size(64, 64),
                        side: BorderSide(
                          color: _avatarAsset == profileAvatarAssets[index]
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      onPressed: () => setState(
                        () => _avatarAsset = profileAvatarAssets[index],
                      ),
                      icon: ProfileAvatar(
                        asset: profileAvatarAssets[index],
                        radius: 24,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const ValueKey('save-profile'),
          onPressed: _saving ? null : _save,
          child: const Text('Simpan profil'),
        ),
      ],
    );
  }
}
````

## `lib/screens/add_habit_screen.dart`

Form StatefulWidget untuk tambah dan edit.

````dart
import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_form_data.dart';
import '../models/habit_model.dart';
import '../utils/form_validators.dart';
import '../widgets/habit_icon_picker.dart';
import '../widgets/page_content.dart';

/// Satu form untuk tambah dan edit; data bersama baru berubah setelah Simpan.
class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key, this.initialHabit});

  final HabitModel? initialHabit;

  /// Menyediakan state lokal bagi input dan pilihan ikon.
  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _unitController;
  late String _category;
  late String _iconKey;
  bool _saving = false;

  /// Mengisi form dengan data lama saat edit, atau nilai awal saat tambah.
  @override
  void initState() {
    super.initState();
    final habit = widget.initialHabit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _targetController = TextEditingController(
      text: habit?.dailyTarget.toString() ?? '1',
    );
    _unitController = TextEditingController(text: habit?.unit ?? 'kali');
    _category = habit?.category ?? 'Health';
    _iconKey = habit?.iconKey ?? 'exercise';
  }

  /// Melepaskan controller ketika form ditutup.
  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  /// Memvalidasi lalu mengembalikan hasil; ID dan riwayat ditangani AppShell.
  void _save() {
    if (_saving) return;
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      // Bawa field yang salah ke layar, termasuk ketika keyboard terbuka.
      Scrollable.ensureVisible(
        errors.first.context,
        duration: const Duration(milliseconds: 200),
      );
      return;
    }
    setState(() => _saving = true);
    Navigator.of(context).pop(
      HabitFormData(
        name: _nameController.text.trim(),
        category: _category,
        iconKey: _iconKey,
        dailyTarget: int.parse(_targetController.text.trim()),
        unit: _unitController.text.trim(),
      ),
    );
  }

  /// Membatalkan form tanpa mengirim hasil atau mengubah data aplikasi.
  void _cancel() {
    Navigator.of(context).pop();
  }

  /// Menyusun form yang bisa digulir dan aman saat keyboard muncul.
  @override
  Widget build(BuildContext context) {
    final editing = widget.initialHabit != null;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _cancel),
        title: Text(editing ? 'Edit kebiasaan' : 'Tambah kebiasaan'),
      ),
      body: SafeArea(
        child: PageContent(
          children: [
            Text(
              editing ? 'Sesuaikan rutinitasmu' : 'Mulai kebiasaan baru',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              editing
                  ? 'Perubahan target berlaku hari ini dan seterusnya. '
                        'Riwayat hari sebelumnya tetap tersimpan.'
                  : 'Pilih kegiatan dan target yang ingin kamu jalankan setiap hari.',
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const ValueKey('habit-name'),
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama kebiasaan',
                      hintText: 'Contoh: Jalan pagi',
                    ),
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        validateRequired(value, 'Nama kebiasaan'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('habit-category'),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: [
                      for (final category in categoryColors.keys)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                    validator: (value) => validateRequired(value, 'Kategori'),
                  ),
                  const SizedBox(height: 24),
                  Text('Pilih ikon', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  HabitIconPicker(
                    selectedKey: _iconKey,
                    onChanged: (value) => setState(() => _iconKey = value),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const ValueKey('habit-target'),
                    controller: _targetController,
                    decoration: const InputDecoration(
                      labelText: 'Target harian',
                    ),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    maxLength: 6,
                    validator: validateDailyTarget,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('habit-unit'),
                    controller: _unitController,
                    decoration: const InputDecoration(
                      labelText: 'Satuan',
                      hintText: 'Contoh: menit, halaman, gelas, kali',
                    ),
                    maxLength: 20,
                    textInputAction: TextInputAction.done,
                    validator: (value) => validateRequired(value, 'Satuan'),
                    onFieldSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    key: const ValueKey('save-habit'),
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      editing ? 'Simpan perubahan' : 'Simpan kebiasaan',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _cancel,
                    child: const Text('Batal'),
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

## `lib/screens/habits_screen.dart`

Daftar, pencarian, filter, dan aksi manajemen.

````dart
import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_model.dart';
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
  });

  final List<HabitModel> habits;
  final DateTime date;
  final Future<bool> Function() onAddHabit;
  final ValueChanged<HabitModel> onEditHabit;
  final ValueChanged<HabitModel> onDeleteHabit;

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
            ),
            const SizedBox(height: 16),
          ],
      ],
    );
  }
}
````

## `lib/screens/profile_screen.dart`

Profil, avatar, dan pengaturan visibilitas.

````dart
import 'package:flutter/material.dart';

import '../models/user_profile_model.dart';
import '../widgets/page_content.dart';
import '../widgets/profile_avatar.dart';

/// Profil lokal dan pengaturan tampilan yang dimiliki bersama oleh AppShell.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onEditProfile,
    required this.showCompletedHabits,
    required this.onShowCompletedChanged,
  });

  final UserProfileModel profile;
  final VoidCallback onEditProfile;
  final bool showCompletedHabits;
  final ValueChanged<bool> onShowCompletedChanged;

  /// Membuka dialog informasi lokal; tidak memerlukan layanan eksternal.
  void _showAppInfo(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Habit Tracker',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(
        Icons.task_alt_rounded,
        size: 40,
        color: Theme.of(context).colorScheme.primary,
      ),
      children: const [
        Text(
          'Aplikasi untuk membangun kebiasaan positif dan memantau '
          'konsistensi harian. Dibuat dengan Flutter dan Material 3.',
        ),
        SizedBox(height: 12),
        Text(
          'Data demo bersifat lokal dan kembali ke awal saat aplikasi dibuka ulang.',
        ),
      ],
    );
  }

  /// Menyusun profil secara vertikal agar tetap muat pada layar kecil.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PageContent(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  ProfileAvatar(asset: profile.avatarAsset),
                  const SizedBox(height: 16),
                  Text(profile.name, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(profile.email, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  const Text('Profil lokal', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onEditProfile,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit profil'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: SwitchListTile(
            key: const ValueKey('show-completed'),
            value: showCompletedHabits,
            onChanged: onShowCompletedChanged,
            title: const Text('Tampilkan kebiasaan selesai di Dashboard'),
            subtitle: const Text(
              'Ringkasan progres tetap menghitung semua kebiasaan.',
            ),
            contentPadding: const EdgeInsets.all(20),
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _showAppInfo(context),
          icon: const Icon(Icons.info_outline_rounded),
          label: const Text('Tentang aplikasi'),
        ),
      ],
    );
  }
}
````

## `lib/screens/home_screen.dart`

Filter tampilan tanpa mengubah perhitungan progres.

````dart
import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../models/user_profile_model.dart';
import '../utils/date_helpers.dart';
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
  });

  final UserProfileModel profile;
  final List<HabitModel> habits;
  final DateTime date;
  final VoidCallback onAddHabit;
  final VoidCallback onViewHabits;
  final bool showCompletedHabits;

  /// Menyusun sapaan, ringkasan, dan daftar berdasarkan tanggal yang ditampilkan.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = normalizeDate(date);
    final todayHabits = habits.where((habit) {
      // Kebiasaan dengan tanggal mulai di masa depan belum dihitung.
      return !normalizeDate(habit.createdAt).isAfter(today);
    }).toList();
    final completedCount = todayHabits.where((habit) {
      return habit.isCompletedOn(today);
    }).length;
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
        ProgressCard(
          completedCount: completedCount,
          totalCount: todayHabits.length,
        ),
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
                      child: HabitCard(habit: habit, date: today),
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

## `lib/screens/app_shell.dart`

Satu sumber data serta callback CRUD dan profil.

````dart
import 'package:flutter/material.dart';

import '../data/dummy_habits.dart';
import '../data/dummy_profile.dart';
import '../models/habit_model.dart';
import '../models/habit_form_data.dart';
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
  const AppShell({super.key});

  /// Membuat state agar perpindahan tab dapat menggunakan setState.
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  late final List<HabitModel> _habits;
  UserProfileModel _profile = dummyProfile;
  bool _showCompletedHabits = true;
  int _nextHabitId = 1;

  static const _titles = ['Beranda', 'Kebiasaan', 'Statistik', 'Profil'];

  /// Membuat dummy data sekali, sehingga perpindahan tab tidak mereset data.
  @override
  void initState() {
    super.initState();
    _habits = createDummyHabits(DateTime.now());
  }

  /// Mengubah tab tanpa membuang halaman lain dari IndexedStack.
  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  /// Membuka satu form tambah/edit dan menerapkan hasilnya ke sumber bersama.
  Future<bool> _openHabitEditor([HabitModel? original]) async {
    // Pesan dari aksi sebelumnya tidak boleh menutupi tombol pada form baru.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final result = await Navigator.of(context).push<HabitFormData>(
      MaterialPageRoute<HabitFormData>(
        builder: (context) => AddHabitScreen(initialHabit: original),
      ),
    );
    if (!mounted || result == null) return false;

    final today = normalizeDate(DateTime.now());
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
          _habits[index] = original.updateDetails(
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

  /// Menampilkan satu pesan terbaru agar snackbar tidak menumpuk.
  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
              date: DateTime.now(),
              onAddHabit: () => _openHabitEditor(),
              onViewHabits: () => _selectTab(1),
              showCompletedHabits: _showCompletedHabits,
            ),
            HabitsScreen(
              habits: _habits,
              date: DateTime.now(),
              onAddHabit: () => _openHabitEditor(),
              onEditHabit: _openHabitEditor,
              onDeleteHabit: _deleteHabit,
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

## `test/widget_test.dart`

Regresi navigasi, responsivitas, tanggal, dan daftar kosong.

````dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app.dart';
import 'package:habit_tracker/data/dummy_habits.dart';
import 'package:habit_tracker/data/dummy_profile.dart';
import 'package:habit_tracker/screens/home_screen.dart';
import 'package:habit_tracker/theme/app_theme.dart';

/// Memeriksa kontrak navigasi dan ketahanan layout fondasi aplikasi.
void main() {
  testWidgets('Empat tab, dua jalur tambah, kembali, dan informasi aplikasi', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());

    // Beranda membuka Add Habit dan kembali lewat tombol halaman.
    expect(find.text('Halo, Faheem!'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('3 dari 5 kebiasaan selesai'), findsOneWidget);
    for (final name in [
      'Morning Exercise',
      'Read Books',
      'Learn Programming',
      'Drink Water',
      'Pray on Time',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah kebiasaan'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai kebiasaan baru'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Faheem!'), findsOneWidget);

    // Jalur kedua harus kembali ke Kebiasaan, bukan selalu ke Beranda.
    final viewAll = find.widgetWithText(TextButton, 'Lihat semua');
    await tester.ensureVisible(viewAll);
    await tester.tap(viewAll);
    await tester.pumpAndSettle();
    expect(find.text('Semua kebiasaanmu'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah kebiasaan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Semua kebiasaanmu'), findsOneWidget);

    await tester.tap(find.byTooltip('Buka Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('Lihat perjalananmu'), findsOneWidget);

    await tester.tap(find.byTooltip('Buka Profil'));
    await tester.pumpAndSettle();
    expect(find.text('faheem@habit.example'), findsOneWidget);
    final aboutButton = find.widgetWithText(OutlinedButton, 'Tentang aplikasi');
    await tester.ensureVisible(aboutButton);
    await tester.tap(aboutButton);
    await tester.pumpAndSettle();
    expect(find.byType(AboutDialog), findsOneWidget);
    expect(find.text('1.0.0'), findsOneWidget);

    // Jalur kembali sistem juga harus menutup dialog dengan benar.
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(AboutDialog), findsNothing);
    await tester.tap(find.byTooltip('Buka Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Faheem!'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Layout muat pada ponsel, tablet, desktop, dan teks besar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final size in [
      const Size(320, 640),
      const Size(390, 844),
      const Size(768, 1024),
      const Size(1440, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      await tester.pumpWidget(const HabitTrackerApp());
      await tester.pumpAndSettle();

      for (final label in ['Beranda', 'Kebiasaan', 'Statistik', 'Profil']) {
        await tester.tap(find.byTooltip('Buka $label'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$label pada $size');
      }

      await tester.tap(find.byTooltip('Buka Beranda'));
      await tester.pumpAndSettle();
      // Habit terakhir juga harus dapat dijangkau dengan menggulir halaman.
      await tester.ensureVisible(find.text('Pray on Time'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Daftar habit pada $size');
      final addButton = find.widgetWithText(FilledButton, 'Tambah kebiasaan');
      await tester.ensureVisible(addButton);
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Add Habit pada $size');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Lepaskan aplikasi agar setiap ukuran dimulai dengan state baru.
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('Tanggal, progres harian, dan daftar kosong konsisten', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 8);
    final habits = createDummyHabits(today);

    // Tanggal disuntikkan agar pengujian tidak bergantung pada jam komputer.
    for (final day in [today, DateTime(2026, 12, 9)]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: HomeScreen(
              profile: dummyProfile,
              habits: habits,
              date: day,
              onAddHabit: () {},
              onViewHabits: () {},
            ),
          ),
        ),
      );
      if (day == today) {
        expect(find.text('Selasa, 8 Desember 2026'), findsOneWidget);
        expect(find.text('60%'), findsOneWidget);
        expect(find.text('4 / 8 gelas'), findsOneWidget);
      } else {
        // Catatan kemarin tidak boleh dianggap sebagai progres hari berikutnya.
        expect(find.text('Rabu, 9 Desember 2026'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);
        expect(find.text('0 dari 5 kebiasaan selesai'), findsOneWidget);
        expect(find.text('0 / 8 gelas'), findsOneWidget);
      }
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HomeScreen(
            profile: dummyProfile,
            habits: const [],
            date: today,
            onAddHabit: () {},
            onViewHabits: () {},
          ),
        ),
      ),
    );
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0 dari 0 kebiasaan selesai'), findsOneWidget);
    expect(find.text('Belum ada kebiasaan hari ini'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
````

## `test/habit_management_test.dart`

Alur CRUD, validasi, profil, keyboard, dan riwayat.

````dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app.dart';
import 'package:habit_tracker/data/profile_options.dart';
import 'package:habit_tracker/models/habit_daily_record.dart';
import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/widgets/profile_avatar.dart';

/// Menggulir ke kontrol sebelum mengetuknya agar alur menyerupai pengguna.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Mengisi input yang mungkin berada di luar viewport form.
Future<void> fillField(WidgetTester tester, String key, String value) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

/// Memeriksa perilaku CRUD, validasi, profil, dan perlindungan riwayat.
void main() {
  testWidgets('Tambah, edit, batal hapus, dan hapus sinkron antarhalaman', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Tambah kebiasaan'),
    );

    // Form tidak boleh menyimpan nama kosong.
    await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
    expect(find.text('Nama kebiasaan wajib diisi.'), findsOneWidget);
    await fillField(tester, 'habit-name', '  Jalan pagi  ');
    await fillField(tester, 'habit-unit', '  kilometer  ');

    for (final invalid in ['0', '-1', '1.5', 'abc']) {
      await fillField(tester, 'habit-target', invalid);
      await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
      expect(find.text('Masukkan bilangan bulat 1–999999.'), findsOneWidget);
      expect(find.byKey(const ValueKey('habit-name')), findsOneWidget);
    }
    await fillField(tester, 'habit-target', '3');
    await tapVisible(tester, find.byKey(const ValueKey('habit-category')));
    await tester.tap(find.text('Lifestyle').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('Pilih ikon Rutinitas'));
    await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
    expect(find.text('Jalan pagi'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('3 dari 6 kebiasaan selesai'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Buka Kebiasaan'));
    await tapVisible(tester, find.byKey(const ValueKey('edit-local-1')));
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('habit-name')))
          .controller!
          .text,
      'Jalan pagi',
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const ValueKey('habit-category')),
          )
          .initialValue,
      'Lifestyle',
    );
    expect(
      tester
          .widget<IconButton>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is IconButton &&
                  widget.tooltip == 'Pilih ikon Rutinitas',
            ),
          )
          .isSelected,
      isTrue,
    );
    await fillField(tester, 'habit-name', 'Jalan santai');
    await fillField(tester, 'habit-target', '2');
    await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
    expect(find.text('Jalan santai'), findsOneWidget);
    expect(find.text('Jalan pagi'), findsNothing);
    expect(find.text('0 / 2 kilometer'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Buka Beranda'));
    expect(find.text('Jalan santai'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Buka Kebiasaan'));
    await tapVisible(tester, find.byKey(const ValueKey('delete-local-1')));
    await tapVisible(tester, find.widgetWithText(TextButton, 'Batal'));
    expect(find.text('Jalan santai'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('delete-local-1')));
    await tapVisible(tester, find.byKey(const ValueKey('confirm-delete')));
    expect(find.text('Jalan santai'), findsNothing);
    await tapVisible(tester, find.byTooltip('Buka Beranda'));
    expect(find.text('Jalan santai'), findsNothing);
    expect(find.text('60%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pencarian, filter, dan tambah dari My Habits berfungsi', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tapVisible(tester, find.byTooltip('Buka Kebiasaan'));
    await fillField(tester, 'habit-search', '  READ  ');
    expect(find.text('Read Books'), findsOneWidget);
    expect(find.text('Morning Exercise'), findsNothing);
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Health'));
    expect(find.text('Tidak ada hasil'), findsOneWidget);
    await tapVisible(
      tester,
      find.widgetWithText(OutlinedButton, 'Reset pencarian dan filter'),
    );
    expect(find.text('Morning Exercise'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Education'));
    expect(find.text('Read Books'), findsOneWidget);
    expect(find.text('Drink Water'), findsNothing);

    // Habit Health yang baru harus terlihat setelah filter lama direset.
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Tambah kebiasaan'),
    );
    await fillField(tester, 'habit-name', 'Tidur teratur');
    await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
    expect(find.text('Tidur teratur'), findsOneWidget);
    expect(find.text('Morning Exercise'), findsOneWidget);

    // Mengedit lalu membatalkan tidak boleh mengganti data yang tersimpan.
    await tapVisible(tester, find.byKey(const ValueKey('edit-local-1')));
    await fillField(tester, 'habit-name', 'Tidak disimpan');
    await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Batal'));
    expect(find.text('Tidur teratur'), findsOneWidget);
    expect(find.text('Tidak disimpan'), findsNothing);
    await tapVisible(tester, find.byTooltip('Buka Beranda'));
    expect(find.text('Tidur teratur'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Profil, avatar, dan visibilitas tersinkron tanpa mengubah progres',
    (tester) async {
      await tester.pumpWidget(const HabitTrackerApp());
      await tapVisible(tester, find.byTooltip('Buka Profil'));
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Edit profil'),
      );
      await fillField(tester, 'profile-name', ' ');
      await fillField(tester, 'profile-email', 'bukan-email');
      await tapVisible(tester, find.byKey(const ValueKey('save-profile')));
      expect(find.text('Nama wajib diisi.'), findsOneWidget);
      expect(find.text('Format email tidak valid.'), findsOneWidget);

      await fillField(tester, 'profile-name', '  Alya  ');
      await fillField(tester, 'profile-email', 'alya@habit.example');
      await tapVisible(tester, find.byTooltip('Pilih avatar 2'));
      await tapVisible(tester, find.byKey(const ValueKey('save-profile')));
      expect(find.text('Alya'), findsOneWidget);
      expect(
        tester.widget<ProfileAvatar>(find.byType(ProfileAvatar)).asset,
        profileAvatarAssets[1],
      );
      await tapVisible(tester, find.byKey(const ValueKey('show-completed')));
      await tapVisible(tester, find.byTooltip('Buka Beranda'));
      expect(find.text('Halo, Alya!'), findsOneWidget);
      expect(find.text('Read Books'), findsNothing);
      expect(find.text('Drink Water'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('3 dari 5 kebiasaan selesai'), findsOneWidget);

      // Pengaturan Dashboard tidak memfilter halaman manajemen.
      await tapVisible(tester, find.byTooltip('Buka Kebiasaan'));
      expect(find.text('Read Books'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Buka Profil'));
      await tapVisible(tester, find.byKey(const ValueKey('show-completed')));
      await tapVisible(tester, find.byTooltip('Buka Beranda'));
      expect(find.text('Read Books'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Form dan dialog tetap terjangkau pada layar kecil dengan keyboard',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const HabitTrackerApp());
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Tambah kebiasaan'),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await fillField(tester, 'habit-name', 'Kebiasaan layar kecil');
      await fillField(tester, 'habit-unit', '');
      await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
      expect(find.text('Satuan wajib diisi.'), findsOneWidget);
      await fillField(tester, 'habit-unit', 'kali');
      await tapVisible(tester, find.byKey(const ValueKey('save-habit')));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byTooltip('Buka Profil'));
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Edit profil'),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await fillField(tester, 'profile-name', 'Nama layar kecil');
      await tapVisible(tester, find.byKey(const ValueKey('save-profile')));
      expect(find.text('Nama layar kecil'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'Edit mempertahankan identitas dan riwayat, serta membatasi progres hari ini',
    () {
      final today = DateTime(2026, 12, 8);
      final yesterday = DateTime(2026, 12, 7);
      final habit = HabitModel(
        id: 'water-history',
        name: 'Minum air',
        category: 'Health',
        iconKey: 'water',
        dailyTarget: 8,
        unit: 'gelas',
        createdAt: yesterday,
        dailyRecords: {
          '2026-12-07': HabitDailyRecord(
            date: yesterday,
            progress: 8,
            target: 8,
          ),
          '2026-12-08': HabitDailyRecord(date: today, progress: 4, target: 8),
        },
      );
      final edited = habit.updateDetails(
        name: 'Minum cukup air',
        category: 'Lifestyle',
        iconKey: 'water',
        dailyTarget: 2,
        unit: 'gelas',
        date: today,
      );
      expect(edited.id, habit.id);
      expect(edited.createdAt, yesterday);
      expect(edited.targetOn(yesterday), 8);
      expect(edited.progressOn(yesterday), 8);
      expect(edited.targetOn(today), 2);
      expect(edited.progressOn(today), 2);
      expect(edited.isCompletedOn(today), isTrue);
      expect(habit.progressOn(today), 4);
      expect(habit.targetOn(today), 8);
    },
  );
}
````

## `assets/images/avatars/README.md`

Asal aset dan cara membuat ulang avatar.

````markdown
# Avatar lokal

Tiga avatar ilustrasi lokal dibuat khusus untuk project ini.
Pilih avatar pada Profil > Edit profil. Gambar ini bukan foto orang nyata.

Untuk menghasilkan ulang PNG tanpa dependensi tambahan:

```powershell
python tool/generate_avatars.py
```

Aset terdaftar pada `pubspec.yaml` dan tidak diunduh saat aplikasi berjalan.
````

## `tool/generate_avatars.py`

Generator PNG lokal tanpa dependensi tambahan.

````python
"""Membuat tiga avatar ilustrasi PNG lokal menggunakan standard library Python."""

from pathlib import Path
import struct
import zlib


def make_avatar(background, shirt, skin, hair):
    """Menggambar potret sederhana dalam buffer RGB berukuran 160 x 160."""
    size = 160
    pixels = bytearray(bytes(background) * size * size)

    def ellipse(cx, cy, rx, ry, color):
        """Mengisi elips; batas koordinat dipotong sesuai ukuran kanvas."""
        for y in range(max(0, cy - ry), min(size, cy + ry + 1)):
            for x in range(max(0, cx - rx), min(size, cx + rx + 1)):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                    start = (y * size + x) * 3
                    pixels[start:start + 3] = bytes(color)

    ellipse(80, 161, 65, 54, shirt)
    ellipse(80, 110, 16, 24, skin)
    ellipse(80, 64, 37, 43, hair)
    ellipse(47, 75, 7, 11, skin)
    ellipse(113, 75, 7, 11, skin)
    ellipse(80, 77, 30, 37, skin)
    ellipse(69, 45, 29, 15, hair)
    ellipse(102, 51, 12, 19, hair)
    ellipse(68, 76, 3, 4, hair)
    ellipse(91, 76, 3, 4, hair)
    ellipse(80, 95, 9, 4, (139, 65, 58))
    ellipse(80, 93, 9, 3, skin)

    def chunk(kind, data):
        """Menyusun chunk PNG dengan checksum CRC yang benar."""
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(
            ">I", zlib.crc32(body) & 0xFFFFFFFF
        )

    rows = b"".join(
        b"\x00" + pixels[y * size * 3:(y + 1) * size * 3]
        for y in range(size)
    )
    header = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", header)
        + chunk(b"IDAT", zlib.compress(rows))
        + chunk(b"IEND", b"")
    )


def main():
    """Menulis aset ke folder project, bukan direktori kerja pemanggil."""
    directory = Path(__file__).resolve().parents[1] / "assets/images/avatars"
    directory.mkdir(parents=True, exist_ok=True)
    palettes = {
        "purple": ((237, 233, 254), (124, 58, 237), (224, 167, 125), (44, 33, 42)),
        "green": ((220, 252, 231), (22, 101, 52), (141, 88, 62), (35, 29, 30)),
        "blue": ((219, 234, 254), (29, 78, 216), (247, 207, 166), (98, 62, 40)),
    }
    for name, colors in palettes.items():
        path = directory / f"avatar_{name}.png"
        path.write_bytes(make_avatar(*colors))
        print(path.relative_to(directory.parent.parent.parent))


if __name__ == "__main__":
    main()
````

## `tool/export_phase_4.py`

Generator dokumentasi kode lengkap fase ini.

````python
"""Mengekspor kode lengkap dan panduan Fase 4 dari file project yang aktual."""

from pathlib import Path


SOURCES = [
    ("pubspec.yaml", "Registrasi aset avatar lokal."),
    ("lib/models/habit_form_data.dart", "Hasil form sebelum memperoleh ID dan riwayat."),
    ("lib/models/habit_model.dart", "Edit detail dengan ID dan riwayat yang terjaga."),
    ("lib/utils/form_validators.dart", "Validasi teks wajib, target, dan email."),
    ("lib/data/habit_options.dart", "Ikon, label ikon, dan kategori form."),
    ("lib/data/profile_options.dart", "Daftar aset avatar lokal."),
    ("lib/data/dummy_profile.dart", "Profil awal dengan avatar bawaan."),
    ("lib/widgets/habit_icon_picker.dart", "Pemilih ikon responsif."),
    ("lib/widgets/habit_card.dart", "Aksi edit dan hapus pada kartu manajemen."),
    ("lib/widgets/profile_avatar.dart", "Tampilan avatar yang dapat digunakan ulang."),
    ("lib/widgets/profile_editor_dialog.dart", "Dialog edit profil dengan validasi."),
    ("lib/screens/add_habit_screen.dart", "Form StatefulWidget untuk tambah dan edit."),
    ("lib/screens/habits_screen.dart", "Daftar, pencarian, filter, dan aksi manajemen."),
    ("lib/screens/profile_screen.dart", "Profil, avatar, dan pengaturan visibilitas."),
    ("lib/screens/home_screen.dart", "Filter tampilan tanpa mengubah perhitungan progres."),
    ("lib/screens/app_shell.dart", "Satu sumber data serta callback CRUD dan profil."),
    ("test/widget_test.dart", "Regresi navigasi, responsivitas, tanggal, dan daftar kosong."),
    ("test/habit_management_test.dart", "Alur CRUD, validasi, profil, keyboard, dan riwayat."),
    ("assets/images/avatars/README.md", "Asal aset dan cara membuat ulang avatar."),
    ("tool/generate_avatars.py", "Generator PNG lokal tanpa dependensi tambahan."),
    ("tool/export_phase_4.py", "Generator dokumentasi kode lengkap fase ini."),
]

GUIDE = """# Fase 4 — Manajemen Habit

Implementasi menggunakan Flutter 3.44.6, Dart 3.12.2, Material 3,
StatefulWidget, setState, dan data lokal dalam memori.

## Fitur yang selesai

- Menambah kebiasaan dari Dashboard maupun My Habits.
- Mengedit nama, kategori, ikon, target, dan satuan.
- Menghapus kebiasaan setelah dialog konfirmasi.
- Mencari nama tanpa membedakan huruf besar/kecil dan memfilter kategori.
- Memperbarui Dashboard dan My Habits dari satu sumber data.
- Mengedit nama, email, dan avatar profil lokal.
- Mengatur visibilitas kebiasaan selesai pada Dashboard.
- Menampilkan feedback penyimpanan dan penghapusan melalui SnackBar.

## Cara kerja dan alasan perubahan

1. `AppShell` memiliki daftar habit, profil, dan pengaturan. Semua mutasi
   terjadi di dalam `setState`, sehingga halaman membaca nilai yang sama.
2. Add Habit sekarang adalah `StatefulWidget`. Controller, kategori,
   dan ikon merupakan draft lokal. Tombol Batal atau kembali tidak menyimpan.
3. Form mengembalikan `HabitFormData` melalui `Navigator.pop`.
   AppShell memberi ID unik selama sesi untuk habit baru, atau memperbarui
   habit lama berdasarkan ID. Nama yang sama diperbolehkan.
4. `HabitModel.updateDetails` mempertahankan ID dan tanggal mulai.
   Map riwayat disalin; target hari sebelumnya tetap utuh.
   Progres hari ini dibatasi ke target baru bila target diturunkan.
5. Hapus membuang habit beserta riwayatnya setelah konfirmasi.
6. Pencarian dan filter hanya mengubah tampilan My Habits. Setelah tambah
   berhasil dari My Habits, filter direset agar habit baru langsung terlihat.
7. Pengaturan profil menyembunyikan kartu yang selesai di Dashboard saja.
   Ringkasan tetap memakai semua habit; My Habits tetap menampilkan semuanya.
8. Avatar merupakan ilustrasi PNG lokal buatan project, bukan foto orang nyata.
   Seluruh aset dibundel, tanpa permintaan gambar ke internet.

## Validasi

- Nama dan satuan tidak boleh kosong atau hanya berupa spasi.
- Nama maksimal 60 karakter; satuan maksimal 20 karakter.
- Target berupa bilangan bulat 1 sampai 999999.
- Kategori dan ikon mempunyai pilihan awal yang valid dan dapat diganti.
- Email profil diperiksa format dasarnya tanpa autentikasi.
- Input teks di-trim sebelum disimpan.
- Form menggulir ke field bermasalah saat penyimpanan ditolak.

## Menjalankan aplikasi

Jalankan dari folder project:

```powershell
flutter pub get
flutter run -d chrome
```

Pada sesi Flutter yang masih menjalankan fase sebelumnya, lakukan hot restart
agar perubahan state awal dan aset dimuat.

Build web dengan resource renderer lokal:

```powershell
flutter build web --no-web-resources-cdn
python -m http.server 5081 --bind 127.0.0.1 --directory build/web
```

Buka http://127.0.0.1:5081/ setelah server dijalankan.
Server ini hanya menyajikan file aplikasi untuk preview di browser.

## Pengujian manual

1. Dari Beranda, tekan Tambah kebiasaan.
2. Coba simpan nama kosong atau target 0; periksa pesan validasi.
3. Isi nama, pilih kategori dan ikon, isi target dan satuan, lalu simpan.
4. Pastikan habit muncul pada Beranda dan My Habits.
5. Cari nama tersebut, ubah filter kategori, lalu reset pencarian.
6. Tekan Edit, ubah nama dan target, lalu simpan; periksa kedua halaman.
7. Buka Edit lagi, ubah input, lalu Batal; data tersimpan harus tetap sama.
8. Tekan Hapus, pilih Batal, lalu ulangi dan konfirmasikan Hapus.
9. Pada Profil, ubah nama, email, dan avatar. Periksa sapaan di Beranda.
10. Matikan tampilan habit selesai; kartu selesai hilang, progres tetap sama.

## Pemeriksaan otomatis

```powershell
flutter analyze
flutter test
```

Pengujian mencakup navigasi, CRUD, pembatalan, validasi input, pencarian/filter,
profil/avatar, sinkronisasi pengaturan, tanggal, kondisi kosong, riwayat target,
serta layout 320–1440 piksel dan skala teks 160%.
Form dan dialog juga diuji pada viewport kecil dengan simulasi keyboard terbuka.

## Batas fase

Perubahan disimpan selama aplikasi berjalan dan kembali ke dummy data ketika
aplikasi dimulai ulang. Kontrol pencatatan progres interaktif dibuat pada Fase 5.
Statistics masih menjadi kerangka untuk implementasi Fase 6.

## Checklist

- [x] Tambah habit dari kedua halaman.
- [x] Edit detail dan target.
- [x] Hapus dengan konfirmasi.
- [x] Pilihan kategori dan ikon.
- [x] Validasi input.
- [x] Sinkronisasi melalui setState.
- [x] Pencarian, filter, dan kondisi tanpa hasil.
- [x] Edit profil dan avatar lokal.
- [x] Pengaturan visibilitas Dashboard.
- [x] Komentar bahasa Indonesia pada fungsi dan logika penting.

## Daftar file dibuat atau diubah

"""


def main():
    """Membaca sumber aktual lalu menulis dokumentasi lengkap yang dapat dibuka."""
    root = Path(__file__).resolve().parents[1]
    fence = "`" * 4
    parts = [GUIDE, "| File | Fungsi |\n|---|---|\n"]
    for name, description in SOURCES:
        parts.append(f"| `{name}` | {description} |\n")
    parts.append("\nAset PNG baru:\n\n")
    for color in ("purple", "green", "blue"):
        name = f"assets/images/avatars/avatar_{color}.png"
        parts.append(f"- [{name}](../{name})\n")
    parts.append(
        "\nDokumen ini dihasilkan oleh `python tool/export_phase_4.py`.\n"
        "Bagian berikut memuat isi lengkap setiap file sumber yang terdaftar.\n"
    )
    languages = {".dart": "dart", ".yaml": "yaml", ".py": "python", ".md": "markdown"}
    for name, description in SOURCES:
        path = root / name
        language = languages.get(path.suffix, "text")
        content = path.read_text(encoding="utf-8").rstrip()
        parts.append(
            f"\n## `{name}`\n\n{description}\n\n"
            f"{fence}{language}\n{content}\n{fence}\n"
        )
    destination = root / "docs/fase_4.md"
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text("".join(parts), encoding="utf-8")
    print(f"{destination}: {len(SOURCES)} file sumber lengkap dan 3 aset PNG.")


if __name__ == "__main__":
    main()
````
