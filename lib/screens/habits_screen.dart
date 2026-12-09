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
