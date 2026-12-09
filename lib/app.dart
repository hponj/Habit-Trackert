import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

/// Akar aplikasi yang menyediakan tema untuk seluruh halaman.
class HabitTrackerApp extends StatelessWidget {
  const HabitTrackerApp({super.key});

  /// Menghubungkan konfigurasi Material 3 dengan navigasi utama.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppShell(),
    );
  }
}
