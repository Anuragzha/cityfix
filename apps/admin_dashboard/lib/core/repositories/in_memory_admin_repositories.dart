import 'dart:async';
import 'dart:math' as math;

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../models/admin_analytics_summary.dart';
import '../models/admin_category_rule.dart';
import '../models/admin_filter_state.dart';
import '../models/admin_user_record.dart';
import 'admin_analytics_repository.dart';
import 'admin_auth_repository.dart';
import 'admin_category_repository.dart';
import 'admin_issue_repository.dart';
import 'admin_notification_repository.dart';
import 'admin_user_repository.dart';

/// Empty-by-default local-session auth implementation for UI-phase verification.
class InMemoryAdminAuthRepository implements AdminAuthRepository {
  InMemoryAdminAuthRepository({AdminProfile? initialAdmin})
    : _currentAdmin = initialAdmin;

  final StreamController<AdminProfile?> _controller =
      StreamController<AdminProfile?>.broadcast();
  AdminProfile? _currentAdmin;

  @override
  AdminProfile? get currentAdmin => _currentAdmin;

  @override
  Stream<AdminProfile?> watchAuthState() => _controller.stream;

  @override
  Future<AdminProfile> signIn({
    required String email,
    required String password,
    String? displayName,
    String role = 'Admin',
    String? municipalityName,
    String? departmentName,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      throw ArgumentError('Enter a valid municipal email address.');
    }
    if (password.trim().length < 6) {
      throw ArgumentError('Password must be at least 6 characters.');
    }

    final derivedName = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : _deriveNameFromEmail(trimmedEmail);

    final profile = AdminProfile(
      uid: 'admin_${trimmedEmail.hashCode.abs()}',
      displayName: derivedName,
      role: role.trim().isEmpty ? 'Admin' : role.trim(),
      email: trimmedEmail,
      departmentName: departmentName?.trim().isNotEmpty == true
          ? departmentName!.trim()
          : 'Urban Operations Command',
      municipalityName: municipalityName?.trim().isNotEmpty == true
          ? municipalityName!.trim()
          : 'All India Command',
      isOnline: true,
    );

    _currentAdmin = profile;
    _controller.add(profile);
    return profile;
  }

  @override
  Future<void> signOut() async {
    _currentAdmin = null;
    _controller.add(null);
  }

  @override
  Future<AdminProfile> updateProfile(AdminProfile profile) async {
    _currentAdmin = profile;
    _controller.add(profile);
    return profile;
  }

  @override
  void dispose() {
    unawaited(_controller.close());
  }

