import 'package:flutter/material.dart';

import '../data/habit_options.dart';
import '../models/habit_form_data.dart';
import '../models/habit_model.dart';
import '../utils/form_validators.dart';
import '../widgets/habit_icon_picker.dart';
import '../widgets/page_content.dart';

/// Satu form untuk tambah dan edit; data bersama baru berubah setelah Simpan.
class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key, this.initialHabit});

  final HabitModel? initialHabit;

  /// Menyediakan state lokal bagi input dan pilihan ikon.
  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _unitController;
  late String _category;
  late String _iconKey;
  bool _saving = false;

  /// Mengisi form dengan data lama saat edit, atau nilai awal saat tambah.
  @override
  void initState() {
    super.initState();
    final habit = widget.initialHabit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _targetController = TextEditingController(
      text: habit?.dailyTarget.toString() ?? '1',
    );
    _unitController = TextEditingController(text: habit?.unit ?? 'kali');
    _category = habit?.category ?? 'Health';
    _iconKey = habit?.iconKey ?? 'exercise';
  }

  /// Melepaskan controller ketika form ditutup.
  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  /// Memvalidasi lalu mengembalikan hasil; ID dan riwayat ditangani AppShell.
  void _save() {
    if (_saving) return;
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      // Bawa field yang salah ke layar, termasuk ketika keyboard terbuka.
      Scrollable.ensureVisible(
        errors.first.context,
        duration: const Duration(milliseconds: 200),
      );
      return;
    }
    setState(() => _saving = true);
    Navigator.of(context).pop(
      HabitFormData(
        name: _nameController.text.trim(),
        category: _category,
        iconKey: _iconKey,
        dailyTarget: int.parse(_targetController.text.trim()),
        unit: _unitController.text.trim(),
      ),
    );
  }

  /// Membatalkan form tanpa mengirim hasil atau mengubah data aplikasi.
  void _cancel() {
    Navigator.of(context).pop();
  }

  /// Menyusun form yang bisa digulir dan aman saat keyboard muncul.
  @override
  Widget build(BuildContext context) {
    final editing = widget.initialHabit != null;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _cancel),
        title: Text(editing ? 'Edit kebiasaan' : 'Tambah kebiasaan'),
      ),
      body: SafeArea(
        child: PageContent(
          children: [
            Text(
              editing ? 'Sesuaikan rutinitasmu' : 'Mulai kebiasaan baru',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              editing
                  ? 'Perubahan target berlaku hari ini dan seterusnya. '
                        'Riwayat hari sebelumnya tetap tersimpan.'
                  : 'Pilih kegiatan dan target yang ingin kamu jalankan setiap hari.',
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const ValueKey('habit-name'),
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama kebiasaan',
                      hintText: 'Contoh: Jalan pagi',
                    ),
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        validateRequired(value, 'Nama kebiasaan'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('habit-category'),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: [
                      for (final category in categoryColors.keys)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                    validator: (value) => validateRequired(value, 'Kategori'),
                  ),
                  const SizedBox(height: 24),
                  Text('Pilih ikon', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  HabitIconPicker(
                    selectedKey: _iconKey,
                    onChanged: (value) => setState(() => _iconKey = value),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const ValueKey('habit-target'),
                    controller: _targetController,
                    decoration: const InputDecoration(
                      labelText: 'Target harian',
                    ),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    maxLength: 6,
                    validator: validateDailyTarget,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('habit-unit'),
                    controller: _unitController,
                    decoration: const InputDecoration(
                      labelText: 'Satuan',
                      hintText: 'Contoh: menit, halaman, gelas, kali',
                    ),
                    maxLength: 20,
                    textInputAction: TextInputAction.done,
                    validator: (value) => validateRequired(value, 'Satuan'),
                    onFieldSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    key: const ValueKey('save-habit'),
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      editing ? 'Simpan perubahan' : 'Simpan kebiasaan',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _cancel,
                    child: const Text('Batal'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
