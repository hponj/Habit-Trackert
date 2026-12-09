import '../models/user_profile_model.dart';
import 'profile_options.dart';

/// Profil awal untuk kerangka halaman; hanya tersimpan selama sesi.
const dummyProfile = UserProfileModel(
  name: 'Faheem',
  email: 'faheem@habit.example',
  avatarAsset: defaultProfileAvatar,
);
