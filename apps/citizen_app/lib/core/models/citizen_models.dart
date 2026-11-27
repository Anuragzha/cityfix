import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';

/// User-selected image attachment held in memory during reporting or session view.
@immutable
class PickedIssueMedia {
  const PickedIssueMedia({
    required this.id,
    required this.name,
    required this.path,
    required this.sourceLabel,
    this.bytes,
    this.sizeBytes = 0,
  });

  final String id;
  final String name;
  final String path;
  final String sourceLabel;
  final Uint8List? bytes;
  final int sizeBytes;

  String get formattedSize {
    if (sizeBytes <= 0) return 'Selected image';
    if (sizeBytes < 1024) return '$sizeBytes B';
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }
}

/// Community discussion comment posted on a civic issue in session state.
@immutable
class IssueComment {
  const IssueComment({
    required this.id,
    required this.issueId,
    required this.authorId,
    required this.authorName,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String issueId;
  final String authorId;
  final String authorName;
  final String message;
  final DateTime createdAt;
}

/// Authentication & onboarding session state (empty/unauthenticated by default).
@immutable
class AuthSessionState {
  const AuthSessionState({
    this.isAuthenticated = false,
    this.uid,
    this.email,
    this.phoneNumber,
    this.pendingIdentifier,
    this.pendingDisplayName,
    this.isPhoneFlow = false,
    this.otpVerified = false,
    this.locationPermissionGranted = false,
  });

  final bool isAuthenticated;
  final String? uid;
  final String? email;
  final String? phoneNumber;
  final String? pendingIdentifier;
  final String? pendingDisplayName;
  final bool isPhoneFlow;
  final bool otpVerified;
  final bool locationPermissionGranted;

  AuthSessionState copyWith({
    bool? isAuthenticated,
    String? uid,
    bool clearUid = false,
    String? email,
    bool clearEmail = false,
    String? phoneNumber,
    bool clearPhoneNumber = false,
    String? pendingIdentifier,
    bool clearPendingIdentifier = false,
    String? pendingDisplayName,
    bool clearPendingDisplayName = false,
    bool? isPhoneFlow,
    bool? otpVerified,
    bool? locationPermissionGranted,
  }) {
    return AuthSessionState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      uid: clearUid ? null : (uid ?? this.uid),
      email: clearEmail ? null : (email ?? this.email),
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      pendingIdentifier: clearPendingIdentifier
          ? null
          : (pendingIdentifier ?? this.pendingIdentifier),
      pendingDisplayName: clearPendingDisplayName
          ? null
          : (pendingDisplayName ?? this.pendingDisplayName),
      isPhoneFlow: isPhoneFlow ?? this.isPhoneFlow,
      otpVerified: otpVerified ?? this.otpVerified,
      locationPermissionGranted:
          locationPermissionGranted ?? this.locationPermissionGranted,
    );
  }
}

/// Citizen application preferences stored in session state.
@immutable
class CitizenSettings {
  const CitizenSettings({
    this.locationServicesEnabled = false,
    this.notificationsEnabled = true,
    this.preferredMapStyle = MapSurfaceStyle.darkVector,
    this.defaultRadiusKm = 10,
  });

  final bool locationServicesEnabled;
  final bool notificationsEnabled;
  final MapSurfaceStyle preferredMapStyle;
  final int defaultRadiusKm;

  CitizenSettings copyWith({
    bool? locationServicesEnabled,
    bool? notificationsEnabled,
    MapSurfaceStyle? preferredMapStyle,
    int? defaultRadiusKm,
  }) {
    return CitizenSettings(
      locationServicesEnabled:
          locationServicesEnabled ?? this.locationServicesEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      preferredMapStyle: preferredMapStyle ?? this.preferredMapStyle,
      defaultRadiusKm: defaultRadiusKm ?? this.defaultRadiusKm,
    );
  }
}

/// Mutable draft state while creating a civic report.
@immutable
class ReportDraft {
  const ReportDraft({
    this.title = '',
    this.description = '',
    this.category,
    this.severity = IssueSeverity.medium,
    this.location,
    this.mediaItems = const <PickedIssueMedia>[],
  });

  final String title;
  final String description;
  final IssueCategory? category;
  final IssueSeverity severity;
  final IssueLocation? location;
  final List<PickedIssueMedia> mediaItems;

  ReportDraft copyWith({
    String? title,
    String? description,
    IssueCategory? category,
    bool clearCategory = false,
    IssueSeverity? severity,
    IssueLocation? location,
    bool clearLocation = false,
    List<PickedIssueMedia>? mediaItems,
  }) {
    return ReportDraft(
      title: title ?? this.title,
      description: description ?? this.description,
      category: clearCategory ? null : (category ?? this.category),
      severity: severity ?? this.severity,
      location: clearLocation ? null : (location ?? this.location),
      mediaItems: mediaItems ?? this.mediaItems,
    );
  }
}

/// Aggregated dashboard summary computed strictly from real session issues.
@immutable
class DashboardStats {
  const DashboardStats({
    this.openCount = 0,
    this.inProgressCount = 0,
    this.resolvedCount = 0,
    this.totalCount = 0,
  });

  final int openCount;
  final int inProgressCount;
  final int resolvedCount;
  final int totalCount;
}
