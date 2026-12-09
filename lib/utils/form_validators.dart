/// Menolak teks kosong, termasuk teks yang hanya berisi spasi.
String? validateRequired(String? value, String label) {
  return value == null || value.trim().isEmpty ? '$label wajib diisi.' : null;
}

/// Menerima target bilangan bulat positif sesuai kapasitas field enam digit.
String? validateDailyTarget(String? value) {
  final target = int.tryParse(value?.trim() ?? '');
  if (target == null || target < 1 || target > 999999) {
    return 'Masukkan bilangan bulat 1–999999.';
  }
  return null;
}

/// Memeriksa format dasar email lokal, tanpa autentikasi atau akses jaringan.
String? validateEmail(String? value) {
  final requiredError = validateRequired(value, 'Email');
  if (requiredError != null) return requiredError;
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value!.trim())) {
    return 'Format email tidak valid.';
  }
  return null;
}
