import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Empat tujuan utama dengan tampilan bottom navigation Material 3.
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// Mengirim pilihan pengguna kepada AppShell sebagai pemilik state.
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primary),
            label: 'Beranda',
            tooltip: 'Buka Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(
              Icons.checklist_rounded,
              color: AppTheme.primary,
            ),
            label: 'Kebiasaan',
            tooltip: 'Buka Kebiasaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(
              Icons.bar_chart_rounded,
              color: AppTheme.primary,
            ),
            label: 'Statistik',
            tooltip: 'Buka Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppTheme.primary),
            label: 'Profil',
            tooltip: 'Buka Profil',
          ),
        ],
      ),
    );
  }
}
