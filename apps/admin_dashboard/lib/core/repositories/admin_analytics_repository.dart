import 'package:cityfix_design_system/cityfix_design_system.dart';

import '../models/admin_analytics_summary.dart';
import '../models/admin_category_rule.dart';
import '../models/admin_filter_state.dart';

/// Analytics aggregation boundary compatible with future Cloud Functions / Firestore.
abstract interface class AdminAnalyticsRepository {
  AdminAnalyticsSummary computeSummary({
    required List<CivicIssue> issues,
    required List<AdminCategoryRule> categories,
  });

  Future<AdminAnalyticsSummary> fetchSummary({
    required List<CivicIssue> issues,
    required List<AdminCategoryRule> categories,
    required AdminFilterState filter,
  });
}