  String _deriveNameFromEmail(String email) {
    final local = email.split('@').first;
    final parts = local
        .split(RegExp(r'[._\-]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
        .toList();
    return parts.isEmpty ? 'Administrator' : parts.join(' ');
  }
}

/// Empty-by-default issue repository storing only session or test records.
class InMemoryAdminIssueRepository implements AdminIssueRepository {
  InMemoryAdminIssueRepository({
    List<CivicIssue> initialIssues = const <CivicIssue>[],
    List<ActivityLogItem> initialActivities = const <ActivityLogItem>[],
  }) : _issues = List<CivicIssue>.from(initialIssues),
       _activities = List<ActivityLogItem>.from(initialActivities);

  final StreamController<List<CivicIssue>> _issuesController =
      StreamController<List<CivicIssue>>.broadcast();
  final StreamController<List<ActivityLogItem>> _activitiesController =
      StreamController<List<ActivityLogItem>>.broadcast();

  final List<CivicIssue> _issues;
  final List<ActivityLogItem> _activities;
  int _eventSeq = 0;

  @override
  List<CivicIssue> get currentIssues => List<CivicIssue>.unmodifiable(_issues);

  @override
  List<ActivityLogItem> get currentActivities =>
      List<ActivityLogItem>.unmodifiable(_activities);

  @override
  Stream<List<CivicIssue>> watchIssues() => _issuesController.stream;

  @override
  Stream<List<ActivityLogItem>> watchActivities() =>
      _activitiesController.stream;

  @override
  Future<CivicIssue?> getIssueById(String issueId) async {
    for (final issue in _issues) {
      if (issue.id == issueId) return issue;
    }
    return null;
  }

  @override
  Future<CivicIssue> createIssue(CivicIssue issue) async {
    _issues.insert(0, issue);
    _recordActivity(
      title: 'Issue reported: ${issue.title}',
      subtitle: issue.location.shortLabel,
      status: issue.status,
      severity: issue.severity,
      issueId: issue.id,
      timestamp: issue.createdAt,
    );
    _emitAll();
    return issue;
  }

  @override
  Future<CivicIssue> assignIssue({
    required String issueId,
    required String departmentId,
    String? staffId,
    int? targetSlaHours,
    String? note,
    required String actorName,
    required String actorRole,
  }) async {
    final index = _issues.indexWhere((i) => i.id == issueId);
    if (index < 0) {
      throw StateError('Issue $issueId was not found.');
    }

    final existing = _issues[index];
    final now = DateTime.now();
    final nextStatus = existing.status == IssueStatus.submitted
        ? IssueStatus.triaged
        : existing.status;

    final slaLabel = targetSlaHours != null ? ' • SLA ${targetSlaHours}h' : '';
    final staffLabel = staffId != null && staffId.trim().isNotEmpty
        ? ' -> ${staffId.trim()}'
        : '';
    final combinedNote = <String>[
      'Assigned to $departmentId$staffLabel$slaLabel',
      if (note != null && note.trim().isNotEmpty) note.trim(),
    ].join('\n');

    final updatedTimeline = _appendTimelineStep(
      existing.timeline,
      IssueTimelineStep(
        id: 'evt_${++_eventSeq}',
        status: nextStatus,
        title: 'Assigned to $departmentId',
        note: combinedNote,
        timestamp: now,
        isCompleted: false,
        isCurrent: true,
        actorName: actorName,
        actorRole: actorRole,
      ),
    );

    final updated = existing.copyWith(
      assignedDepartmentId: departmentId,
      assignedStaffId: staffId?.trim().isNotEmpty == true
          ? staffId!.trim()
          : existing.assignedStaffId,
      status: nextStatus,
      updatedAt: now,
      timeline: updatedTimeline,
    );

    _issues[index] = updated;
    _recordActivity(
      title: 'Assigned ${updated.id} to $departmentId',
      subtitle: updated.location.shortLabel,
      status: updated.status,
      severity: updated.severity,
      issueId: updated.id,
      timestamp: now,
    );
    _emitAll();
    return updated;
  }

  @override
  Future<CivicIssue> updateIssueStatus({
    required String issueId,
    required IssueStatus nextStatus,
    String? note,
    required String actorName,
    required String actorRole,
  }) async {
    final index = _issues.indexWhere((i) => i.id == issueId);
    if (index < 0) {
      throw StateError('Issue $issueId was not found.');
    }

    final existing = _issues[index];
    final now = DateTime.now();
    final isDone =
        nextStatus == IssueStatus.resolved || nextStatus == IssueStatus.closed;

    final updatedTimeline = _appendTimelineStep(
      existing.timeline,
      IssueTimelineStep(
        id: 'evt_${++_eventSeq}',
        status: nextStatus,
        title: nextStatus.timelineLabel,
        note: note?.trim().isNotEmpty == true ? note!.trim() : null,
        timestamp: now,
        isCompleted: isDone,
        isCurrent: !isDone,
        actorName: actorName,
        actorRole: actorRole,
      ),
    );

    final updated = existing.copyWith(
      status: nextStatus,
      updatedAt: now,
      resolvedAt: isDone ? (existing.resolvedAt ?? now) : existing.resolvedAt,
      timeline: updatedTimeline,
    );

    _issues[index] = updated;
    _recordActivity(
      title: '${updated.id} marked ${nextStatus.label}',
      subtitle: updated.location.shortLabel,
      status: nextStatus,
      severity: updated.severity,
      issueId: updated.id,
      timestamp: now,
    );
    _emitAll();
    return updated;
  }

  @override
  Future<CivicIssue> addAdminNote({
    required String issueId,
    required String note,
    required String actorName,
    required String actorRole,
  }) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Operational note cannot be empty.');
    }
    final index = _issues.indexWhere((i) => i.id == issueId);
    if (index < 0) {
      throw StateError('Issue $issueId was not found.');
    }

    final existing = _issues[index];
    final now = DateTime.now();
    final updatedTimeline = _appendTimelineStep(
      existing.timeline,
      IssueTimelineStep(
        id: 'evt_${++_eventSeq}',
        status: existing.status,
        title: 'Admin Note',
        note: trimmed,
        timestamp: now,
        isCompleted: existing.status.isCompleted,
        isCurrent: !existing.status.isCompleted,
        actorName: actorName,
        actorRole: actorRole,
      ),
    );

    final updated = existing.copyWith(
      updatedAt: now,
      timeline: updatedTimeline,
    );
    _issues[index] = updated;
    _recordActivity(
      title: 'Note added on ${updated.id}',
      subtitle: updated.location.shortLabel,
      status: updated.status,
      severity: updated.severity,
      issueId: updated.id,
      timestamp: now,
    );
    _emitAll();
    return updated;
  }

