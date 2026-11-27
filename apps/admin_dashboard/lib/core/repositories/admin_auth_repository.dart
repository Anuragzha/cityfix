import 'package:cityfix_design_system/cityfix_design_system.dart';

/// Firebase-ready authentication repository contract for municipal administrators.
abstract interface class AdminAuthRepository {
  AdminProfile? get currentAdmin;

  Stream<AdminProfile?> watchAuthState();

  Future<AdminProfile> signIn({
    required String email,
    required String password,
    String? displayName,
    String role = 'Admin',
    String? municipalityName,
    String? departmentName,
  });

  Future<void> signOut();

  Future<AdminProfile> updateProfile(AdminProfile profile);

  void dispose();
}
