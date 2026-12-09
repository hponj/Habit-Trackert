import 'package:flutter/material.dart';

import '../models/user_profile_model.dart';
import '../widgets/page_content.dart';
import '../widgets/profile_avatar.dart';

/// Profil lokal dan pengaturan tampilan yang dimiliki bersama oleh AppShell.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onEditProfile,
    required this.showCompletedHabits,
    required this.onShowCompletedChanged,
  });

  final UserProfileModel profile;
  final VoidCallback onEditProfile;
  final bool showCompletedHabits;
  final ValueChanged<bool> onShowCompletedChanged;

  /// Membuka dialog informasi lokal; tidak memerlukan layanan eksternal.
  void _showAppInfo(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Habit Tracker',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(
        Icons.task_alt_rounded,
        size: 40,
        color: Theme.of(context).colorScheme.primary,
      ),
      children: const [
        Text(
          'Aplikasi untuk membangun kebiasaan positif dan memantau '
          'konsistensi harian. Dibuat dengan Flutter dan Material 3.',
        ),
        SizedBox(height: 12),
        Text(
          'Data demo bersifat lokal dan kembali ke awal saat aplikasi dibuka ulang.',
        ),
      ],
    );
  }

  /// Menyusun profil secara vertikal agar tetap muat pada layar kecil.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PageContent(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  ProfileAvatar(asset: profile.avatarAsset),
                  const SizedBox(height: 16),
                  Text(profile.name, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(profile.email, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  const Text('Profil lokal', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onEditProfile,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit profil'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: SwitchListTile(
            key: const ValueKey('show-completed'),
            value: showCompletedHabits,
            onChanged: onShowCompletedChanged,
            title: const Text('Tampilkan kebiasaan selesai di Dashboard'),
            subtitle: const Text(
              'Ringkasan progres tetap menghitung semua kebiasaan.',
            ),
            contentPadding: const EdgeInsets.all(20),
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _showAppInfo(context),
          icon: const Icon(Icons.info_outline_rounded),
          label: const Text('Tentang aplikasi'),
        ),
      ],
    );
  }
}
