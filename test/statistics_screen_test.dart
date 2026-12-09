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
