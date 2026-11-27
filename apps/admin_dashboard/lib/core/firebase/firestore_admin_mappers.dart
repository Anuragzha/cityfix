import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import '../models/admin_category_rule.dart';
import '../models/admin_user_record.dart';

/// Parses Firestore [Timestamp], ISO strings, or epoch millis into [DateTime].
DateTime? dateTimeFromFirestore(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim());
  }
  return null;
}

/// Maps `issues/{issueId}` Firestore documents into [CivicIssue].
CivicIssue civicIssueFromFirestore(
  Map<String, dynamic> data, {
  required String documentId,
}) {
  final rawLocation =
      (data['location'] as Map?)?.cast<String, dynamic>() ??
      const <String, dynamic>{};
  final lat =
      (rawLocation['lat'] as num?)?.toDouble() ??
      IndiaBounds.defaultCenter.latitude;
  final lng =
      (rawLocation['lng'] as num?)?.toDouble() ??
      IndiaBounds.defaultCenter.longitude;

  final timelineRaw = data['timeline'] as List<dynamic>? ?? const <dynamic>[];
  final timeline = timelineRaw
      .whereType<Map<dynamic, dynamic>>()
      .map((entry) => timelineStepFromMap(entry.cast<String, dynamic>()))
      .toList();

  final attachments =
      (data['attachmentUrls'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toList();

  final createdAt = dateTimeFromFirestore(data['createdAt']) ?? DateTime.now();
  final updatedAt = dateTimeFromFirestore(data['updatedAt']) ?? createdAt;

  return CivicIssue(
    id: (data['issueId'] as String?)?.trim().isNotEmpty == true
        ? (data['issueId'] as String).trim()
        : documentId,
    title: (data['title'] as String?) ?? '',
    description: (data['description'] as String?) ?? '',
    category: IssueCategory.fromId((data['category'] as String?) ?? 'others'),
    status: IssueStatus.fromKey((data['status'] as String?) ?? 'submitted'),
    severity: IssueSeverity.fromKey((data['severity'] as String?) ?? 'medium'),
    location: IssueLocation(
      coordinates: IndiaBounds.clamp(LatLng(lat, lng)),
      addressLabel: rawLocation['addressLabel'] as String?,
      ward: rawLocation['ward'] as String?,
      city: rawLocation['city'] as String?,
      state: rawLocation['state'] as String?,
      pinCode: rawLocation['pinCode'] as String?,
      geohash: rawLocation['geohash'] as String?,
    ),
    reporterId: (data['reporterUid'] as String?) ?? '',
    reporterName: data['reporterName'] as String?,
    attachmentUrls: attachments,
    createdAt: createdAt,
    updatedAt: updatedAt,
    resolvedAt: dateTimeFromFirestore(data['resolvedAt']),
    assignedDepartmentId: data['assignedDepartmentId'] as String?,
    assignedStaffId: data['assignedStaffUid'] as String?,
    upvoteCount: (data['upvoteCount'] as num?)?.toInt() ?? 0,
    timeline: timeline,
  );
}

Map<String, dynamic> timelineStepToMap(IssueTimelineStep step) {
  return <String, dynamic>{
    'eventId': step.id,
    'toStatus': step.status.databaseKey,
    'title': step.title,
    if (step.note != null) 'note': step.note,
    if (step.timestamp != null)
      'createdAt': Timestamp.fromDate(step.timestamp!),
    'isCompleted': step.isCompleted,
    'isCurrent': step.isCurrent,
    if (step.actorName != null) 'actorName': step.actorName,
    if (step.actorRole != null) 'actorRole': step.actorRole,
  };
}

IssueTimelineStep timelineStepFromMap(Map<String, dynamic> data) {
  return IssueTimelineStep(
    id: (data['eventId'] as String?) ?? (data['id'] as String?) ?? 'step',
    status: IssueStatus.fromKey(
      (data['toStatus'] as String?) ??
          (data['status'] as String?) ??
          'submitted',
    ),
    title: (data['title'] as String?) ?? 'Updated',
    note: data['note'] as String?,
    timestamp: dateTimeFromFirestore(data['createdAt'] ?? data['timestamp']),
    isCompleted: (data['isCompleted'] as bool?) ?? false,
    isCurrent: (data['isCurrent'] as bool?) ?? false,
    actorName: data['actorName'] as String?,
    actorRole: data['actorRole'] as String?,
  );
}

AdminUserRole adminUserRoleFromKey(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'admin':
      return AdminUserRole.admin;
    case 'dispatcher':
      return AdminUserRole.dispatcher;
    case 'inspector':
      return AdminUserRole.inspector;
    default:
      return AdminUserRole.citizen;
  }
}

AdminUserStatus adminUserStatusFromKey(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'suspended':
      return AdminUserStatus.suspended;
    default:
      return AdminUserStatus.active;
  }
}

