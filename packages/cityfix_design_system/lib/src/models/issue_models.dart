import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../tokens/cityfix_colors.dart';

/// Civic infrastructure categories supported across CityFix apps.
enum IssueCategory {
  roads(
    id: 'roads',
    label: 'Roads',
    departmentHint: 'Public Works & Roads',
    description: 'Potholes, broken pavements, road damage, signage',
  ),
  sanitation(
    id: 'sanitation',
    label: 'Sanitation',
    departmentHint: 'Solid Waste Management',
    description: 'Overflowing bins, uncollected waste, street cleanliness',
  ),
  drainage(
    id: 'drainage',
    label: 'Drainage',
    departmentHint: 'Stormwater & Sewerage',
    description: 'Waterlogging, blocked drains, sewage overflow',
  ),
  electricity(
    id: 'electricity',
    label: 'Electricity',
    departmentHint: 'Municipal Street Lighting & Power',
    description: 'Broken streetlights, exposed wiring, pole faults',
  ),
  safety(
    id: 'safety',
    label: 'Safety',
    departmentHint: 'Civic Safety & Enforcement',
    description: 'Open manholes, traffic hazards, unsafe public structures',
  ),
  others(
    id: 'others',
    label: 'Others',
    departmentHint: 'General Municipal Operations',
    description: 'Parks, public utilities, and miscellaneous civic issues',
  );

  const IssueCategory({
    required this.id,
    required this.label,
    required this.departmentHint,
    required this.description,
  });

  final String id;
  final String label;
  final String departmentHint;
  final String description;