  List<IssueTimelineStep> _appendTimelineStep(
    List<IssueTimelineStep> current,
    IssueTimelineStep nextStep,
  ) {
    final normalized = current
        .map((step) => step.copyWith(isCompleted: true, isCurrent: false))
        .toList();
    normalized.add(nextStep);
    return normalized;
  }

  void _recordActivity({
    required String title,
    required String subtitle,
    required IssueStatus status,
    required IssueSeverity severity,
    required String issueId,
    required DateTime timestamp,
  }) {
    _activities.insert(
      0,
      ActivityLogItem(
        id: 'act_${++_eventSeq}',
        title: title,
        subtitle: subtitle,
        timestamp: timestamp,
        status: status,
        severity: severity,
        issueId: issueId,
      ),
    );
  }

  void _emitAll() {
    _issuesController.add(currentIssues);
    _activitiesController.add(currentActivities);
  }

  @override
  void dispose() {
    unawaited(_issuesController.close());
    unawaited(_activitiesController.close());
  }
}

/// Empty-by-default directory repository for citizen & staff accounts.
class InMemoryAdminUserRepository implements AdminUserRepository {
  InMemoryAdminUserRepository({
    List<AdminUserRecord> initialUsers = const <AdminUserRecord>[],
  }) : _users = List<AdminUserRecord>.from(initialUsers);

  final StreamController<List<AdminUserRecord>> _controller =
      StreamController<List<AdminUserRecord>>.broadcast();
  final List<AdminUserRecord> _users;

  @override
  List<AdminUserRecord> get currentUsers =>
      List<AdminUserRecord>.unmodifiable(_users);

  @override
  Stream<List<AdminUserRecord>> watchUsers() => _controller.stream;

  @override
  Future<AdminUserRecord?> getUserById(String uid) async {
    for (final user in _users) {
      if (user.uid == uid) return user;
    }
    return null;
  }

  @override
  Future<AdminUserRecord> upsertUser(AdminUserRecord user) async {
    final idx = _users.indexWhere((u) => u.uid == user.uid);
    if (idx >= 0) {
      _users[idx] = user;
    } else {
      _users.insert(0, user);
    }
    _controller.add(currentUsers);
    return user;
  }

  @override
  Future<AdminUserRecord> updateUserStatus({
    required String uid,
    required AdminUserStatus status,
  }) async {
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx < 0) {
      throw StateError('User $uid was not found.');
    }
    final updated = _users[idx].copyWith(accountStatus: status);
    _users[idx] = updated;
    _controller.add(currentUsers);
    return updated;
  }

  @override
  void dispose() {
    unawaited(_controller.close());
  }
}

/// Category rule repository seeded with the canonical 6 civic categories.
class InMemoryAdminCategoryRepository implements AdminCategoryRepository {
  InMemoryAdminCategoryRepository({List<AdminCategoryRule>? initialCategories})
    : _categories = List<AdminCategoryRule>.from(
        initialCategories ?? AdminCategoryRule.defaultRules,
      );

