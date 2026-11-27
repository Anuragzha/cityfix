import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import '../models/citizen_models.dart';

/// Converts Firestore [Timestamp], ISO strings, or epoch millis into [DateTime].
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

/// Maps a Firestore `users/{uid}` document into a [CitizenProfile].
CitizenProfile citizenProfileFromMap(
  Map<String, dynamic> data, {
  required String uid,
}) {
  return CitizenProfile(
    uid: (data['uid'] as String?)?.trim().isNotEmpty == true
        ? (data['uid'] as String).trim()
        : uid,
    displayName: (data['displayName'] as String?)?.trim().isNotEmpty == true
        ? (data['displayName'] as String).trim()
        : 'Citizen',
    email: data['email'] as String?,
    phoneNumber: data['phoneNumber'] as String?,
    avatarUrl: data['avatarUrl'] as String?,
    city: data['city'] as String?,
    state: data['state'] as String?,
    pinCode: data['pinCode'] as String?,
    points: (data['points'] as num?)?.toInt() ?? 0,
    reportsCount: (data['reportsCount'] as num?)?.toInt() ?? 0,
    resolvedReportsCount: (data['resolvedReportsCount'] as num?)?.toInt() ?? 0,
    badgeTitle: data['badgeTitle'] as String?,
    createdAt: dateTimeFromFirestore(data['createdAt']),
  );
}

/// Serializes [CitizenProfile] into Firestore `users/{uid}` fields.
Map<String, dynamic> citizenProfileToMap(
  CitizenProfile profile, {
  bool includeCreatedAt = false,
}) {
  return <String, dynamic>{
    'uid': profile.uid,
    'role': 'citizen',
    'accountStatus': 'active',
    'displayName': profile.displayName.trim(),
    if (profile.email != null) 'email': profile.email,
    if (profile.phoneNumber != null) 'phoneNumber': profile.phoneNumber,
    if (profile.avatarUrl != null) 'avatarUrl': profile.avatarUrl,
    if (profile.city != null) 'city': profile.city,
    if (profile.state != null) 'state': profile.state,
    if (profile.pinCode != null) 'pinCode': profile.pinCode,
    'points': profile.points,
    'reportsCount': profile.reportsCount,
    'resolvedReportsCount': profile.resolvedReportsCount,
    if (profile.badgeTitle != null) 'badgeTitle': profile.badgeTitle,
    if (includeCreatedAt)
      'createdAt': profile.createdAt != null
          ? Timestamp.fromDate(profile.createdAt!)
          : FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

/// Maps a Firestore `issues/{issueId}` document into [CivicIssue].
CivicIssue civicIssueFromMap(
  Map<String, dynamic> data, {
  required String documentId,
  String? currentUid,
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

  final upvotedBy = (data['upvotedBy'] as List<dynamic>? ?? const <dynamic>[])
      .whereType<String>()
      .toList();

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
    upvoteCount: (data['upvoteCount'] as num?)?.toInt() ?? upvotedBy.length,
    isUpvotedByCurrentUser:
        currentUid != null && upvotedBy.contains(currentUid),
    timeline: timeline,
  );
}

/// Serializes [IssueTimelineStep] to Firestore map representation.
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

/// Deserializes [IssueTimelineStep] from Firestore map data.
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

/// Deserializes `issues/{issueId}/comments/{commentId}` into [IssueComment].
IssueComment issueCommentFromMap(
  Map<String, dynamic> data, {
  required String documentId,
  required String issueId,
}) {
  return IssueComment(
    id: (data['commentId'] as String?) ?? documentId,
    issueId: (data['issueId'] as String?) ?? issueId,
    authorId: (data['authorUid'] as String?) ?? '',
    authorName: (data['authorName'] as String?) ?? 'Citizen',
    message: (data['message'] as String?) ?? '',
    createdAt: dateTimeFromFirestore(data['createdAt']) ?? DateTime.now(),
  );
}

/// Deserializes `notifications/{notificationId}` into [AppNotification].
AppNotification appNotificationFromMap(
  Map<String, dynamic> data, {
  required String documentId,
}) {
  return AppNotification(
    id: (data['notificationId'] as String?) ?? documentId,
    title: (data['title'] as String?) ?? 'CityFix Update',
    body: (data['body'] as String?) ?? '',
    type: AppNotificationType.fromKey((data['type'] as String?) ?? 'system'),
    createdAt: dateTimeFromFirestore(data['createdAt']) ?? DateTime.now(),
    issueId: data['issueId'] as String?,
    isRead: (data['read'] as bool?) ?? false,
  );
}
