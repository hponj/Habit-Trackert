import 'package:flutter/material.dart';

import '../data/profile_options.dart';
import '../models/user_profile_model.dart';
import '../utils/form_validators.dart';
import 'profile_avatar.dart';

/// Form profil dengan salinan input lokal sehingga Batal tidak mengubah data.
class ProfileEditorDialog extends StatefulWidget {
  const ProfileEditorDialog({super.key, required this.profile});

  final UserProfileModel profile;

  /// Menyiapkan state input nama, email, dan avatar.
  @override
  State<ProfileEditorDialog> createState() => _ProfileEditorDialogState();
}

class _ProfileEditorDialogState extends State<ProfileEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late String _avatarAsset;
  bool _saving = false;

  /// Mengisi draft profil dari nilai yang sedang aktif.
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _emailController = TextEditingController(text: widget.profile.email);
    _avatarAsset = widget.profile.avatarAsset ?? profileAvatarAssets.first;
  }

  /// Melepaskan controller ketika dialog ditutup.
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  /// Mengembalikan profil tervalidasi satu kali kepada AppShell.
  void _save() {
    if (_saving) return;
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      Scrollable.ensureVisible(
        errors.first.context,
        duration: const Duration(milliseconds: 200),
      );
      return;
    }
    setState(() => _saving = true);
    Navigator.of(context).pop(
      UserProfileModel(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        avatarAsset: _avatarAsset,
      ),
    );
  }

  /// Dialog dapat digulir agar input tetap terjangkau saat keyboard muncul.
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Edit profil'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const ValueKey('profile-name'),
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama'),
                maxLength: 60,
                textInputAction: TextInputAction.next,
                validator: (value) => validateRequired(value, 'Nama'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('profile-email'),
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                maxLength: 254,
                textInputAction: TextInputAction.done,
                validator: validateEmail,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 20),
              const Text('Pilih avatar'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (
                    var index = 0;
                    index < profileAvatarAssets.length;
                    index++
                  )
                    IconButton.filledTonal(
                      tooltip: 'Pilih avatar ${index + 1}',
                      isSelected: _avatarAsset == profileAvatarAssets[index],
                      style: IconButton.styleFrom(
                        minimumSize: const Size(64, 64),
                        side: BorderSide(
                          color: _avatarAsset == profileAvatarAssets[index]
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      onPressed: () => setState(
                        () => _avatarAsset = profileAvatarAssets[index],
                      ),
                      icon: ProfileAvatar(
                        asset: profileAvatarAssets[index],
                        radius: 24,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const ValueKey('save-profile'),
          onPressed: _saving ? null : _save,
          child: const Text('Simpan profil'),
        ),
      ],
    );
  }
}
