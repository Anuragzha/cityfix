import 'package:flutter/foundation.dart';

import 'issue_models.dart';

/// Immutable profile model representing an authenticated CityFix citizen.
@immutable
class CitizenProfile {
  const CitizenProfile({
    required this.uid,
    required this.displayName,
    this.email,
    this.phoneNumber,
    this.avatarUrl,
    this.city,
    this.state,
    this.pinCode,
    this.points = 0,
    this.reportsCount = 0,
    this.resolvedReportsCount = 0,
    this.badgeTitle,
    this.createdAt,
  });

  final String uid;
  final String displayName;
  final String? email;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? city;
  final String? state;
  final String? pinCode;
  final int points;
  final int reportsCount;
  final int resolvedReportsCount;
  final String? badgeTitle;
  final DateTime? createdAt;

  /// Resolution percentage computed safely without dividing by zero.
  int get resolutionPercent {
    if (reportsCount <= 0) return 0;
    return ((resolvedReportsCount / reportsCount) * 100).round().clamp(0, 100);
  }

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

  CitizenProfile copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? phoneNumber,
    String? avatarUrl,
    String? city,
    String? state,
    String? pinCode,
    int? points,
    int? reportsCount,
    int? resolvedReportsCount,
    String? badgeTitle,
    DateTime? createdAt,
  }) {
    return CitizenProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      points: points ?? this.points,
      reportsCount: reportsCount ?? this.reportsCount,
      resolvedReportsCount: resolvedReportsCount ?? this.resolvedReportsCount,
      badgeTitle: badgeTitle ?? this.badgeTitle,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CitizenProfile &&
            other.uid == uid &&
            other.displayName == displayName &&
            other.email == email &&
            other.phoneNumber == phoneNumber &&
            other.avatarUrl == avatarUrl &&
            other.city == city &&
            other.state == state &&
            other.pinCode == pinCode &&
            other.points == points &&
            other.reportsCount == reportsCount &&
            other.resolvedReportsCount == resolvedReportsCount &&
            other.badgeTitle == badgeTitle &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    uid,
    displayName,
    email,
    phoneNumber,
    avatarUrl,
    city,
    state,
    pinCode,
    points,
    reportsCount,
    resolvedReportsCount,
    badgeTitle,
    createdAt,
  );
}

/// Immutable profile model representing municipal staff in the Admin Dashboard.
@immutable
class AdminProfile {
  const AdminProfile({
    required this.uid,
    required this.displayName,
    required this.role,
    this.email,
    this.departmentId,
    this.departmentName,
    this.municipalityName,
    this.avatarUrl,
    this.isOnline = false,
  });

  final String uid;
  final String displayName;
  final String role;
  final String? email;
  final String? departmentId;
  final String? departmentName;
  final String? municipalityName;
  final String? avatarUrl;
  final bool isOnline;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'A';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AdminProfile copyWith({
    String? uid,
    String? displayName,
    String? role,
    String? email,
    String? departmentId,
    String? departmentName,
    String? municipalityName,
    String? avatarUrl,
    bool? isOnline,
  }) {
    return AdminProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      email: email ?? this.email,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      municipalityName: municipalityName ?? this.municipalityName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AdminProfile &&
            other.uid == uid &&
            other.displayName == displayName &&
            other.role == role &&
            other.email == email &&
            other.departmentId == departmentId &&
            other.departmentName == departmentName &&
            other.municipalityName == municipalityName &&
            other.avatarUrl == avatarUrl &&
            other.isOnline == isOnline;
  }

  @override
  int get hashCode => Object.hash(
    uid,
    displayName,
    role,
    email,
    departmentId,
    departmentName,
    municipalityName,
    avatarUrl,
    isOnline,
  );
}

/// Notification event categories matching `notifications/{notificationId}`.
enum AppNotificationType {
  statusChanged('status_changed'),
  assigned('assigned'),
  commentAdded('comment_added'),
  system('system');

  const AppNotificationType(this.key);

  final String key;

  static AppNotificationType fromKey(String key) {
    final normalized = key.trim().toLowerCase();
    for (final value in values) {
      if (value.key == normalized || value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return AppNotificationType.system;
  }
}

/// Immutable user notification entry.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.issueId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final AppNotificationType type;
  final DateTime createdAt;
  final String? issueId;
  final bool isRead;

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    AppNotificationType? type,
    DateTime? createdAt,
    String? issueId,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      issueId: issueId ?? this.issueId,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppNotification &&
            other.id == id &&
            other.title == title &&
            other.body == body &&
            other.type == type &&
            other.createdAt == createdAt &&
            other.issueId == issueId &&
            other.isRead == isRead;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, body, type, createdAt, issueId, isRead);
}

/// Immutable activity feed item used in Admin Dashboard recent activity streams.
@immutable
class ActivityLogItem {
  const ActivityLogItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.status,
    this.severity,
    this.issueId,
  });

  final String id;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final IssueStatus? status;
  final IssueSeverity? severity;
  final String? issueId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ActivityLogItem &&
            other.id == id &&
            other.title == title &&
            other.subtitle == subtitle &&
            other.timestamp == timestamp &&
            other.status == status &&
            other.severity == severity &&
            other.issueId == issueId;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, subtitle, timestamp, status, severity, issueId);
}
