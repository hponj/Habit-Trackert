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
