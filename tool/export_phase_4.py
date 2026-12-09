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
