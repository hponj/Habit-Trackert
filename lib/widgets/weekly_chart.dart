import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/daily_habit_summary.dart';
import '../utils/date_helpers.dart';

/// Grafik tujuh tanggal dengan pilihan batang, keyboard, dan detail harian.
class WeeklyChart extends StatefulWidget {
  const WeeklyChart({super.key, required this.days}) : assert(days.length == 7);

  final List<DailyHabitSummary> days;

  /// Pilihan tanggal adalah state UI lokal, bukan salinan data statistik.
  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  final _scrollController = ScrollController();
  DateTime? _selectedDate;

  /// Membuka grafik pada ujung terbaru ketika layar perlu gulir horizontal.
  @override
  void initState() {
    super.initState();
    _revealToday();
  }

  /// Mengikuti hari baru jika memilih hari ini atau tanggal lama keluar periode.
  @override
  void didUpdateWidget(covariant WeeklyChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.days.last.date == widget.days.last.date) return;
    final selectionExists = widget.days.any((day) => day.date == _selectedDate);
    if (_selectedDate == null ||
        _selectedDate == oldWidget.days.last.date ||
        !selectionExists) {
      _selectedDate = null;
      _revealToday();
    }
  }

  /// Melepaskan controller ketika grafik tidak digunakan.
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Menunggu layout agar posisi scroll maksimum sudah tersedia.
  void _revealToday() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  /// Memilih tanggal; detail selalu dibaca dari data terbaru milik widget.
  void _selectDate(DateTime date) {
    setState(() => _selectedDate = date);
  }

  /// Menyusun grafik tanpa package eksternal, dengan target sentuh minimal 56.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = widget.days.firstWhere(
      (day) => day.date == _selectedDate,
      orElse: () => widget.days.last,
    );
    final completed = widget.days.fold(
      0,
      (sum, day) => sum + day.completedCount,
    );
    final total = widget.days.fold(0, (sum, day) => sum + day.totalCount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Progres 7 hari', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '${formatIndonesianDate(widget.days.first.date)} — '
              '${formatIndonesianDate(widget.days.last.date)}',
            ),
            const SizedBox(height: 8),
            Text('$completed penyelesaian dari $total target harian.'),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                // Teks besar memperlebar batang, bukan diperkecil atau dipotong.
                final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
                final barWidth = math.max(
                  56.0 * math.max(1.0, scale),
                  (constraints.maxWidth - 48) / 7,
                );
                final chartWidth = barWidth * 7 + 48;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SizedBox(
                          width: chartWidth,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final day in widget.days)
                                SizedBox(
                                  width: barWidth,
                                  child: _buildBar(
                                    day,
                                    selected.date == day.date,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (chartWidth > constraints.maxWidth + 1) ...[
                      const SizedBox(height: 8),
                      const Text('Geser grafik untuk melihat semua tanggal.'),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            const Text('Pilih batang untuk melihat detail harian.'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatIndonesianDate(selected.date),
                    key: const ValueKey('weekly-selected-date'),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selected.totalCount == 0
                        ? 'Belum ada kebiasaan pada tanggal ini.'
                        : '${selected.completedCount} dari ${selected.totalCount} '
                              'kebiasaan selesai · ${selected.percentage}%',
                    key: const ValueKey('weekly-selected-summary'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Setiap batang dapat diketuk atau diaktifkan dengan keyboard melalui InkWell.
  Widget _buildBar(DailyHabitSummary day, bool selected) {
    final theme = Theme.of(context);
    const weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final description = day.totalCount == 0
        ? 'Belum ada kebiasaan'
        : '${day.completedCount} dari ${day.totalCount} selesai, ${day.percentage}%';
    return Semantics(
      button: true,
      selected: selected,
      label: '${formatIndonesianDate(day.date)}. $description',
      onTap: () => _selectDate(day.date),
      excludeSemantics: true,
      child: Material(
        color: selected ? theme.scaffoldBackgroundColor : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: ValueKey('weekly-${dateKey(day.date)}'),
          onTap: () => _selectDate(day.date),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Column(
              children: [
                Text(
                  day.totalCount == 0 ? '—' : '${day.percentage}%',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 148,
                  width: 32,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 250),
                        height: 148 * day.fraction,
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.secondary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  weekdays[day.date.weekday - 1],
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${day.date.day}/${day.date.month}',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