  final StreamController<List<AdminCategoryRule>> _controller =
      StreamController<List<AdminCategoryRule>>.broadcast();
  final List<AdminCategoryRule> _categories;

  @override
  List<AdminCategoryRule> get currentCategories =>
      List<AdminCategoryRule>.unmodifiable(_categories);

  @override
  Stream<List<AdminCategoryRule>> watchCategories() => _controller.stream;

  @override
  Future<AdminCategoryRule> saveCategory(AdminCategoryRule rule) async {
    final idx = _categories.indexWhere((c) => c.id == rule.id);
    if (idx >= 0) {
      _categories[idx] = rule;
    } else {
      _categories.add(rule);
    }
    _controller.add(currentCategories);
    return rule;
  }

  @override
  Future<AdminCategoryRule> toggleCategoryActive({
    required String categoryId,
    required bool isActive,
  }) async {
    final idx = _categories.indexWhere((c) => c.id == categoryId);
    if (idx < 0) {
      throw StateError('Category $categoryId was not found.');
    }
    final updated = _categories[idx].copyWith(isActive: isActive);
    _categories[idx] = updated;
    _controller.add(currentCategories);
    return updated;
  }

  @override
  void dispose() {
    unawaited(_controller.close());
  }
}

/// Deterministic analytics calculator operating solely on real issue data.
class LocalAdminAnalyticsRepository implements AdminAnalyticsRepository {
  const LocalAdminAnalyticsRepository();

  static const OfflineIndiaPinLookupService _pinLookup =
      OfflineIndiaPinLookupService();
  static final DateFormat _dayLabel = DateFormat('MMM d');

