import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/citizen_models.dart';
import '../repositories/issue_repository.dart';
import '../utils/image_compression.dart';
import 'firestore_mappers.dart';

/// Live Cloud Firestore implementation of [IssueRepository] storing compressed
/// inline image attachments (Option 3) without requiring Blaze Storage.
class FirestoreIssueRepository implements IssueRepository {
  FirestoreIssueRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance {
    _bindStream(_auth.currentUser);
    _authSub = _auth.authStateChanges().listen(_bindStream);
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final StreamController<List<CivicIssue>> _controller =
      StreamController<List<CivicIssue>>.broadcast();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _issuesSub;
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _commentSubs =
      <String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>{};

  List<CivicIssue> _issues = const <CivicIssue>[];
  final Map<String, List<IssueComment>> _comments =
      <String, List<IssueComment>>{};

  CollectionReference<Map<String, dynamic>> get _issuesRef =>
      _firestore.collection('issues');

  @override
  List<CivicIssue> get currentIssues => List<CivicIssue>.unmodifiable(_issues);

  @override
  Stream<List<CivicIssue>> watchIssues() => _controller.stream;

  void _emitIssues() {
    if (!_controller.isClosed) {
      _controller.add(List<CivicIssue>.unmodifiable(_issues));
    }
  }

  void _bindStream(User? user) {
    unawaited(_issuesSub?.cancel());
    _issuesSub = null;

    if (user == null) {
      _issues = const <CivicIssue>[];
      _comments.clear();
      for (final sub in _commentSubs.values) {
        unawaited(sub.cancel());
      }
      _commentSubs.clear();
      _emitIssues();
      return;
    }

    _issuesSub = _issuesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
          final currentUid = _auth.currentUser?.uid;
          _issues = snapshot.docs
              .map(
                (doc) => civicIssueFromMap(
                  doc.data(),
                  documentId: doc.id,
                  currentUid: currentUid,
                ),
              )
              .toList();
          _emitIssues();
        }, onError: (Object _) {});
  }

  @override
  CivicIssue? getIssueById(String issueId) {
    for (final issue in _issues) {
      if (issue.id == issueId) return issue;
    }
    return null;
  }

  /// Encodes picked issue photos as compressed JPEG data URIs stored inline
  /// in Firestore (safely under the 1 MB document limit) without Blaze Storage.
  Future<List<String>> uploadMediaAttachments({
    required String issueId,
    required List<PickedIssueMedia> mediaItems,
  }) async {
    final urls = <String>[];
    var totalBase64Length = 0;

    for (final media in mediaItems.take(3)) {
      final bytes = media.bytes;
      if (bytes == null || bytes.isEmpty) {
        urls.add(media.id);
        continue;
      }

      final compressed = bytes.length <= kMaxIssueImageBytes
          ? bytes
          : compressForFirestore(bytes);
      final dataUri = encodeJpegDataUri(compressed);

      if (totalBase64Length + dataUri.length <= 650000) {
        urls.add(dataUri);
        totalBase64Length += dataUri.length;
      }
    }
    return urls;
  }

  /// Generates a clean readable CityFix ID (`CF-<timestamp suffix>`).
  String generateIssueId() {
    final stamp = DateTime.now().millisecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    return 'CF-${stamp.substring(stamp.length > 6 ? stamp.length - 6 : 0)}';
  }

  @override
  Future<CivicIssue> createIssue({
    required String title,
    required String description,
    required IssueCategory category,
    required IssueSeverity severity,
    required IssueLocation location,
    required String reporterId,
    String? reporterName,
    List<String> attachmentUrls = const <String>[],
    String? preGeneratedIssueId,
  }) async {
    final uid = _auth.currentUser?.uid ?? reporterId;
    final issueId = preGeneratedIssueId ?? generateIssueId();
    final now = DateTime.now();
    final categoryConfig = CategoryConfig.forCategory(category);

    final timeline = <IssueTimelineStep>[
      IssueTimelineStep(
        id: '${issueId}_step_1',
        status: IssueStatus.submitted,
        title: 'Reported',
        note: 'Submitted for ${categoryConfig.departmentName} review.',
        timestamp: now,
        isCompleted: true,
        actorName: reporterName,
        actorRole: 'Citizen',
      ),
      const IssueTimelineStep(
        id: 'step_in_progress',
        status: IssueStatus.inProgress,
        title: 'In Progress',
        note: 'Awaiting municipal inspection and crew dispatch.',
        isCurrent: true,
      ),
      const IssueTimelineStep(
        id: 'step_resolved',
        status: IssueStatus.resolved,
        title: 'Resolved',
      ),
    ];

    final docRef = _issuesRef.doc(issueId);
    final payload = <String, dynamic>{
      'issueId': issueId,
      'reporterUid': uid,
      if (reporterName != null && reporterName.trim().isNotEmpty)
        'reporterName': reporterName.trim(),
      'category': category.id,
      'title': title.trim(),
      'description': description.trim(),
      'severity': severity.databaseKey,
      'status': IssueStatus.submitted.databaseKey,
      'location': <String, dynamic>{
        'lat': location.coordinates.latitude,
        'lng': location.coordinates.longitude,
        if (location.geohash != null) 'geohash': location.geohash,
        if (location.addressLabel != null)
          'addressLabel': location.addressLabel,
        if (location.ward != null) 'ward': location.ward,
        if (location.city != null) 'city': location.city,
        if (location.state != null) 'state': location.state,
        if (location.pinCode != null) 'pinCode': location.pinCode,
      },
      'attachmentUrls': attachmentUrls,
      'assignedDepartmentId': categoryConfig.departmentName,
      'assignedStaffUid': null,
      'upvoteCount': 0,
      'upvotedBy': const <String>[],
      'timeline': timeline.map(timelineStepToMap).toList(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'resolvedAt': null,
    };

    await docRef.set(payload);
    await docRef
        .collection('timeline')
        .doc('${issueId}_step_1')
        .set(<String, dynamic>{
          'eventId': '${issueId}_step_1',
          'actorUid': uid,
          'actorRole': 'citizen',
          'fromStatus': null,
          'toStatus': IssueStatus.submitted.databaseKey,
          'note': 'Submitted for ${categoryConfig.departmentName} review.',
          'createdAt': FieldValue.serverTimestamp(),
        });

    final created = CivicIssue(
      id: issueId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      status: IssueStatus.submitted,
      severity: severity,
      location: location,
      reporterId: uid,
      reporterName: reporterName,
      attachmentUrls: attachmentUrls,
      assignedDepartmentId: categoryConfig.departmentName,
      createdAt: now,
      updatedAt: now,
      timeline: timeline,
    );

    if (!_issues.any((item) => item.id == created.id)) {
      _issues = <CivicIssue>[created, ..._issues];
      _emitIssues();
    }
    return created;
  }

  @override
  Future<CivicIssue?> toggleUpvote({
    required String issueId,
    required String userId,
  }) async {
    final uid = _auth.currentUser?.uid ?? userId;
    final docRef = _issuesRef.doc(issueId);

    final updated = await _firestore.runTransaction<CivicIssue?>((tx) async {
      final snapshot = await tx.get(docRef);
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;

      final upvotedBy =
          (data['upvotedBy'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<String>()
              .toList();
      final alreadyUpvoted = upvotedBy.contains(uid);
      final currentCount =
          (data['upvoteCount'] as num?)?.toInt() ?? upvotedBy.length;
      final nextCount = alreadyUpvoted
          ? (currentCount > 0 ? currentCount - 1 : 0)
          : currentCount + 1;

      tx.update(docRef, <String, dynamic>{
        'upvotedBy': alreadyUpvoted
            ? FieldValue.arrayRemove(<String>[uid])
            : FieldValue.arrayUnion(<String>[uid]),
        'upvoteCount': nextCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final parsed = civicIssueFromMap(
        data,
        documentId: snapshot.id,
        currentUid: uid,
      );
      return parsed.copyWith(
        upvoteCount: nextCount,
        isUpvotedByCurrentUser: !alreadyUpvoted,
        updatedAt: DateTime.now(),
      );
    });

    if (updated != null) {
      _issues = _issues
          .map((item) => item.id == issueId ? updated : item)
          .toList();
      _emitIssues();
    }
    return updated;
  }

  /// Watches community comments for [issueId] in real time.
  Stream<List<IssueComment>> watchComments(String issueId) {
    return _issuesRef
        .doc(issueId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map(
                (doc) => issueCommentFromMap(
                  doc.data(),
                  documentId: doc.id,
                  issueId: issueId,
                ),
              )
              .toList();
          _comments[issueId] = list;
          return list;
        });
  }

  @override
  List<IssueComment> getComments(String issueId) {
    return List<IssueComment>.unmodifiable(
      _comments[issueId] ?? const <IssueComment>[],
    );
  }

  @override
  Future<IssueComment> addComment({
    required String issueId,
    required String authorId,
    required String authorName,
    required String message,
  }) async {
    final uid = _auth.currentUser?.uid ?? authorId;
    final cleanName = authorName.trim().isNotEmpty
        ? authorName.trim()
        : 'Citizen';
    final trimmed = message.trim();
    final commentRef = _issuesRef.doc(issueId).collection('comments').doc();
    final now = DateTime.now();

    await commentRef.set(<String, dynamic>{
      'commentId': commentRef.id,
      'issueId': issueId,
      'authorUid': uid,
      'authorName': cleanName,
      'message': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final created = IssueComment(
      id: commentRef.id,
      issueId: issueId,
      authorId: uid,
      authorName: cleanName,
      message: trimmed,
      createdAt: now,
    );
    final nextList = <IssueComment>[
      created,
      ...(_comments[issueId] ?? const <IssueComment>[]),
    ];
    _comments[issueId] = nextList;
    return created;
  }

  @override
  Future<void> clearSessionIssues() async {
    // Firestore records belong to the cloud backend; clear local cache on sign-out.
    _issues = const <CivicIssue>[];
    _comments.clear();
    _emitIssues();
  }

  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_issuesSub?.cancel());
    for (final sub in _commentSubs.values) {
      unawaited(sub.cancel());
    }
    _commentSubs.clear();
    unawaited(_controller.close());
  }
}
