import 'dart:convert';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:intl/intl.dart';

import 'admin_analytics_summary.dart';
import 'admin_filter_state.dart';

/// Pre-configured analytical report templates for municipal administrators.
enum AdminReportTemplate {
  executiveSummary(
    id: 'executive_summary',
    title: 'Executive Operations Summary',
    description:
        'KPI rollup, status distribution, and filtered civic issue register.',
  ),
  slaAudit(
    id: 'sla_audit',
    title: 'SLA & Resolution Audit',
    description:
        'Resolution turnaround times, active backlog, and pending assignments.',
  ),
  regionalHotspots(
    id: 'regional_hotspots',
    title: 'Regional Priority & Hotspot Brief',
    description:
        'State, city, and PIN-code concentration hotspots ranked by severity.',
  ),
  categoryWorkload(
    id: 'category_workload',
    title: 'Department & Category Workload',
    description:
        'Category distribution across civic departments and open queues.',
  );

  const AdminReportTemplate({
    required this.id,
    required this.title,
    required this.description,
  });

  final String id;
  final String title;
  final String description;
}

/// Export payload format options supported in Reports & Insights.
enum AdminExportFormat {
  csv('CSV'),
  json('JSON');

  const AdminExportFormat(this.label);
  final String label;
}

/// Deterministic structured CSV and JSON generator for filtered admin reports.
abstract final class AdminReportBuilder {
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd HH:mm');

  static String buildExport({
    required AdminReportTemplate template,
    required AdminExportFormat format,
    required AdminFilterState filter,
    required List<CivicIssue> issues,
    required AdminAnalyticsSummary summary,
    DateTime? generatedAt,
  }) {
    final timestamp = generatedAt ?? DateTime.now();
    switch (format) {
      case AdminExportFormat.csv:
        return _buildCsv(
          template: template,
          filter: filter,
          issues: issues,
          summary: summary,
          generatedAt: timestamp,
        );
      case AdminExportFormat.json:
        return _buildJson(
          template: template,
          filter: filter,
          issues: issues,
          summary: summary,
          generatedAt: timestamp,
        );
    }
  }

  static String _buildCsv({
    required AdminReportTemplate template,
    required AdminFilterState filter,
    required List<CivicIssue> issues,
    required AdminAnalyticsSummary summary,
    required DateTime generatedAt,
  }) {
    final buffer = StringBuffer()
      ..writeln('# Report Template,${_escapeCsv(template.title)}')
      ..writeln('# Scope,${_escapeCsv(filter.scopeLabel)}')
      ..writeln('# Date Window,${_escapeCsv(filter.dateRange.label)}')
      ..writeln('# Generated At,${_escapeCsv(_isoDate.format(generatedAt))}')
      ..writeln(
        '# Summary,Total=${summary.totalIssues},Pending=${summary.pendingCount},InProgress=${summary.inProgressCount},Resolved=${summary.resolvedCount}',
      );

    if (template == AdminReportTemplate.regionalHotspots) {
      buffer.writeln(
        'hotspot,city,state,pin_code,total_issues,open_issues,high_or_critical,priority_score,dominant_category',
      );
      for (final hotspot in summary.hotspots) {
        buffer.writeln(
          <String>[
            _escapeCsv(hotspot.title),
            _escapeCsv(hotspot.cityName ?? ''),
            _escapeCsv(hotspot.stateName ?? ''),
            _escapeCsv(hotspot.pinCode ?? ''),
            '${hotspot.totalCount}',
            '${hotspot.openCount}',
            '${hotspot.criticalOrHighCount}',
            hotspot.priorityScore.toStringAsFixed(1),
            _escapeCsv(hotspot.dominantCategory.label),
          ].join(','),
        );
      }
      return buffer.toString().trimRight();
    }

    buffer.writeln(
      'issue_id,title,category,status,severity,city,state,pin_code,department,staff,upvotes,created_at,updated_at',
    );
    for (final issue in issues) {
      buffer.writeln(
        <String>[
          _escapeCsv(issue.id),
          _escapeCsv(issue.title),
          _escapeCsv(issue.category.label),
          _escapeCsv(issue.status.label),
          _escapeCsv(issue.severity.label),
          _escapeCsv(issue.location.city ?? ''),
          _escapeCsv(issue.location.state ?? ''),
          _escapeCsv(issue.location.pinCode ?? ''),
          _escapeCsv(issue.assignedDepartmentId ?? ''),
          _escapeCsv(issue.assignedStaffId ?? ''),
          '${issue.upvoteCount}',
          _escapeCsv(_isoDate.format(issue.createdAt)),
          _escapeCsv(_isoDate.format(issue.updatedAt)),
        ].join(','),
      );
    }
    return buffer.toString().trimRight();
  }

  static String _buildJson({
    required AdminReportTemplate template,
    required AdminFilterState filter,
    required List<CivicIssue> issues,
    required AdminAnalyticsSummary summary,
    required DateTime generatedAt,
  }) {
    final payload = <String, Object?>{
      'template': template.id,
      'templateTitle': template.title,
      'generatedAt': generatedAt.toIso8601String(),
      'scope': <String, Object?>{
        'label': filter.scopeLabel,
        'stateCode': filter.selectedStateCode,
        'cityName': filter.selectedCityName,
        'pinCodes': filter.selectedPinCodes,
        'dateRange': filter.dateRange.label,
      },
      'summary': <String, Object?>{
        'totalIssues': summary.totalIssues,
        'pendingCount': summary.pendingCount,
        'inProgressCount': summary.inProgressCount,
        'resolvedCount': summary.resolvedCount,
        'rejectedCount': summary.rejectedCount,
        'averageResolutionHours': summary.averageResolutionHours,
        'slaCompliancePercent': summary.slaCompliancePercent,
      },
      'hotspots': summary.hotspots
          .map(
            (h) => <String, Object?>{
              'title': h.title,
              'city': h.cityName,
              'state': h.stateName,
              'pinCode': h.pinCode,
              'totalCount': h.totalCount,
              'openCount': h.openCount,
              'criticalOrHighCount': h.criticalOrHighCount,
              'priorityScore': h.priorityScore,
              'dominantCategory': h.dominantCategory.id,
            },
          )
          .toList(),
      'issues': issues
          .map(
            (issue) => <String, Object?>{
              'id': issue.id,
              'title': issue.title,
              'category': issue.category.id,
              'status': issue.status.databaseKey,
              'severity': issue.severity.databaseKey,
              'location': <String, Object?>{
                'address': issue.location.addressLabel,
                'ward': issue.location.ward,
                'city': issue.location.city,
                'state': issue.location.state,
                'pinCode': issue.location.pinCode,
                'lat': issue.location.coordinates.latitude,
                'lng': issue.location.coordinates.longitude,
              },
              'assignedDepartmentId': issue.assignedDepartmentId,
              'assignedStaffId': issue.assignedStaffId,
              'upvoteCount': issue.upvoteCount,
              'createdAt': issue.createdAt.toIso8601String(),
              'updatedAt': issue.updatedAt.toIso8601String(),
              'resolvedAt': issue.resolvedAt?.toIso8601String(),
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static String _escapeCsv(String value) {
    final sanitized = value.replaceAll('"', '""');
    if (sanitized.contains(',') ||
        sanitized.contains('"') ||
        sanitized.contains('\n')) {
      return '"$sanitized"';
    }
    return sanitized;
  }
}
