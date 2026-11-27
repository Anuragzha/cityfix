import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../repositories/user_repository.dart';
import 'firestore_mappers.dart';

/// Live Cloud Firestore implementation of [UserRepository] backed by `users/{uid}`.
class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance {
    _bindToUid(_auth.currentUser?.uid);
    _authSub = _auth.authStateChanges().listen((user) {
      _bindToUid(user?.uid);
    });
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final StreamController<CitizenProfile?> _controller =
      StreamController<CitizenProfile?>.broadcast();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;
  String? _activeUid;
  CitizenProfile? _profile;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  CitizenProfile? get currentProfile => _profile;

  @override
  Stream<CitizenProfile?> watchProfile() => _controller.stream;

  void _emit(CitizenProfile? profile) {
    _profile = profile;
    if (!_controller.isClosed) {
      _controller.add(profile);
    }
  }

  void _bindToUid(String? uid) {
    if (_activeUid == uid) return;
    _activeUid = uid;
    unawaited(_docSub?.cancel());
    _docSub = null;

    if (uid == null || uid.isEmpty) {
      _emit(null);
      return;
    }

    _docSub = _users.doc(uid).snapshots().listen((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        _emit(null);
        return;
      }
      _emit(citizenProfileFromMap(data, uid: snapshot.id));
    }, onError: (Object _) {});
  }

  /// Fetches the profile once from Firestore for post-login navigation decisions.
  Future<CitizenProfile?> fetchProfile(String uid) async {
    _bindToUid(uid);
    final snapshot = await _users.doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }
    final loaded = citizenProfileFromMap(data, uid: snapshot.id);
    _emit(loaded);
    return loaded;
  }

  @override
  Future<CitizenProfile> saveProfile(CitizenProfile profile) async {
    final uid = _auth.currentUser?.uid ?? profile.uid;
    final normalized = profile.copyWith(uid: uid);
    _bindToUid(uid);

    final docRef = _users.doc(uid);
    final existing = await docRef.get();
    await docRef.set(
      citizenProfileToMap(normalized, includeCreatedAt: !existing.exists),
      SetOptions(merge: true),
    );

    _emit(normalized);
    return normalized;
  }

  @override
  Future<CitizenProfile?> updatePinResolution(
    PinCodeResolution resolution,
  ) async {
    final existing = _profile;
    final uid = _auth.currentUser?.uid ?? existing?.uid;
    if (uid == null) return null;

    await _users.doc(uid).set(<String, dynamic>{
      'city': resolution.city,
      'state': resolution.state.name,
      'pinCode': resolution.pinCode,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (existing == null) return null;
    final updated = existing.copyWith(
      city: resolution.city,
      state: resolution.state.name,
      pinCode: resolution.pinCode,
    );
    _emit(updated);
    return updated;
  }

  @override
  Future<CitizenProfile?> incrementReportCount({int pointsEarned = 10}) async {
    final uid = _auth.currentUser?.uid ?? _profile?.uid;
    if (uid == null) return null;

    final nextReports = (_profile?.reportsCount ?? 0) + 1;
    final badgeTitle = nextReports >= 5
        ? 'Active Contributor'
        : _profile?.badgeTitle;

    await _users.doc(uid).set(<String, dynamic>{
      'reportsCount': FieldValue.increment(1),
      'points': FieldValue.increment(pointsEarned),
      'badgeTitle': ?badgeTitle,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (_profile == null) return null;
    final updated = _profile!.copyWith(
      reportsCount: nextReports,
      points: _profile!.points + pointsEarned,
      badgeTitle: badgeTitle,
    );
    _emit(updated);
    return updated;
  }

  @override
  Future<void> clearProfile() async {
    _activeUid = null;
    unawaited(_docSub?.cancel());
    _docSub = null;
    _emit(null);
  }

  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_docSub?.cancel());
    unawaited(_controller.close());
  }
}
