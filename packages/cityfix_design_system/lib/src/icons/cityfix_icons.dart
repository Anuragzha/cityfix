import 'package:flutter/material.dart';

import '../models/issue_models.dart';
import '../tokens/cityfix_colors.dart';

/// Consistent `Icons.*_rounded` icon and color mappings for CityFix.
abstract final class CityFixIcons {
  // Navigation icons (Citizen mobile + Admin web)
  static const IconData home = Icons.home_rounded;
  static const IconData map = Icons.map_rounded;
  static const IconData report = Icons.add_circle_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData alerts = Icons.notifications_rounded;
  static const IconData profile = Icons.person_rounded;
  static const IconData dashboard = Icons.dashboard_rounded;
  static const IconData issues = Icons.assignment_rounded;
  static const IconData analytics = Icons.bar_chart_rounded;
  static const IconData users = Icons.group_rounded;
  static const IconData intelligence = Icons.insights_rounded;
  static const IconData settings = Icons.settings_rounded;

  // Utility & form action icons
  static const IconData search = Icons.search_rounded;
  static const IconData filter = Icons.tune_rounded;
  static const IconData location = Icons.location_on_rounded;
  static const IconData myLocation = Icons.my_location_rounded;
  static const IconData pinCode = Icons.pin_drop_rounded;
  static const IconData camera = Icons.photo_camera_rounded;
  static const IconData gallery = Icons.photo_library_rounded;
  static const IconData upvote = Icons.thumb_up_rounded;
  static const IconData share = Icons.share_rounded;
  static const IconData calendar = Icons.calendar_today_rounded;
  static const IconData chevronRight = Icons.chevron_right_rounded;
  static const IconData back = Icons.arrow_back_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData check = Icons.check_circle_rounded;
  static const IconData warning = Icons.warning_amber_rounded;
  static const IconData error = Icons.error_rounded;
  static const IconData logout = Icons.logout_rounded;
  static const IconData visibility = Icons.visibility_rounded;
  static const IconData visibilityOff = Icons.visibility_off_rounded;
  static const IconData email = Icons.mail_outline_rounded;
  static const IconData phone = Icons.phone_rounded;
  static const IconData lock = Icons.lock_outline_rounded;

  /// Returns the rounded icon representing [category].
  static IconData forCategory(IssueCategory category) {
    return CategoryConfig.forCategory(category).icon;
  }

  /// Returns the semantic accent color representing [category].
  static Color colorForCategory(IssueCategory category) {
    return CategoryConfig.forCategory(category).color;
  }

  /// Returns the rounded icon representing lifecycle [status].
  static IconData forStatus(IssueStatus status) {
    switch (status) {
      case IssueStatus.submitted:
        return Icons.schedule_rounded;
      case IssueStatus.triaged:
        return Icons.fact_check_rounded;
      case IssueStatus.inProgress:
        return Icons.sync_rounded;
      case IssueStatus.resolved:
        return Icons.check_circle_rounded;
      case IssueStatus.closed:
        return Icons.verified_rounded;
      case IssueStatus.rejected:
        return Icons.cancel_rounded;
    }
  }

  /// Returns the semantic color representing lifecycle [status].
  static Color colorForStatus(IssueStatus status) {
    switch (status) {
      case IssueStatus.submitted:
        return CityFixColors.warning;
      case IssueStatus.triaged:
        return CityFixColors.purpleAccent;
      case IssueStatus.inProgress:
        return CityFixColors.secondaryAccent;
      case IssueStatus.resolved:
        return CityFixColors.success;
      case IssueStatus.closed:
        return CityFixColors.textSecondary;
      case IssueStatus.rejected:
        return CityFixColors.critical;
    }
  }

  /// Returns the rounded icon representing [severity].
  static IconData forSeverity(IssueSeverity severity) {
    switch (severity) {
      case IssueSeverity.low:
        return Icons.arrow_downward_rounded;
      case IssueSeverity.medium:
        return Icons.remove_rounded;
      case IssueSeverity.high:
        return Icons.priority_high_rounded;
      case IssueSeverity.critical:
        return Icons.report_rounded;
    }
  }

  /// Returns the semantic color representing [severity].
  static Color colorForSeverity(IssueSeverity severity) {
    switch (severity) {
      case IssueSeverity.low:
        return CityFixColors.textSecondary;
      case IssueSeverity.medium:
        return CityFixColors.warning;
      case IssueSeverity.high:
      case IssueSeverity.critical:
        return CityFixColors.critical;
    }
  }
}
