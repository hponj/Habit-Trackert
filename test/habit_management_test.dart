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
