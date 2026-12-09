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
