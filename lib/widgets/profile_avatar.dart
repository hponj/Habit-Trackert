import 'package:flutter/material.dart';

/// Avatar lokal yang digunakan kembali di profil dan pemilih avatar.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.asset, this.radius = 36});

  final String? asset;
  final double radius;

  /// Menampilkan aset dengan potongan lingkaran atau ikon untuk profil kosong.
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: asset == null
          ? Icon(Icons.person_outline_rounded, size: radius)
          : ClipOval(
              child: Image.asset(
                asset!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                semanticLabel: 'Avatar profil',
              ),
            ),
    );
  }
}
