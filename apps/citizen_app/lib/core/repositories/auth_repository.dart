import 'dart:async';

import '../models/citizen_models.dart';

/// Firebase-ready authentication contract for Citizen App.
abstract interface class AuthRepository {
  AuthSessionState get currentSession;

  Stream<AuthSessionState> watchSession();

  Future<AuthSessionState> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthSessionState> requestPhoneOtp({required String phoneNumber});

  Future<AuthSessionState> signUp({
    required String displayName,
    String? email,
    String? phoneNumber,
    required String password,
  });

  Future<AuthSessionState> verifyOtp({required String code});

  Future<void> sendPasswordReset({required String email});

  Future<void> updateLocationPermission({required bool granted});

  Future<void> signOut();
}

/// Empty-by-default in-memory session implementation until Firebase is connected.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository();

  AuthSessionState _session = const AuthSessionState();
  final StreamController<AuthSessionState> _controller =
      StreamController<AuthSessionState>.broadcast();

  @override
  AuthSessionState get currentSession => _session;

  @override
  Stream<AuthSessionState> watchSession() => _controller.stream;

  void _emit(AuthSessionState next) {
    _session = next;
    if (!_controller.isClosed) {
      _controller.add(next);
    }
  }

  @override
  Future<AuthSessionState> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    final uid =
        _session.uid ?? 'citizen_${DateTime.now().microsecondsSinceEpoch}';
    final next = _session.copyWith(
      isAuthenticated: true,
      uid: uid,
      email: trimmed,
      pendingIdentifier: trimmed,
      isPhoneFlow: false,
      otpVerified: true,
    );
    _emit(next);
    return next;
  }

  @override
  Future<AuthSessionState> requestPhoneOtp({
    required String phoneNumber,
  }) async {
    final trimmed = phoneNumber.trim();
    final uid =
        _session.uid ?? 'citizen_${DateTime.now().microsecondsSinceEpoch}';
    final next = _session.copyWith(
      isAuthenticated: false,
      uid: uid,
      phoneNumber: trimmed,
      pendingIdentifier: trimmed,
      isPhoneFlow: true,
      otpVerified: false,
    );
    _emit(next);
    return next;
  }

  @override
  Future<AuthSessionState> signUp({
    required String displayName,
    String? email,
    String? phoneNumber,
    required String password,
  }) async {
    final cleanName = displayName.trim();
    final cleanEmail = email?.trim();
    final cleanPhone = phoneNumber?.trim();
    final identifier = (cleanPhone != null && cleanPhone.isNotEmpty)
        ? cleanPhone
        : (cleanEmail ?? '');
    final isPhone = cleanPhone != null && cleanPhone.isNotEmpty;

    final next = AuthSessionState(
      isAuthenticated: false,
      uid: 'citizen_${DateTime.now().microsecondsSinceEpoch}',
      email: cleanEmail != null && cleanEmail.isNotEmpty ? cleanEmail : null,
      phoneNumber: cleanPhone != null && cleanPhone.isNotEmpty
          ? cleanPhone
          : null,
      pendingIdentifier: identifier,
      pendingDisplayName: cleanName,
      isPhoneFlow: isPhone,
      otpVerified: false,
      locationPermissionGranted: _session.locationPermissionGranted,
    );
    _emit(next);
    return next;
  }

  @override
  Future<AuthSessionState> verifyOtp({required String code}) async {
    final uid =
        _session.uid ?? 'citizen_${DateTime.now().microsecondsSinceEpoch}';
    final next = _session.copyWith(
      isAuthenticated: true,
      uid: uid,
      otpVerified: true,
    );
    _emit(next);
    return next;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    // Local session placeholder until Firebase Auth is wired.
  }

  @override
  Future<void> updateLocationPermission({required bool granted}) async {
    _emit(_session.copyWith(locationPermissionGranted: granted));
  }

  @override
  Future<void> signOut() async {
    _emit(const AuthSessionState());
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
