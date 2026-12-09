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