  @override
  AdminAnalyticsSummary computeSummary({
    required List<CivicIssue> issues,
    required List<AdminCategoryRule> categories,
  }) {
    if (issues.isEmpty) {
      return AdminAnalyticsSummary.empty();
    }

    var pending = 0;
    var inProgress = 0;
    var resolved = 0;
    var rejected = 0;

    final categoryCounts = <IssueCategory, int>{
      for (final c in IssueCategory.values) c: 0,
    };
    final severityCounts = <IssueSeverity, int>{
      for (final s in IssueSeverity.values) s: 0,
    };

    var resolutionHoursTotal = 0.0;
    var resolvedWithDuration = 0;
    var slaCompliantCount = 0;

    final slaByCategory = <IssueCategory, int>{
      for (final rule in categories) rule.baseCategory: rule.slaTargetHours,
    };

    final hotspotGroups = <String, List<CivicIssue>>{};
    final stateGroups = <String, List<CivicIssue>>{};
    final cityGroups = <String, List<CivicIssue>>{};
    final dailyBuckets = <DateTime, int>{};

    for (final issue in issues) {
      categoryCounts[issue.category] =
          (categoryCounts[issue.category] ?? 0) + 1;
      severityCounts[issue.severity] =
          (severityCounts[issue.severity] ?? 0) + 1;

      if (issue.status == IssueStatus.rejected) {
        rejected++;
      } else if (issue.status.isCompleted) {
        resolved++;
        final resolvedAt = issue.resolvedAt ?? issue.updatedAt;
        final hours = math.max(
          0.0,
          resolvedAt.difference(issue.createdAt).inMinutes / 60.0,
        );
        resolutionHoursTotal += hours;
        resolvedWithDuration++;
        final slaTarget = slaByCategory[issue.category] ?? 48;
        if (hours <= slaTarget) {
          slaCompliantCount++;
        }
      } else if (issue.status == IssueStatus.inProgress) {
        inProgress++;
      } else {
        pending++;
      }

      final dayKey = DateTime(
        issue.createdAt.year,
        issue.createdAt.month,
        issue.createdAt.day,
      );
      dailyBuckets[dayKey] = (dailyBuckets[dayKey] ?? 0) + 1;

      final resolvedPin = issue.location.pinCode != null
          ? _pinLookup.resolvePinSync(issue.location.pinCode!)
          : null;
      final stateName = issue.location.state?.trim().isNotEmpty == true
          ? issue.location.state!.trim()
          : resolvedPin?.state.name ?? 'India';
      final cityName = issue.location.city?.trim().isNotEmpty == true
          ? issue.location.city!.trim()
          : resolvedPin?.city ?? stateName;
      final pinKey = issue.location.pinCode?.trim().isNotEmpty == true
          ? issue.location.pinCode!.trim()
          : '';
      final hotspotKey = '$cityName|$stateName|$pinKey';

      hotspotGroups.putIfAbsent(hotspotKey, () => <CivicIssue>[]).add(issue);
      stateGroups.putIfAbsent(stateName, () => <CivicIssue>[]).add(issue);
      cityGroups
          .putIfAbsent('$cityName|$stateName', () => <CivicIssue>[])
          .add(issue);
    }

    final avgHours = resolvedWithDuration > 0
        ? resolutionHoursTotal / resolvedWithDuration
        : 0.0;
    final slaPercent = resolvedWithDuration > 0
        ? (slaCompliantCount / resolvedWithDuration) * 100.0
        : 0.0;

    final donutSegments = <ChartSegment>[
      for (final config in CategoryConfig.defaults)
        ChartSegment(
          label: config.label,
          value: (categoryCounts[config.category] ?? 0).toDouble(),
          color: config.color,
        ),
    ];

    final categoryBars = <BarChartEntry>[
      for (final config in CategoryConfig.defaults)
        BarChartEntry(
          label: config.label,
          value: (categoryCounts[config.category] ?? 0).toDouble(),
          color: config.color,
        ),
    ];

    final sortedDays = dailyBuckets.keys.toList()..sort();
    final trendPoints = sortedDays
        .map(
          (day) => TrendChartPoint(
            label: _dayLabel.format(day),
            value: (dailyBuckets[day] ?? 0).toDouble(),
          ),
        )
        .toList();

    final hotspots = _buildHotspots(hotspotGroups);
    final stateDistribution = _buildDistribution(stateGroups, isState: true);
    final cityDistribution = _buildDistribution(cityGroups, isState: false);

    return AdminAnalyticsSummary(
      totalIssues: issues.length,
      pendingCount: pending,
      inProgressCount: inProgress,
      resolvedCount: resolved,
      rejectedCount: rejected,
      averageResolutionHours: avgHours,
      slaCompliancePercent: slaPercent,
      categoryCounts: categoryCounts,
      severityCounts: severityCounts,
      categoryDonutSegments: donutSegments,
      categoryBars: categoryBars,
      trendPoints: trendPoints,
      hotspots: hotspots,
      stateDistribution: stateDistribution,
      cityDistribution: cityDistribution,
    );
  }

  List<RegionalHotspotMetric> _buildHotspots(
    Map<String, List<CivicIssue>> groups,
  ) {
    final result = <RegionalHotspotMetric>[];
    for (final entry in groups.entries) {
      final list = entry.value;
      final parts = entry.key.split('|');
      final city = parts[0];
      final state = parts[1];
      final pin = parts[2].isEmpty ? null : parts[2];

      var latSum = 0.0;
      var lngSum = 0.0;
      var openCount = 0;
      var highCritCount = 0;
      var score = 0.0;
      var highestSeverity = IssueSeverity.low;
      final catCounts = <IssueCategory, int>{};

      for (final issue in list) {
        latSum += issue.location.coordinates.latitude;
        lngSum += issue.location.coordinates.longitude;
        if (!issue.status.isCompleted && issue.status != IssueStatus.rejected) {
          openCount++;
        }
        if (issue.severity == IssueSeverity.high ||
            issue.severity == IssueSeverity.critical) {
          highCritCount++;
        }
        if (issue.severity.weight > highestSeverity.weight) {
          highestSeverity = issue.severity;
        }
        final statusMult = issue.status.isCompleted ? 0.35 : 1.0;
        score += issue.severity.weight * statusMult;
        catCounts[issue.category] = (catCounts[issue.category] ?? 0) + 1;
      }

      var dominant = list.first.category;
      var maxCatCount = -1;
      for (final cEntry in catCounts.entries) {
        if (cEntry.value > maxCatCount) {
          maxCatCount = cEntry.value;
          dominant = cEntry.key;
        }
      }

      result.add(
        RegionalHotspotMetric(
          key: entry.key,
          title: pin != null ? '$city ($pin)' : city,
          subtitle: '$state • ${dominant.label} focus',
          coordinates: IndiaBounds.clamp(
            LatLng(latSum / list.length, lngSum / list.length),
          ),
          totalCount: list.length,
          openCount: openCount,
          criticalOrHighCount: highCritCount,
          priorityScore: score,
          dominantCategory: dominant,
          highestSeverity: highestSeverity,
          cityName: city,
          stateName: state,
          pinCode: pin,
        ),
      );
    }

    result.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return result;
  }