AdminUserRecord adminUserRecordFromMap(
  Map<String, dynamic> data, {
  required String documentId,
}) {
  return AdminUserRecord(
    uid: (data['uid'] as String?)?.trim().isNotEmpty == true
        ? (data['uid'] as String).trim()
        : documentId,
    displayName: (data['displayName'] as String?)?.trim().isNotEmpty == true
        ? (data['displayName'] as String).trim()
        : 'CityFix User',
    role: adminUserRoleFromKey(data['role'] as String?),
    accountStatus: adminUserStatusFromKey(data['accountStatus'] as String?),
    email: data['email'] as String?,
    phoneNumber: data['phoneNumber'] as String?,
    city: data['city'] as String?,
    state: data['state'] as String?,
    pinCode: data['pinCode'] as String?,
    departmentName: data['departmentName'] as String?,
    points: (data['points'] as num?)?.toInt() ?? 0,
    reportsCount: (data['reportsCount'] as num?)?.toInt() ?? 0,
    resolvedReportsCount: (data['resolvedReportsCount'] as num?)?.toInt() ?? 0,
    createdAt: dateTimeFromFirestore(data['createdAt']),
  );
}

Map<String, dynamic> adminUserRecordToMap(
  AdminUserRecord user, {
  bool includeCreatedAt = false,
}) {
  return <String, dynamic>{
    'uid': user.uid,
    'displayName': user.displayName,
    'role': user.role.name,
    'accountStatus': user.accountStatus.name,
    if (user.email != null) 'email': user.email,
    if (user.phoneNumber != null) 'phoneNumber': user.phoneNumber,
    if (user.city != null) 'city': user.city,
    if (user.state != null) 'state': user.state,
    if (user.pinCode != null) 'pinCode': user.pinCode,
    if (user.departmentName != null) 'departmentName': user.departmentName,
    'points': user.points,
    'reportsCount': user.reportsCount,
    'resolvedReportsCount': user.resolvedReportsCount,
    if (includeCreatedAt)
      'createdAt': user.createdAt != null
          ? Timestamp.fromDate(user.createdAt!)
          : FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

AdminCategoryRule adminCategoryRuleFromMap(
  Map<String, dynamic> data, {
  required String documentId,
}) {
  final baseCategory = IssueCategory.fromId(
    (data['baseCategory'] as String?) ?? documentId,
  );
  final fallbackConfig = CategoryConfig.forCategory(baseCategory);
  return AdminCategoryRule(
    id: (data['id'] as String?) ?? documentId,
    baseCategory: baseCategory,
    label: (data['label'] as String?) ?? fallbackConfig.label,
    description: (data['description'] as String?) ?? fallbackConfig.description,
    departmentName:
        (data['departmentName'] as String?) ?? fallbackConfig.departmentName,
    slaTargetHours: (data['slaTargetHours'] as num?)?.toInt() ?? 48,
    priorityWeight: (data['priorityWeight'] as num?)?.toDouble() ?? 3.0,
    icon: fallbackConfig.icon,
    color: fallbackConfig.color,
    isActive: (data['isActive'] as bool?) ?? true,
  );
}

Map<String, dynamic> adminCategoryRuleToMap(AdminCategoryRule rule) {
  return <String, dynamic>{
    'id': rule.id,
    'baseCategory': rule.baseCategory.id,
    'label': rule.label,
    'description': rule.description,
    'departmentName': rule.departmentName,
    'slaTargetHours': rule.slaTargetHours,
    'priorityWeight': rule.priorityWeight,
    'isActive': rule.isActive,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

AppNotification appNotificationFromMap(
  Map<String, dynamic> data, {
  required String documentId,
}) {
  return AppNotification(
    id: (data['notificationId'] as String?) ?? documentId,
    title: (data['title'] as String?) ?? 'Command Alert',
    body: (data['body'] as String?) ?? '',
    type: AppNotificationType.fromKey((data['type'] as String?) ?? 'system'),
    createdAt: dateTimeFromFirestore(data['createdAt']) ?? DateTime.now(),
    issueId: data['issueId'] as String?,
    isRead: (data['read'] as bool?) ?? false,
  );
}

ActivityLogItem activityLogFromMap(
  Map<String, dynamic> data, {
  required String documentId,
}) {
  final statusKey = data['status'] as String?;
  final severityKey = data['severity'] as String?;
  return ActivityLogItem(
    id: (data['activityId'] as String?) ?? documentId,
    title: (data['title'] as String?) ?? 'Activity recorded',
    subtitle: (data['subtitle'] as String?) ?? '',
    timestamp: dateTimeFromFirestore(data['timestamp']) ?? DateTime.now(),
    status: statusKey != null ? IssueStatus.fromKey(statusKey) : null,
    severity: severityKey != null ? IssueSeverity.fromKey(severityKey) : null,
    issueId: data['issueId'] as String?,
  );
}
