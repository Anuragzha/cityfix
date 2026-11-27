import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';

/// Account roles represented in `users/{uid}` across CityFix.
enum AdminUserRole {
  citizen('Citizen'),
  dispatcher('Dispatcher'),
  inspector('Inspector'),
  admin('Admin');

  const AdminUserRole(this.label);
  final String label;

  bool get isStaff => this != citizen;
}

/// Account lifecycle status managed by municipal administrators.
enum AdminUserStatus {
  active('Active'),
  suspended('Suspended');

  const AdminUserStatus(this.label);
  final String label;
}

/// Immutable user directory record for citizen & staff user management.
@immutable
class AdminUserRecord {
  const AdminUserRecord({
    required this.uid,
    required this.displayName,
    required this.role,
    this.accountStatus = AdminUserStatus.active,
    this.email,
    this.phoneNumber,
    this.city,
    this.state,
    this.pinCode,
    this.departmentName,
    this.points = 0,
    this.reportsCount = 0,
    this.resolvedReportsCount = 0,
    this.createdAt,
  });

  factory AdminUserRecord.fromCitizenProfile(
    CitizenProfile profile, {
    AdminUserStatus accountStatus = AdminUserStatus.active,
  }) {
    return AdminUserRecord(
      uid: profile.uid,
      displayName: profile.displayName,
      role: AdminUserRole.citizen,
      accountStatus: accountStatus,
      email: profile.email,
      phoneNumber: profile.phoneNumber,
      city: profile.city,
      state: profile.state,
      pinCode: profile.pinCode,
      points: profile.points,
      reportsCount: profile.reportsCount,
      resolvedReportsCount: profile.resolvedReportsCount,
      createdAt: profile.createdAt,
    );
  }

  final String uid;
  final String displayName;
  final AdminUserRole role;
  final AdminUserStatus accountStatus;
  final String? email;
  final String? phoneNumber;
  final String? city;
  final String? state;
  final String? pinCode;
  final String? departmentName;
  final int points;
  final int reportsCount;
  final int resolvedReportsCount;
  final DateTime? createdAt;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  int get resolutionPercent {
    if (reportsCount <= 0) return 0;
    return ((resolvedReportsCount / reportsCount) * 100).round().clamp(0, 100);
  }

  String get locationLabel {
    final parts = <String>[
      if (city != null && city!.trim().isNotEmpty) city!.trim(),
      if (state != null && state!.trim().isNotEmpty) state!.trim(),
      if (pinCode != null && pinCode!.trim().isNotEmpty) pinCode!.trim(),
    ];
    return parts.isEmpty ? 'Unverified region' : parts.join(', ');
  }

  AdminUserRecord copyWith({
    String? uid,
    String? displayName,
    AdminUserRole? role,
    AdminUserStatus? accountStatus,
    String? email,
    String? phoneNumber,
    String? city,
    String? state,
    String? pinCode,
    String? departmentName,
    int? points,
    int? reportsCount,
    int? resolvedReportsCount,
    DateTime? createdAt,
  }) {
    return AdminUserRecord(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      accountStatus: accountStatus ?? this.accountStatus,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      departmentName: departmentName ?? this.departmentName,
      points: points ?? this.points,
      reportsCount: reportsCount ?? this.reportsCount,
      resolvedReportsCount: resolvedReportsCount ?? this.resolvedReportsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AdminUserRecord &&
            other.uid == uid &&
            other.displayName == displayName &&
            other.role == role &&
            other.accountStatus == accountStatus &&
            other.email == email &&
            other.phoneNumber == phoneNumber &&
            other.city == city &&
            other.state == state &&
            other.pinCode == pinCode &&
            other.departmentName == departmentName &&
            other.points == points &&
            other.reportsCount == reportsCount &&
            other.resolvedReportsCount == resolvedReportsCount &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    uid,
    displayName,
    role,
    accountStatus,
    email,
    phoneNumber,
    city,
    state,
    pinCode,
    departmentName,
    points,
    reportsCount,
    resolvedReportsCount,
    createdAt,
  );
}
