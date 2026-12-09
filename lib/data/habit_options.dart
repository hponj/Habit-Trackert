import 'package:flutter/material.dart';

/// Ikon konstan mendukung optimasi font Flutter pada build release.
const habitIcons = <String, IconData>{
  'exercise': Icons.fitness_center_rounded,
  'book': Icons.menu_book_rounded,
  'code': Icons.code_rounded,
  'water': Icons.water_drop_outlined,
  'prayer': Icons.mosque_outlined,
  'lifestyle': Icons.self_improvement_rounded,
};

/// Label pemilih ikon untuk tooltip, pembaca layar, dan tampilan form.
const habitIconLabels = <String, String>{
  'exercise': 'Olahraga',
  'book': 'Buku',
  'code': 'Kode',
  'water': 'Air',
  'prayer': 'Ibadah',
  'lifestyle': 'Rutinitas',
};

/// Aksen kategori menggunakan warna gelap agar label tetap mudah dibaca.
const categoryColors = <String, Color>{
  'Health': Color(0xFF166534),
  'Education': Color(0xFF1D4ED8),
  'Productivity': Color(0xFF7C3AED),
  'Spiritual': Color(0xFF0F766E),
  'Lifestyle': Color(0xFF9D174D),
};

/// Memberikan ikon cadangan bila key belum terdaftar.
IconData iconForHabit(String key) {
  return habitIcons[key] ?? Icons.task_alt_rounded;
}

/// Memberikan warna cadangan untuk kategori yang belum terdaftar.
Color colorForCategory(String category) {
  return categoryColors[category] ?? const Color(0xFF475569);
}
