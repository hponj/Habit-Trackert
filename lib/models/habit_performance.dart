import 'habit_model.dart';

/// Pencapaian satu habit selama periode tujuh hari yang sedang ditampilkan.
class HabitPerformance {
  const HabitPerformance({
    required this.habit,
    required this.completedDays,
    required this.eligibleDays,
  }) : assert(eligibleDays > 0),
       assert(completedDays >= 0 && completedDays <= eligibleDays);

  final HabitModel habit;
  final int completedDays;
  final int eligibleDays;

  /// Persentase dibulatkan untuk UI; pemeringkatan memakai rasio yang tepat.
  int get percentage => (completedDays / eligibleDays * 100).round();
}
