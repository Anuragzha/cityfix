import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';

/// Firebase-ready repository contract for the signed-in citizen profile.
abstract interface class UserRepository {
  CitizenProfile? get currentProfile;

  Stream<CitizenProfile?> watchProfile();

  Future<CitizenProfile> saveProfile(CitizenProfile profile);

  Future<CitizenProfile?> updatePinResolution(PinCodeResolution resolution);

  Future<CitizenProfile?> incrementReportCount({int pointsEarned = 10});

  Future<void> clearProfile();
}

/// Empty-by-default in-memory profile store (`null` until user enters details).
class InMemoryUserRepository implements UserRepository {
  InMemoryUserRepository();

  CitizenProfile? _profile;
  final StreamController<CitizenProfile?> _controller =
      StreamController<CitizenProfile?>.broadcast();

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

  @override
  Future<CitizenProfile> saveProfile(CitizenProfile profile) async {
    _emit(profile);
    return profile;
  }

  @override
  Future<CitizenProfile?> updatePinResolution(
    PinCodeResolution resolution,
  ) async {
    final existing = _profile;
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
    final existing = _profile;
    if (existing == null) return null;
    final nextReports = existing.reportsCount + 1;
    final nextPoints = existing.points + pointsEarned;
    final updated = existing.copyWith(
      reportsCount: nextReports,
      points: nextPoints,
      badgeTitle: nextReports >= 5 ? 'Active Contributor' : existing.badgeTitle,
    );
    _emit(updated);
    return updated;
  }

  @override
  Future<void> clearProfile() async {
    _emit(null);
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