  List<RegionalDistributionMetric> _buildDistribution(
    Map<String, List<CivicIssue>> groups, {
    required bool isState,
  }) {
    final rows = <RegionalDistributionMetric>[];
    for (final entry in groups.entries) {
      final list = entry.value;
      var open = 0;
      var resolved = 0;
      var highCrit = 0;
      var latSum = 0.0;
      var lngSum = 0.0;

      for (final issue in list) {
        latSum += issue.location.coordinates.latitude;
        lngSum += issue.location.coordinates.longitude;
        if (issue.status.isCompleted) {
          resolved++;
        } else if (issue.status != IssueStatus.rejected) {
          open++;
        }
        if (issue.severity == IssueSeverity.high ||
            issue.severity == IssueSeverity.critical) {
          highCrit++;
        }
      }

      final displayName = isState ? entry.key : entry.key.split('|').first;
      final code = isState
          ? (_findStateCode(displayName) ?? displayName)
          : entry.key.split('|').last;

      rows.add(
        RegionalDistributionMetric(
          name: displayName,
          code: code,
          totalCount: list.length,
          openCount: open,
          resolvedCount: resolved,
          criticalOrHighCount: highCrit,
          coordinates: IndiaBounds.clamp(
            LatLng(latSum / list.length, lngSum / list.length),
          ),
        ),
      );
    }

    rows.sort((a, b) => b.totalCount.compareTo(a.totalCount));
    return rows;
  }

  String? _findStateCode(String nameOrCode) {
    final normalized = nameOrCode.trim().toLowerCase();
    for (final state in OfflineIndiaPinLookupService.allStates) {
      if (state.code.toLowerCase() == normalized ||
          state.name.toLowerCase() == normalized) {
        return state.code;
      }
    }
    return null;
  }

  @override
  Future<AdminAnalyticsSummary> fetchSummary({
    required List<CivicIssue> issues,
    required List<AdminCategoryRule> categories,
    required AdminFilterState filter,
  }) async {
    final filtered = filter.apply(issues);
    return computeSummary(issues: filtered, categories: categories);
  }
}

/// Empty-by-default notification inbox repository.
class InMemoryAdminNotificationRepository
    implements AdminNotificationRepository {
  InMemoryAdminNotificationRepository({
    List<AppNotification> initialNotifications = const <AppNotification>[],
  }) : _notifications = List<AppNotification>.from(initialNotifications);

  final StreamController<List<AppNotification>> _controller =
      StreamController<List<AppNotification>>.broadcast();
  final List<AppNotification> _notifications;

  @override
  List<AppNotification> get currentNotifications =>
      List<AppNotification>.unmodifiable(_notifications);

  @override
  Stream<List<AppNotification>> watchNotifications() => _controller.stream;

  @override
  Future<void> pushNotification(AppNotification notification) async {
    _notifications.insert(0, notification);
    _controller.add(currentNotifications);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx < 0) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    _controller.add(currentNotifications);
  }

  @override
  Future<void> markAllAsRead() async {
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    _controller.add(currentNotifications);
  }

  @override
  void dispose() {
    unawaited(_controller.close());
  }
}