  /// Resolves an [IssueCategory] from its serialized string [id].
  static IssueCategory fromId(String id) {
    final normalized = id.trim().toLowerCase();
    for (final value in values) {
      if (value.id == normalized || value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return IssueCategory.others;
  }
}

/// Lifecycle states matching `docs/DATABASE_SCHEMA_PLAN.md` and UI workflows.
enum IssueStatus {
  submitted(
    databaseKey: 'submitted',
    label: 'Pending',
    timelineLabel: 'Reported',
  ),
  triaged(databaseKey: 'triaged', label: 'Triaged', timelineLabel: 'Triaged'),
  inProgress(
    databaseKey: 'in_progress',
    label: 'In Progress',
    timelineLabel: 'In Progress',
  ),
  resolved(
    databaseKey: 'resolved',
    label: 'Resolved',
    timelineLabel: 'Resolved',
  ),
  closed(databaseKey: 'closed', label: 'Closed', timelineLabel: 'Closed'),
  rejected(
    databaseKey: 'rejected',
    label: 'Rejected',
    timelineLabel: 'Rejected',
  );

  const IssueStatus({
    required this.databaseKey,
    required this.label,
    required this.timelineLabel,
  });

  final String databaseKey;
  final String label;
  final String timelineLabel;

  bool get isOpen => this == submitted || this == triaged;
  bool get isActive => isOpen || this == inProgress;
  bool get isCompleted => this == resolved || this == closed;

  /// Resolves an [IssueStatus] from Firestore `status` or UI filter keys.
  static IssueStatus fromKey(String key) {
    final normalized = key.trim().toLowerCase();
    if (normalized == 'pending') {
      return IssueStatus.submitted;
    }
    for (final value in values) {
      if (value.databaseKey == normalized ||
          value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return IssueStatus.submitted;
  }
}

/// Priority/severity level for issue triage and visual marker coding.
enum IssueSeverity {
  low(databaseKey: 'low', label: 'Low', badgeLabel: 'Low Priority', weight: 1),
  medium(
    databaseKey: 'medium',
    label: 'Medium',
    badgeLabel: 'Medium Priority',
    weight: 2,
  ),
  high(
    databaseKey: 'high',
    label: 'High',
    badgeLabel: 'High Priority',
    weight: 3,
  ),
  critical(
    databaseKey: 'critical',
    label: 'Critical',
    badgeLabel: 'Critical',
    weight: 4,
  );

  const IssueSeverity({
    required this.databaseKey,
    required this.label,
    required this.badgeLabel,
    required this.weight,
  });

  final String databaseKey;
  final String label;
  final String badgeLabel;
  final int weight;

  static IssueSeverity fromKey(String key) {
    final normalized = key.trim().toLowerCase();
    for (final value in values) {
      if (value.databaseKey == normalized ||
          value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return IssueSeverity.medium;
  }
}

/// Immutable geospatial location attached to a civic issue.
@immutable
class IssueLocation {
  const IssueLocation({
    required this.coordinates,
    this.addressLabel,
    this.ward,
    this.city,
    this.state,
    this.pinCode,
    this.geohash,
  });

  final LatLng coordinates;
  final String? addressLabel;
  final String? ward;
  final String? city;
  final String? state;
  final String? pinCode;
  final String? geohash;

  /// Human-readable single-line summary combining non-empty location parts.
  String get formattedSummary {
    final parts = <String>[
      if (addressLabel != null && addressLabel!.trim().isNotEmpty)
        addressLabel!.trim(),
      if (ward != null && ward!.trim().isNotEmpty) ward!.trim(),
      if (city != null && city!.trim().isNotEmpty) city!.trim(),
      if (state != null && state!.trim().isNotEmpty) state!.trim(),
      if (pinCode != null && pinCode!.trim().isNotEmpty) pinCode!.trim(),
    ];
    if (parts.isNotEmpty) {
      return parts.join(', ');
    }
    return '${coordinates.latitude.toStringAsFixed(4)}, '
        '${coordinates.longitude.toStringAsFixed(4)}';
  }

  /// Short city/ward display for compact cards and headers.
  String get shortLabel {
    final parts = <String>[
      if (ward != null && ward!.trim().isNotEmpty) ward!.trim(),
      if (city != null && city!.trim().isNotEmpty) city!.trim(),
      if (state != null && state!.trim().isNotEmpty) state!.trim(),
    ];
    if (parts.isNotEmpty) {
      return parts.take(2).join(', ');
    }
    return formattedSummary;
  }

  IssueLocation copyWith({
    LatLng? coordinates,
    String? addressLabel,
    String? ward,
    String? city,
    String? state,
    String? pinCode,
    String? geohash,
  }) {
    return IssueLocation(
      coordinates: coordinates ?? this.coordinates,
      addressLabel: addressLabel ?? this.addressLabel,
      ward: ward ?? this.ward,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      geohash: geohash ?? this.geohash,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is IssueLocation &&
            other.coordinates == coordinates &&
            other.addressLabel == addressLabel &&
            other.ward == ward &&
            other.city == city &&
            other.state == state &&
            other.pinCode == pinCode &&
            other.geohash == geohash;
  }

  @override
  int get hashCode => Object.hash(
    coordinates,
    addressLabel,
    ward,
    city,
    state,
    pinCode,
    geohash,
  );
}

/// Immutable timeline event in an issue's resolution lifecycle.
@immutable
class IssueTimelineStep {
  const IssueTimelineStep({
    required this.id,
    required this.status,
    required this.title,
    this.note,
    this.timestamp,
    this.isCompleted = false,
    this.isCurrent = false,
    this.actorName,
    this.actorRole,
  });

  final String id;
  final IssueStatus status;
  final String title;
  final String? note;
  final DateTime? timestamp;
  final bool isCompleted;
  final bool isCurrent;
  final String? actorName;
  final String? actorRole;

  IssueTimelineStep copyWith({
    String? id,
    IssueStatus? status,
    String? title,
    String? note,
    DateTime? timestamp,
    bool? isCompleted,
    bool? isCurrent,
    String? actorName,
    String? actorRole,
  }) {
    return IssueTimelineStep(
      id: id ?? this.id,
      status: status ?? this.status,
      title: title ?? this.title,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
      isCompleted: isCompleted ?? this.isCompleted,
      isCurrent: isCurrent ?? this.isCurrent,
      actorName: actorName ?? this.actorName,
      actorRole: actorRole ?? this.actorRole,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is IssueTimelineStep &&
            other.id == id &&
            other.status == status &&
            other.title == title &&
            other.note == note &&
            other.timestamp == timestamp &&
            other.isCompleted == isCompleted &&
            other.isCurrent == isCurrent &&
            other.actorName == actorName &&
            other.actorRole == actorRole;
  }

  @override
  int get hashCode => Object.hash(
    id,
    status,
    title,
    note,
    timestamp,
    isCompleted,
    isCurrent,
    actorName,
    actorRole,
  );
}

/// Immutable civic infrastructure issue record shared across citizen and admin views.
@immutable
class CivicIssue {
  CivicIssue({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.severity,
    required this.location,
    required this.reporterId,
    required this.createdAt,
    required this.updatedAt,
    this.reporterName,
    List<String> attachmentUrls = const <String>[],
    this.resolvedAt,
    this.assignedDepartmentId,
    this.assignedStaffId,
    this.upvoteCount = 0,
    this.isUpvotedByCurrentUser = false,
    List<IssueTimelineStep> timeline = const <IssueTimelineStep>[],
  }) : attachmentUrls = List<String>.unmodifiable(attachmentUrls),
       timeline = List<IssueTimelineStep>.unmodifiable(timeline);

  final String id;
  final String title;
  final String description;
  final IssueCategory category;
  final IssueStatus status;
  final IssueSeverity severity;
  final IssueLocation location;
  final String reporterId;
  final String? reporterName;
  final List<String> attachmentUrls;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;
  final String? assignedDepartmentId;
  final String? assignedStaffId;
  final int upvoteCount;
  final bool isUpvotedByCurrentUser;
  final List<IssueTimelineStep> timeline;

  CivicIssue copyWith({
    String? id,
    String? title,
    String? description,
    IssueCategory? category,
    IssueStatus? status,
    IssueSeverity? severity,
    IssueLocation? location,
    String? reporterId,
    String? reporterName,
    List<String>? attachmentUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    String? assignedDepartmentId,
    String? assignedStaffId,
    int? upvoteCount,
    bool? isUpvotedByCurrentUser,
    List<IssueTimelineStep>? timeline,
  }) {
    return CivicIssue(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      severity: severity ?? this.severity,
      location: location ?? this.location,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      assignedDepartmentId: assignedDepartmentId ?? this.assignedDepartmentId,
      assignedStaffId: assignedStaffId ?? this.assignedStaffId,
      upvoteCount: upvoteCount ?? this.upvoteCount,
      isUpvotedByCurrentUser:
          isUpvotedByCurrentUser ?? this.isUpvotedByCurrentUser,
      timeline: timeline ?? this.timeline,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CivicIssue &&
            other.id == id &&
            other.title == title &&
            other.description == description &&
            other.category == category &&
            other.status == status &&
            other.severity == severity &&
            other.location == location &&
            other.reporterId == reporterId &&
            other.reporterName == reporterName &&
            _listEquals(other.attachmentUrls, attachmentUrls) &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt &&
            other.resolvedAt == resolvedAt &&
            other.assignedDepartmentId == assignedDepartmentId &&
            other.assignedStaffId == assignedStaffId &&
            other.upvoteCount == upvoteCount &&
            other.isUpvotedByCurrentUser == isUpvotedByCurrentUser &&
            _listEquals(other.timeline, timeline);
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    category,
    status,
    severity,
    location,
    reporterId,
    reporterName,
    Object.hashAll(attachmentUrls),
    createdAt,
    updatedAt,
    resolvedAt,
    assignedDepartmentId,
    assignedStaffId,
    upvoteCount,
    isUpvotedByCurrentUser,
    Object.hashAll(timeline),
  );
}

/// Visual configuration metadata for each [IssueCategory].
@immutable
class CategoryConfig {
  const CategoryConfig({
    required this.category,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    required this.departmentName,
  });

  final IssueCategory category;
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final String departmentName;

  static const List<CategoryConfig> defaults = <CategoryConfig>[
    CategoryConfig(
      category: IssueCategory.roads,
      label: 'Roads',
      description: 'Potholes, pavements, road markings',
      icon: Icons.add_road_rounded,
      color: CityFixColors.secondaryAccent,
      departmentName: 'Public Works & Roads',
    ),
    CategoryConfig(
      category: IssueCategory.sanitation,
      label: 'Sanitation',
      description: 'Waste collection & public cleanliness',
      icon: Icons.delete_outline_rounded,
      color: CityFixColors.success,
      departmentName: 'Solid Waste Management',
    ),
    CategoryConfig(
      category: IssueCategory.drainage,
      label: 'Drainage',
      description: 'Waterlogging & storm drain faults',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF38BDF8),
      departmentName: 'Stormwater & Sewerage',
    ),
    CategoryConfig(
      category: IssueCategory.electricity,
      label: 'Electricity',
      description: 'Streetlights & electrical hazards',
      icon: Icons.bolt_rounded,
      color: CityFixColors.warning,
      departmentName: 'Municipal Lighting & Power',
    ),
    CategoryConfig(
      category: IssueCategory.safety,
      label: 'Safety',
      description: 'Open manholes & public safety risks',
      icon: Icons.shield_rounded,
      color: CityFixColors.critical,
      departmentName: 'Civic Safety & Enforcement',
    ),
    CategoryConfig(
      category: IssueCategory.others,
      label: 'Others',
      description: 'Parks, signage & general civic requests',
      icon: Icons.grid_view_rounded,
      color: CityFixColors.purpleAccent,
      departmentName: 'General Municipal Operations',
    ),
  ];

  static CategoryConfig forCategory(IssueCategory category) {
    for (final config in defaults) {
      if (config.category == category) {
        return config;
      }
    }
    return defaults.last;
  }
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
