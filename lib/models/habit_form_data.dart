/// Hasil form yang belum memiliki ID atau riwayat; AppShell mengelolanya.
class HabitFormData {
  const HabitFormData({
    required this.name,
    required this.category,
    required this.iconKey,
    required this.dailyTarget,
    required this.unit,
  });

  final String name;
  final String category;
  final String iconKey;
  final int dailyTarget;
  final String unit;
}
