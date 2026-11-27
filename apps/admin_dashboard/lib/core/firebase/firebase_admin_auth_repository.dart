import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../repositories/admin_auth_repository.dart';

/// Live Firebase Authentication + Firestore staff profile adapter for [AdminAuthRepository].
class FirebaseAdminAuthRepository implements AdminAuthRepository {
  FirebaseAdminAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance {
    final user = _auth.currentUser;
    if (user != null) {
      unawaited(_hydrateAdminFromUser(user));
    }
    _authSub = _auth.authStateChanges().listen((user) {
      if (user == null) {
        _currentAdmin = null;
        if (!_controller.isClosed) _controller.add(null);
      } else {
        unawaited(_hydrateAdminFromUser(user));
      }
    });
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final StreamController<AdminProfile?> _controller =
      StreamController<AdminProfile?>.broadcast();
  StreamSubscription<User?>? _authSub;

  AdminProfile? _currentAdmin;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  AdminProfile? get currentAdmin => _currentAdmin;

  @override
  Stream<AdminProfile?> watchAuthState() => _controller.stream;

  Future<void> _hydrateAdminFromUser(User user) async {
    try {
      final snap = await _users.doc(user.uid).get();
      final data = snap.data();
      if (data == null) return;
      final role = (data['role'] as String?)?.toLowerCase() ?? 'citizen';
      if (role == 'citizen') {
        return;
      }
      final profile = AdminProfile(
        uid: user.uid,
        displayName:
            (data['displayName'] as String?) ??
            user.displayName ??
            _deriveNameFromEmail(user.email ?? 'admin@cityfix.in'),
        role: _titleCase(role),
        email: (data['email'] as String?) ?? user.email,
        departmentId: data['departmentId'] as String?,
        departmentName:
            (data['departmentName'] as String?) ?? 'Urban Operations Command',
        municipalityName:
            (data['municipalityName'] as String?) ?? 'All India Command',
        avatarUrl: data['avatarUrl'] as String?,
        isOnline: (data['isOnline'] as bool?) ?? true,
      );
      _currentAdmin = profile;
      if (!_controller.isClosed) {
        _controller.add(profile);
      }
    } catch (_) {}
  }

  @override
  Future<AdminProfile> signIn({
    required String email,
    required String password,
    String? displayName,
    String role = 'Admin',
    String? municipalityName,
    String? departmentName,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      throw ArgumentError('Enter a valid municipal email address.');
    }
    if (password.trim().length < 6) {
      throw ArgumentError('Password must be at least 6 characters.');
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw ArgumentError(
          'Authentication failed. No operator session created.',
        );
      }

      final docRef = _users.doc(user.uid);
      final existingSnap = await docRef.get();
      final existingData = existingSnap.data();

      final existingRole = (existingData?['role'] as String?)
          ?.trim()
          .toLowerCase();
      if (existingRole == 'citizen') {
        await _auth.signOut();
        throw ArgumentError(
          'This account is registered as a Citizen. Staff credentials are required for the Admin Command Center.',
        );
      }

      final cleanRole =
          existingRole ??
          (role.trim().isEmpty ? 'admin' : role.trim().toLowerCase());
      final resolvedName =
          (displayName != null && displayName.trim().isNotEmpty)
          ? displayName.trim()
          : (existingData?['displayName'] as String?)?.trim().isNotEmpty == true
          ? (existingData!['displayName'] as String).trim()
          : (user.displayName?.trim().isNotEmpty == true
                ? user.displayName!.trim()
                : _deriveNameFromEmail(trimmedEmail));
      final resolvedDept = departmentName?.trim().isNotEmpty == true
          ? departmentName!.trim()
          : (existingData?['departmentName'] as String?) ??
                'Urban Operations Command';
      final resolvedMunicipality = municipalityName?.trim().isNotEmpty == true
          ? municipalityName!.trim()
          : (existingData?['municipalityName'] as String?) ??
                'All India Command';

      final profile = AdminProfile(
        uid: user.uid,
        displayName: resolvedName,
        role: _titleCase(cleanRole),
        email: trimmedEmail,
        departmentId: existingData?['departmentId'] as String?,
        departmentName: resolvedDept,
        municipalityName: resolvedMunicipality,
        avatarUrl: existingData?['avatarUrl'] as String?,
        isOnline: true,
      );

      await docRef.set(<String, dynamic>{
        'uid': user.uid,
        'displayName': resolvedName,
        'role': cleanRole,
        'accountStatus':
            (existingData?['accountStatus'] as String?) ?? 'active',
        'email': trimmedEmail,
        'departmentName': resolvedDept,
        'municipalityName': resolvedMunicipality,
        'isOnline': true,
        if (!existingSnap.exists) 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _currentAdmin = profile;
      if (!_controller.isClosed) {
        _controller.add(profile);
      }
      return profile;
    } on FirebaseAuthException catch (e) {
      throw ArgumentError(_mapAuthError(e));
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        await _auth.signOut();
        throw ArgumentError(
          'Staff authorization is missing for this account. Create users/${_auth.currentUser?.uid ?? 'uid'} with role "admin", "dispatcher", or "inspector" in Firestore Console.',
        );
      }
      throw ArgumentError(e.message ?? 'Firestore error (${e.code}).');
    }
  }

  @override
  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid ?? _currentAdmin?.uid;
    if (uid != null) {
      try {
        await _users.doc(uid).set(<String, dynamic>{
          'isOnline': false,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
    _currentAdmin = null;
    await _auth.signOut();
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  @override
  Future<AdminProfile> updateProfile(AdminProfile profile) async {
    final uid = _auth.currentUser?.uid ?? profile.uid;
    await _users.doc(uid).set(<String, dynamic>{
      'displayName': profile.displayName,
      if (profile.departmentName != null)
        'departmentName': profile.departmentName,
      if (profile.municipalityName != null)
        'municipalityName': profile.municipalityName,
      'isOnline': profile.isOnline,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    _currentAdmin = profile.copyWith(uid: uid);
    if (!_controller.isClosed) {
      _controller.add(_currentAdmin);
    }
    return _currentAdmin!;
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No operator account exists for this email. Create the user in Firebase Authentication first.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid municipal credentials. Verify email and password.';
      case 'user-disabled':
        return 'This operator account has been disabled by your Firebase administrator.';
      case 'too-many-requests':
        return 'Too many failed sign-in attempts. Wait before retrying.';
      case 'network-request-failed':
        return 'Network unavailable. Unable to reach Firebase Authentication.';
      default:
        return e.message ?? 'Firebase authentication failed (${e.code}).';
    }
  }

  String _deriveNameFromEmail(String email) {
    final local = email.split('@').first;
    final parts = local
        .split(RegExp(r'[._\-]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
        .toList();
    return parts.isEmpty ? 'Administrator' : parts.join(' ');
  }

  String _titleCase(String value) {
    if (value.isEmpty) return 'Admin';
    return '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
  }

  @override
  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_controller.close());
  }
}
