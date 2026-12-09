/// Perintah eksplisit membuat klik selesai berulang tetap aman dan idempoten.
enum HabitTrackingAction { increment, decrement, complete, reset }

/// Tanggal tampilan ikut dikirim agar klik lama tidak diterapkan ke hari baru.
typedef HabitTrackingCallback =
    void Function(
      String habitId,
      DateTime displayedDate,
      HabitTrackingAction action,
    );
