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
