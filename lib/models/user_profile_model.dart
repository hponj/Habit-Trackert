/// Identitas lokal; tidak digunakan untuk autentikasi.
class UserProfileModel {
  const UserProfileModel({
    required this.name,
    required this.email,
    this.avatarAsset,
  });

  final String name;
  final String email;
  final String? avatarAsset;
}
