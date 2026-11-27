import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/citizen_models.dart';
import '../repositories/auth_repository.dart';

/// User-facing Firebase Authentication exception for Citizen App flows.
class CitizenAuthException implements Exception {
  const CitizenAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Live Firebase Authentication implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance {
    _syncFromUser(_auth.currentUser, emit: false);
    _authSub = _auth.authStateChanges().listen((user) {
      _syncFromUser(user, emit: true);
    });
  }

  final FirebaseAuth _auth;
  final StreamController<AuthSessionState> _controller =
      StreamController<AuthSessionState>.broadcast();
  StreamSubscription<User?>? _authSub;

  AuthSessionState _session = const AuthSessionState();
  String? _verificationId;
  int? _resendToken;
  String? _pendingPhoneNumber;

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

  void _syncFromUser(User? user, {required bool emit}) {
    if (user == null) {
      final cleared = _session.isPhoneFlow && _verificationId != null
          ? _session.copyWith(isAuthenticated: false, clearUid: true)
          : AuthSessionState(
              locationPermissionGranted: _session.locationPermissionGranted,
            );
      if (emit) {
        _emit(cleared);
      } else {
        _session = cleared;
      }
      return;
    }

    final next = AuthSessionState(
      isAuthenticated: true,
      uid: user.uid,
      email: user.email,
      phoneNumber: user.phoneNumber ?? _session.phoneNumber,
      pendingIdentifier:
          user.email ?? user.phoneNumber ?? _session.pendingIdentifier,
      pendingDisplayName: user.displayName ?? _session.pendingDisplayName,
      isPhoneFlow: user.phoneNumber != null && (user.email == null),
      otpVerified: true,
      locationPermissionGranted: _session.locationPermissionGranted,
    );
    if (emit) {
      _emit(next);
    } else {
      _session = next;
    }
  }

  @override
  Future<AuthSessionState> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _syncFromUser(credential.user, emit: true);
      return _session;
    } on FirebaseAuthException catch (e) {
      throw CitizenAuthException(_mapAuthError(e));
    }
  }

  @override
  Future<AuthSessionState> requestPhoneOtp({
    required String phoneNumber,
  }) async {
    final formatted = _normalizeIndianPhone(phoneNumber);
    _pendingPhoneNumber = formatted;
    final completer = Completer<AuthSessionState>();

    await _auth.verifyPhoneNumber(
      phoneNumber: formatted,
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final result = await _auth.signInWithCredential(credential);
          _syncFromUser(result.user, emit: true);
          if (!completer.isCompleted) {
            completer.complete(_session);
          }
        } on FirebaseAuthException catch (e) {
          if (!completer.isCompleted) {
            completer.completeError(CitizenAuthException(_mapAuthError(e)));
          }
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.completeError(CitizenAuthException(_mapAuthError(e)));
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        final pending = _session.copyWith(
          isAuthenticated: false,
          phoneNumber: formatted,
          pendingIdentifier: formatted,
          isPhoneFlow: true,
          otpVerified: false,
        );
        _emit(pending);
        if (!completer.isCompleted) {
          completer.complete(pending);
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );

    return completer.future;
  }

  @override
  Future<AuthSessionState> signUp({
    required String displayName,
    String? email,
    String? phoneNumber,
    required String password,
  }) async {
    final cleanName = displayName.trim();
    final cleanEmail = email?.trim() ?? '';
    final cleanPhone = phoneNumber?.trim();

    if (cleanEmail.isEmpty) {
      if (cleanPhone != null && cleanPhone.isNotEmpty) {
        return requestPhoneOtp(phoneNumber: cleanPhone);
      }
      throw const CitizenAuthException(
        'Provide an email address or Indian mobile number to register.',
      );
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(cleanName);
        unawaited(user.sendEmailVerification().catchError((Object _) {}));
      }
      final next = AuthSessionState(
        isAuthenticated: true,
        uid: user?.uid,
        email: user?.email ?? cleanEmail,
        phoneNumber: cleanPhone != null && cleanPhone.isNotEmpty
            ? _normalizeIndianPhone(cleanPhone)
            : null,
        pendingIdentifier: cleanEmail,
        pendingDisplayName: cleanName,
        isPhoneFlow: false,
        otpVerified: true,
        locationPermissionGranted: _session.locationPermissionGranted,
      );
      _emit(next);
      return next;
    } on FirebaseAuthException catch (e) {
      throw CitizenAuthException(_mapAuthError(e));
    }
  }

  @override
  Future<AuthSessionState> verifyOtp({required String code}) async {
    final verificationId = _verificationId;
    if (verificationId == null || verificationId.isEmpty) {
      throw const CitizenAuthException(
        'No active OTP verification session found. Request a new code.',
      );
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code.trim(),
      );
      final result = await _auth.signInWithCredential(credential);
      _verificationId = null;
      _syncFromUser(result.user, emit: true);
      if (_pendingPhoneNumber != null && _session.phoneNumber == null) {
        _emit(_session.copyWith(phoneNumber: _pendingPhoneNumber));
      }
      return _session;
    } on FirebaseAuthException catch (e) {
      throw CitizenAuthException(_mapAuthError(e));
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw CitizenAuthException(_mapAuthError(e));
    }
  }

  @override
  Future<void> updateLocationPermission({required bool granted}) async {
    _emit(_session.copyWith(locationPermissionGranted: granted));
  }

  @override
  Future<void> signOut() async {
    _verificationId = null;
    _resendToken = null;
    _pendingPhoneNumber = null;
    await _auth.signOut();
    _emit(const AuthSessionState());
  }

  String _normalizeIndianPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+')) {
      return digits;
    }
    if (digits.length == 10) {
      return '+91$digits';
    }
    if (digits.startsWith('91') && digits.length == 12) {
      return '+$digits';
    }
    return '+91$digits';
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No CityFix account was found for this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please verify and try again.';
      case 'email-already-in-use':
        return 'An account already exists for this email address. Sign in instead.';
      case 'weak-password':
        return 'Choose a stronger password (at least 6 characters).';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'invalid-phone-number':
        return 'Enter a valid Indian mobile number with +91 prefix.';
      case 'invalid-verification-code':
      case 'session-expired':
        return 'The 6-digit verification code is invalid or expired.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment before trying again.';
      case 'network-request-failed':
        return 'Network unavailable. Check your internet connection.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }

  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_controller.close());
  }
}
