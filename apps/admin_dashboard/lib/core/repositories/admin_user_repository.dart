import '../models/admin_user_record.dart';

/// Firebase-ready repository contract for citizen and municipal staff directory.
abstract interface class AdminUserRepository {
  List<AdminUserRecord> get currentUsers;

  Stream<List<AdminUserRecord>> watchUsers();

  Future<AdminUserRecord?> getUserById(String uid);

  Future<AdminUserRecord> upsertUser(AdminUserRecord user);

  Future<AdminUserRecord> updateUserStatus({
    required String uid,
    required AdminUserStatus status,
  });

  void dispose();
}
