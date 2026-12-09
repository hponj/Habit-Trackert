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
